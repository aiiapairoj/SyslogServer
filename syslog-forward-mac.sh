#!/bin/bash
# Send a Mac's logs to Syslog Server (by BUGpairoj).
#
# macOS keeps its logs in the "unified log"; this script follows it with Apple's own
# `log stream` command, turns each entry into a classic Syslog line and sends it to the
# server over UDP or TCP. It runs in the background as a launchd daemon, starts with the
# Mac and restarts by itself. Nothing extra to install (uses /bin/bash and /usr/bin/log).
# macOS 10.15 Catalina and newer, Intel and Apple silicon.
#
#   sudo bash syslog-forward-mac.sh 192.168.3.29                 UDP 514, important events
#   sudo bash syslog-forward-mac.sh 192.168.3.29 tcp             TCP 1468 (turn TCP on in the server)
#   sudo bash syslog-forward-mac.sh 192.168.3.29 udp 514 --all   every event of level "default" and up
#   sudo bash syslog-forward-mac.sh 192.168.3.29 udp 514 --files "/var/log/install.log /Users/me/app.log"
#   sudo bash syslog-forward-mac.sh --test                       send one test message now
#   sudo bash syslog-forward-mac.sh --remove                     stop sending and uninstall
#        bash syslog-forward-mac.sh --print [--all]              show for 20 s what would be sent
#
# "Important events" = errors and faults of every program, plus logins and admin rights
# (sshd, sudo, su, login window, authorization, screen sharing, directory service) and
# the macOS application firewall.

LABEL="th.bugpairoj.syslog-forward"
DIR="/usr/local/libexec/syslog-forward"
PLIST="/Library/LaunchDaemons/$LABEL.plist"
CONF="$DIR/settings"
# Facility 1 (user) like Syslog Agent; RFC 3164 day padded with a space (" 5")
FACILITY=1
# Longest message text sent: the original's ModifyMaxMessageLength / MiscMaxMsgLen default
# "1024" (sub_73da10 @0x74e2d4, sub_716840 @0x71d445), the same limit Syslog Agent uses
MAXLEN=1024

IMPORTANT='messageType == error OR messageType == fault OR process IN {"sshd","sshd-session","sudo","su","login","loginwindow","authd","authorizationhost","screensharingd","opendirectoryd","SecurityAgent"} OR subsystem == "com.apple.alf" OR subsystem == "com.apple.Authorization"'

host_name() {
    local h
    h=$(scutil --get LocalHostName 2>/dev/null) || h=""
    [ -n "$h" ] || h=$(hostname -s 2>/dev/null)
    [ -n "$h" ] || h="mac"
    printf '%s' "$h" | tr ' ' '_'
}

# `log stream --style compact` lines -> RFC 3164 lines
#   2026-11-27 21:05:01.123 E  sshd[512:1a2b] [com.openssh:auth] error: ...
#   -> <11>Nov 27 21:05:01 MacBook sshd[512]: [com.openssh:auth] error: ...
convert() {
    LC_ALL=C awk -v host="$1" -v fac="$FACILITY" -v maxlen="$MAXLEN" '
    BEGIN {
        split("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec", M, " ")
        sev["F"] = 2; sev["E"] = 3; sev["Df"] = 5; sev["A"] = 5; sev["I"] = 6; sev["Db"] = 7
    }
    /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9] [0-9]/ {
        ty = $3; s = 5; n = 4
        if (ty in sev) { s = sev[ty] } else { n = 3 }
        proc = $n
        sub(/:[0-9a-fA-F]+\]$/, "]", proc)          # drop the thread id
        if (proc !~ /\[/) { proc = proc "[0]" }
        msg = $0
        for (i = 1; i <= n; i++) { sub(/^[ \t]*[^ \t]+/, "", msg) }
        sub(/^[ \t]+/, "", msg)
        split($1, D, "-")
        printf "<%d>%s %2d %s %s %s: %s\n", fac * 8 + s, M[D[2] + 0], D[3] + 0, substr($2, 1, 8), host, proc, substr(msg, 1, maxlen)
        fflush()
    }'
}

# lines of a text log file -> RFC 3164 lines (level 6 = info), tag = file name
file_lines() {
    local tag host line
    tag=$(basename "$1" | tr ' ' '_'); host="$2"
    tail -n 0 -F "$1" 2>/dev/null | while IFS= read -r line; do
        [ -n "$line" ] || continue
        printf '<%d>%s %s %s: %s\n' $((FACILITY * 8 + 6)) "$(LC_ALL=C date '+%b %e %H:%M:%S')" "$host" "$tag" "${line:0:$MAXLEN}"
    done
}

# Read lines on stdin and send each one; UDP: one datagram per line, TCP: newline framed.
send_lines() {
    local proto="$1" server="$2" port="$3" line
    exec 3<>"/dev/$proto/$server/$port" || { echo "cannot reach $server $proto/$port" >&2; exit 1; }
    while IFS= read -r line; do
        if [ "$proto" = "tcp" ]; then
            printf '%s\n' "$line" >&3 || exit 1     # server gone: launchd starts us again
        else
            printf '%s' "$line" >&3 || true
        fi
    done
}

