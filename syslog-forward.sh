#!/bin/sh
# Sends this Linux computer's logs to the Syslog Server using rsyslog (built into
# most Linux distributions). Run as root:
#
#   sudo sh syslog-forward.sh 192.168.3.29            UDP 514 (default)
#   sudo sh syslog-forward.sh 192.168.3.29 tcp        TCP 1468 with a disk queue (nothing lost
#                                                     while the server is down)
#   sudo sh syslog-forward.sh 192.168.3.29 udp 5514   another port
#   sudo sh syslog-forward.sh 192.168.3.29 udp 514 /var/log/nginx/error.log /opt/app/app.log
#                                                     also send these text log files
#   sudo sh syslog-forward.sh --remove                stop sending
#   sh syslog-forward.sh --print 192.168.3.29 tcp     only show the configuration (no changes)
#
# Works with Debian/Ubuntu, RHEL/CentOS/Rocky/Alma, Fedora, SUSE (installs rsyslog if missing).

set -e
CONF=/etc/rsyslog.d/60-syslog-server.conf

say() { printf '%s\n' "$*"; }
die() { say "ERROR: $*" >&2; exit 1; }

PRINT=""
if [ "$1" = "--print" ]; then
    PRINT=1
    shift
fi

[ -n "$PRINT" ] || [ "$(id -u)" = "0" ] || die "please run as root (sudo sh $0 ...)"

if [ "$1" = "--remove" ]; then
    rm -f "$CONF"
    systemctl restart rsyslog 2>/dev/null || service rsyslog restart
    say "Stopped sending logs to the Syslog Server."
    exit 0
fi

SERVER="$1"
PROTO="${2:-udp}"
[ -n "$SERVER" ] || die "usage: sudo sh $0 SERVER_IP [udp|tcp] [port] [log files...]"
case "$PROTO" in
    udp) PORT="${3:-514}" ;;
    tcp) PORT="${3:-1468}" ;;
    *) die "protocol must be udp or tcp" ;;
esac
shift; [ $# -gt 0 ] && shift; [ $# -gt 0 ] && shift

OUT="$CONF.new"
[ -n "$PRINT" ] && OUT=/dev/stdout

# rsyslog present?
if [ -z "$PRINT" ] && ! command -v rsyslogd >/dev/null 2>&1; then
    say "Installing rsyslog..."
    if command -v apt-get >/dev/null 2>&1; then apt-get update -q && apt-get install -y -q rsyslog
    elif command -v dnf >/dev/null 2>&1; then dnf install -y -q rsyslog
    elif command -v yum >/dev/null 2>&1; then yum install -y -q rsyslog
    elif command -v zypper >/dev/null 2>&1; then zypper -q install -y rsyslog
    else die "install rsyslog first"
    fi
fi

{
    say "# Written by syslog-forward.sh: send all logs to the Syslog Server"
    say "# Remove this file (or run: sudo sh syslog-forward.sh --remove) to stop."
    say "global(workDirectory=\"/var/spool/rsyslog\")"
    if [ $# -gt 0 ]; then
        say "module(load=\"imfile\")"
        n=0
        for f in "$@"; do
            n=$((n + 1))
            tag=$(basename "$f" | tr -c 'A-Za-z0-9_.\n-' '_')
            say "input(type=\"imfile\" File=\"$f\" Tag=\"$tag:\" Severity=\"info\" Facility=\"local0\")"
        done
    fi
    if [ "$PROTO" = "tcp" ]; then
        say "*.* action(type=\"omfwd\" target=\"$SERVER\" port=\"$PORT\" protocol=\"tcp\""
        say "    template=\"RSYSLOG_TraditionalForwardFormat\""
        say "    queue.type=\"LinkedList\" queue.filename=\"fwd_syslog_server\" queue.maxDiskSpace=\"1g\""
        say "    queue.saveOnShutdown=\"on\" action.resumeRetryCount=\"-1\")"
    else
        say "*.* action(type=\"omfwd\" target=\"$SERVER\" port=\"$PORT\" protocol=\"udp\""
        say "    template=\"RSYSLOG_TraditionalForwardFormat\")"
    fi
} > "$OUT"
[ -n "$PRINT" ] && exit 0

mkdir -p /var/spool/rsyslog
OLD=""
[ -f "$CONF" ] && OLD="$CONF.old" && cp "$CONF" "$OLD"
mv "$CONF.new" "$CONF"
# let rsyslog check the whole configuration before restarting it
if ! rsyslogd -N1 >/dev/null 2>&1; then
    if [ -n "$OLD" ]; then mv "$OLD" "$CONF"; else rm -f "$CONF"; fi
    die "rsyslog did not accept the configuration; nothing was changed (see: rsyslogd -N1)"
fi
rm -f "$OLD"

systemctl enable rsyslog >/dev/null 2>&1 || true
systemctl restart rsyslog 2>/dev/null || service rsyslog restart

logger -t syslog-forward "Test message from $(hostname) - Linux logs now go to $SERVER ($PROTO $PORT)"
say "Done. This computer now sends its logs to $SERVER ($PROTO port $PORT)."
say "A test message was sent; look for 'syslog-forward' on the Syslog Server."
[ "$PROTO" = "tcp" ] && say "Remember: switch on TCP input in Syslog Server (Setup > Inputs > TCP)."
exit 0