# The background job (started by launchd): --run SERVER PROTO PORT MODE [FILES]
run() {
    local server="$1" proto="$2" port="$3" mode="$4" files="$5" host f
    host=$(host_name)
    {
        for f in $files; do
            file_lines "$f" "$host" &
        done
        if [ -n "$SYSLOG_FORWARD_STDIN" ]; then
            cat                                     # testing: compact lines come on stdin
        elif [ "$mode" = "all" ]; then
            /usr/bin/log stream --style compact --level default
        else
            /usr/bin/log stream --style compact --level default --predicate "$IMPORTANT"
        fi | convert "$host"
    } | send_lines "$proto" "$server" "$port"
}

test_message() {
    local server="$1" proto="$2" port="$3" host
    host=$(host_name)
    printf '<%d>%s %s syslog-forward-mac: Test message from Mac %s (%s %s) by BUGpairoj\n' \
        $((FACILITY * 8 + 5)) "$(LC_ALL=C date '+%b %e %H:%M:%S')" "$host" "$host" "$(sw_vers -productName 2>/dev/null || uname -s)" "$(sw_vers -productVersion 2>/dev/null || uname -r)" \
        | send_lines "$proto" "$server" "$port"
}

need_root() {
    if [ "$(id -u)" != "0" ]; then
        echo "Please run with sudo:  sudo bash $0 $*"
        exit 1
    fi
}

remove() {
    need_root "$@"
    launchctl bootout system/"$LABEL" 2>/dev/null || launchctl unload "$PLIST" 2>/dev/null
    rm -f "$PLIST"
    rm -rf "$DIR"
    echo "Stopped. This Mac no longer sends its logs."
}

install() {
    local server="$1" proto="$2" port="$3" mode="$4" files="$5"
    need_root "$server"
    mkdir -p "$DIR"
    cp "$0" "$DIR/syslog-forward-mac.sh"
    chmod 755 "$DIR/syslog-forward-mac.sh"
    printf 'SERVER=%q\nPROTO=%q\nPORT=%q\nMODE=%q\nFILES=%q\n' "$server" "$proto" "$port" "$mode" "$files" > "$CONF"
    cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$DIR/syslog-forward-mac.sh</string>
        <string>--daemon</string>
    </array>
    <key>RunAtLoad</key><true/>
    <key>KeepAlive</key><true/>
    <key>ThrottleInterval</key><integer>10</integer>
    <key>StandardErrorPath</key><string>/var/log/syslog-forward.log</string>
</dict>
</plist>
EOF
    chmod 644 "$PLIST"
    chown root:wheel "$PLIST"
    launchctl bootout system/"$LABEL" 2>/dev/null || true
    launchctl bootstrap system "$PLIST" 2>/dev/null || launchctl load -w "$PLIST"
    test_message "$server" "$proto" "$port"
    echo "This Mac now sends its logs to $server ($proto port $port)."
    echo "A test message was sent: look for \"Test message from Mac\" in Syslog Server."
    echo "Stop:  sudo bash $DIR/syslog-forward-mac.sh --remove"
}

# ---------------------------------------------------------------- command line
case "$1" in
    --daemon)
        # shellcheck disable=SC1090
        . "$CONF" || exit 1
        run "$SERVER" "$PROTO" "$PORT" "$MODE" "$FILES"
        exit $?
        ;;
    --run)
        run "$2" "$3" "$4" "$5" "$6"
        exit $?
        ;;
    --convert)
        convert "${2:-$(host_name)}"
        exit 0
        ;;
    --remove)
        remove "$@"
        exit 0
        ;;
    --test)
        # shellcheck disable=SC1090
        . "$CONF" 2>/dev/null || { echo "Not installed yet: sudo bash $0 SERVER-IP"; exit 1; }
        test_message "$SERVER" "$PROTO" "$PORT" && echo "Test message sent to $SERVER ($PROTO $PORT)."
        exit $?
        ;;
    --print)
        echo "Showing for 20 seconds what would be sent (nothing is sent):"
        if [ "$2" = "--all" ]; then
            /usr/bin/log stream --style compact --level default --timeout 20s
        else
            /usr/bin/log stream --style compact --level default --timeout 20s --predicate "$IMPORTANT"
        fi | convert "$(host_name)"
        exit 0
        ;;
    ""|-h|--help)
        sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
esac

SERVER="$1"; shift
PROTO="udp"; PORT=""; MODE="important"; FILES=""
while [ $# -gt 0 ]; do
    case "$1" in
        udp|UDP) PROTO="udp" ;;
        tcp|TCP) PROTO="tcp" ;;
        --all) MODE="all" ;;
        --files) FILES="$2"; shift ;;
        [0-9]*) PORT="$1" ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
    shift
done
if [ -z "$PORT" ]; then
    if [ "$PROTO" = "tcp" ]; then PORT=1468; else PORT=514; fi
fi
install "$SERVER" "$PROTO" "$PORT" "$MODE" "$FILES"
