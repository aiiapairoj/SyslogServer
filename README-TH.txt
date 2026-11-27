Syslog Server และ Syslog Agent  รุ่น 1.4.0  by BUGpairoj
=========================================================

ใหม่ในรุ่น 1.4.0
  - เครื่อง Mac (macOS 10.15 ขึ้นไป, Intel และ Apple silicon) ส่ง log มาที่ Syslog Server ได้แล้ว
    ด้วยสคริปต์ syslog-forward-mac.sh (ดูข้อ 3ก) ใช้คำสั่ง log stream ของ macOS เอง ไม่ต้องติดตั้งอะไรเพิ่ม
  - หน้า "แหล่ง log" และหน้าต่างวิธีส่ง log มีแท็บ Mac พร้อมคำสั่ง
  - หมายเหตุ: ตัว Syslog Server (เครื่องกลาง) ยังเป็น Windows หรือ Linux; ไม่มีรุ่นสำหรับติดตั้งบน Mac


ใหม่ในรุ่น 1.3.0
  - รองรับ Windows Server 2012, 2012 R2, 2016, 2019, 2022, 2025 และ Windows 8.1 / 10 / 11 (64 บิต)
      * เครื่อง server ที่ไม่มีการ์ดจอ / เปิดผ่าน Remote Desktop / VM (Hyper-V): หน้าต่างโปรแกรมจะ
        เปลี่ยนไปวาดด้วย Direct3D แบบซอฟต์แวร์ (WARP) ให้เองเมื่อ OpenGL ใช้ไม่ได้ (Server 2016 ขึ้นไป)
      * Server 2012 / 2012 R2 ที่ไม่มีไดรเวอร์การ์ดจอ: หน้าต่างอาจเปิดไม่ได้ (จะมีข้อความบอก)
        แต่ Windows service ยังรับและเก็บ log ได้ตามปกติ  ติดตั้ง VMware Tools / ไดรเวอร์การ์ดจอแล้วเปิดได้
      * บีบอัด log เก่าเป็น .zip ด้วยตัวโปรแกรมเอง (Server 2012 ไม่มี PowerShell 5 ก็ใช้ได้)
      * Windows Server Core (ไม่มีหน้าจอ): ใช้ service ได้ ตั้งค่าที่ C:\ProgramData\SyslogServer\settings.json
  - Syslog Server สำหรับ Linux (64 บิต) ทำงานเป็น systemd service ไม่ต้องมีหน้าจอ
      ไฟล์ SyslogServer-1.3.0-linux-x86_64.tar.gz ใช้ได้กับ Ubuntu, Debian, RHEL, Rocky, Alma,
      CentOS Stream, Fedora, SUSE, Oracle Linux, Amazon Linux (โปรแกรมไฟล์เดียว ไม่ต้องลงอะไรเพิ่ม)
      ความสามารถเหมือนรุ่น Windows: รับ Syslog UDP/TCP, SNMP trap, กฎ/การแจ้งเตือน, อีเมล (ผ่าน curl),
      ส่งต่อ, เก็บไฟล์รายวัน, ประทับ SHA-256, บีบอัด .zip, ห้ามลบก่อน 90 วัน, ตรวจนาฬิกา, Audit
      ยกเว้น "บันทึกลงฐานข้อมูล" (ODBC) ซึ่งมีเฉพาะรุ่น Windows  (วิธีติดตั้งดูข้อ 1ก)
  - เครื่อง client Linux ยังใช้ syslog-forward.sh (rsyslog) เหมือนเดิม; Syslog Agent เป็นของ Windows


ใหม่ในรุ่น 1.2.0
  - หน้าตาใหม่ทั้งหมด: เมนูด้านซ้าย ภาพรวม / Log สด / ค้นหา & ส่งออก / แหล่ง log / การแจ้งเตือน /
    มาตรฐาน & กฎหมาย / ตั้งค่า  มีโหมดมืด-สว่าง  ตั้งค่าเป็นภาษาไทยในหน้าเดียว
  - หน้า "มาตรฐาน & กฎหมาย": ตรวจให้อัตโนมัติว่าตั้งค่าครบตาม พ.ร.บ.คอมพิวเตอร์ (เก็บอย่างน้อย 90 วัน),
    PDPA / GDPR, พ.ร.บ.การรักษาความมั่นคงปลอดภัยไซเบอร์, ISO/IEC 27001:2022, มศอ. 4003.1-2560,
    NIST CSF 2.0, PCI-DSS 4.0 (เก็บ 12 เดือน) พร้อมปุ่มแก้ไข
      * ห้ามลบ log ที่อายุไม่ถึง 90 วัน (ล็อกไว้)
      * ประทับลายนิ้วมือ SHA-256 แบบต่อโซ่ให้ไฟล์ log ทุกวัน ตรวจได้ว่ามีใครแก้ไข/ลบหรือไม่
      * ตรวจนาฬิกาเครื่องกับ time.navy.mi.th (เวลามาตรฐานประเทศไทย) และปุ่มตั้งเวลาให้ตรง
      * บีบอัด log เก่าเป็น .zip ประหยัดพื้นที่, จำกัดสิทธิ์โฟลเดอร์ log ให้เฉพาะผู้ดูแลระบบ
      * บันทึกทุกการเปลี่ยนค่า (Audit) ไว้ที่โฟลเดอร์ Audit
      * ปิดบังเลขบัตรเครดิตก่อนบันทึก (PCI-DSS) และปิดบังอีเมล / เลขบัตรประชาชนบนหน้าจอได้ (PDPA)
      * ค้นหา log ตามช่วงวันที่ แล้วส่งออก .csv พร้อมไฟล์ .sha256 สำหรับส่งเจ้าหน้าที่
    หมายเหตุ: โปรแกรมช่วยให้ทำตามข้อกำหนดด้านการเก็บ log ได้ง่ายขึ้น แต่ไม่ใช่ใบรับรองมาตรฐาน
    องค์กรยังต้องมีนโยบาย ขั้นตอน และการตรวจประเมินเอง
  - Syslog Agent เก็บได้มากขึ้น: ปุ่มเพิ่มแหล่ง log ในคลิกเดียว Defender, PowerShell, Sysmon,
    Remote Desktop, DNS Server, DHCP Server (ไฟล์), IIS เว็บ (ไฟล์), Windows Firewall (ไฟล์)
    และใส่ Event Log อื่นได้หลายชื่อ (คั่นด้วย ,) และไฟล์ log ข้อความได้หลายไฟล์ (คั่นด้วย ; ใช้ * ได้)
  - ใบรับรองเปลี่ยนชื่อเป็น "BUGpairoj Code Signing": เครื่องที่เคยรัน trust-certificate.cmd ของรุ่น 1.1
    ต้องรันของรุ่นนี้อีกครั้ง


ควรเก็บ log จากที่ไหนบ้าง (เรียงตามความสำคัญ)
  1. Firewall / Router / VPN       ตั้งในอุปกรณ์: Syslog server = IP เครื่องกลาง, UDP 514
  2. Domain Controller (AD)        ติดตั้ง Agent ติ๊ก Security (การ login, เปลี่ยนรหัสผ่าน, สร้าง/ลบผู้ใช้)
  3. DHCP / DNS Server             Agent กดปุ่ม "DHCP Server" / "DNS Server"  (รู้ว่า IP ไหนเป็นของใคร เมื่อไร)
  4. Server Windows ทุกเครื่อง      Agent: Application, System, Security, Defender, PowerShell
  5. Server Linux / เว็บ / ฐานข้อมูล   syslog-forward.sh (ใส่ไฟล์ log ของโปรแกรมต่อท้ายได้)
  6. Switch / Access Point / UPS   ตั้ง Syslog หรือ SNMP trap มาที่เครื่องกลาง
  หน้า "แหล่ง log" ในโปรแกรมมีรายการเต็มและวิธีตั้งค่าแต่ละแบบ

ในชุดนี้มี
  SyslogServer-1.4.0.msi        ตัวติดตั้งเครื่องกลาง (รับและเก็บ log) เป็น Windows service
  SyslogAgent-1.4.0.msi         ตัวติดตั้งเครื่อง client Windows (ส่ง Windows Event Log) เป็น Windows service
  SyslogServer-1.4.0-linux-x86_64.tar.gz   Syslog Server สำหรับเครื่องกลางที่เป็น Linux (ข้อ 1ก)
  syslog-forward.sh             สคริปต์สำหรับเครื่อง client Linux (ใช้ rsyslog ที่มีในเครื่อง)
  syslog-forward-mac.sh         สคริปต์สำหรับเครื่อง Mac (ข้อ 3ก)
  SyslogServer-CodeSigning.cer  ใบรับรองที่ใช้เซ็นไฟล์ทั้งหมด
  trust-certificate.cmd         ให้เครื่องเชื่อถือใบรับรองนี้
  README-TH.txt                 ไฟล์นี้

ใช้ได้กับ Windows 8.1 / 10 / 11 และ Windows Server 2012, 2012 R2, 2016, 2019, 2022, 2025 (64 บิต)
และ Linux 64 บิต (เครื่องกลาง: ไฟล์ .tar.gz ข้อ 1ก / เครื่อง client: syslog-forward.sh ข้อ 3)


0) ลายเซ็นดิจิทัล (อ่านก่อน)
------------------------------
  ไฟล์ .exe และ .msi ทุกไฟล์เซ็นด้วยใบรับรอง "BUGpairoj Code Signing" (SHA-256 พร้อมเวลาประทับ)
  ใบรับรองนี้ออกเอง (self-signed) ไม่ได้ซื้อจากผู้ออกใบรับรอง Windows จึงยังไม่รู้จัก
  - ในองค์กร: ให้ทุกเครื่องเชื่อถือใบรับรองนี้ก่อน โดยรัน trust-certificate.cmd (ครั้งเดียวต่อเครื่อง)
    หรือแจกผ่าน Group Policy:
      Computer Configuration > Policies > Windows Settings > Security Settings > Public Key Policies
      > Trusted Root Certification Authorities และ Trusted Publishers  (นำเข้า SyslogServer-CodeSigning.cer)
  - ถ้าต้องการให้ทุกเครื่องเชื่อถือทันทีโดยไม่ต้องตั้งค่า ต้องซื้อใบรับรอง Code Signing จากผู้ออกใบรับรอง
    (เช่น DigiCert, Sectigo, GlobalSign) แล้วสร้างชุดใหม่ด้วย:
      powershell -ExecutionPolicy Bypass -File package.ps1 -PfxPath ใบรับรอง.pfx -PfxPassword รหัส
  - ตรวจลายเซ็น: คลิกขวาที่ไฟล์ > Properties > Digital Signatures


1) ติดตั้งเครื่อง Syslog Server (เครื่องกลาง)
------------------------------------------------
  ดับเบิลคลิก SyslogServer-1.4.0.msi แล้วกด Install (Windows จะขอสิทธิ์ผู้ดูแลระบบ)
  ตัวติดตั้งจะ:
    - ติดตั้งโปรแกรมที่ C:\Program Files\SyslogServer
    - สร้าง Windows service "Syslog Server" เริ่มเองทุกครั้งที่เปิดเครื่อง ไม่ต้องมีใคร login
      (ถ้าหยุดผิดปกติจะเริ่มใหม่เองภายใน 5 วินาที)
    - เปิด Windows Firewall: UDP 514 (Syslog), TCP 1468 (Syslog TCP), UDP 162 (SNMP trap)
    - สร้าง shortcut "Syslog Server" ใน Start menu
  หน้าต่าง Syslog Server ใช้ดู log ที่ service รับมา และตั้งค่า (service ใช้ค่าใหม่ภายในไม่กี่วินาที)
  ไฟล์ log และค่าตั้งเก็บที่  C:\ProgramData\SyslogServer
    (Logs\SyslogCatchAll-ปี-เดือน-วัน.txt  แต่ละบรรทัด: วันที่ เวลา, Facility.Level, IP ผู้ส่ง, ข้อความ)
  ถ้าเคยติดตั้งรุ่น 1.0 (สคริปต์) ไว้ ค่าตั้งเดิมจะถูกคัดลอกมาให้อัตโนมัติ
  ควรตั้ง IP ของเครื่องกลางให้คงที่ (Static IP)

  ความสามารถเพิ่มเติม (หน้า "การแจ้งเตือน" และ "ตั้งค่า" > ปุ่มตั้งค่าขั้นสูง):
    - SNMP: ติ๊ก "Listen for SNMP traps" รับ trap จากอุปกรณ์เครือข่าย (SNMPv1, v2c, Inform)
    - E-mail: ใส่ SMTP server (เช่น smtp.office365.com พอร์ต 587 ติ๊ก Secure) ส่งอีเมลเมื่อเกิด alarm
      และใน Rules > Add action > "Send e-mail message" ส่งอีเมลเมื่อมีข้อความตรงเงื่อนไข
      รหัสผ่านเก็บแบบเข้ารหัสด้วย Windows DPAPI ใช้ได้เฉพาะเครื่องนี้
    - ฐานข้อมูล: Rules > Add action > "Log to database" บันทึกลง SQL Server, MySQL, PostgreSQL,
      Access (ผ่าน ODBC) มีปุ่ม Test connection และ Create the table
    - Windows service: ติดตั้ง / เริ่ม / หยุด service ได้จากเมนู Manage ด้วย


1ก) ติดตั้งเครื่อง Syslog Server ที่เป็น Linux (ใช้แทนเครื่อง Windows ได้)
--------------------------------------------------------------------------
  คัดลอก SyslogServer-1.4.0-linux-x86_64.tar.gz ไปที่เครื่อง Linux แล้วรัน:
    tar xzf SyslogServer-1.4.0-linux-x86_64.tar.gz
    cd SyslogServer-1.4.0-linux-x86_64
    sha256sum -c syslog-server.sha256          (ตรวจว่าไฟล์ไม่ถูกแก้ไขระหว่างทาง)
    sudo sh install-server.sh
  จะได้ systemd service "syslog-server" เริ่มเองทุกครั้งที่เปิดเครื่อง ถ้าหยุดผิดปกติจะเริ่มใหม่ใน 5 วินาที
  และเปิดพอร์ตใน firewalld / ufw ให้ (UDP 514, TCP 1468, UDP 162)
    ดูสถานะ:   syslog-server --status        หรือ  systemctl status syslog-server
    log วันนี้: tail -f /var/lib/syslog-server/Logs/SyslogCatchAll-$(date +%F).txt
    ตั้งค่า:    แก้ไฟล์ /var/lib/syslog-server/settings.json (service อ่านค่าใหม่เองภายในไม่กี่วินาที)
               วิธีง่าย: ตั้งค่าในโปรแกรมบนเครื่อง Windows แล้วคัดลอก settings.json มาวางแทน
    เลิกใช้:   sudo sh install-server.sh --remove   (ไฟล์ log ยังอยู่)
  ถ้าเครื่อง Linux มี rsyslog เปิดรับ UDP 514 อยู่แล้ว ให้ปิดส่วนนั้นก่อน (สคริปต์จะเตือน)
  รหัสผ่านอีเมลเก็บแบบเข้ารหัสด้วยกุญแจในไฟล์ /var/lib/syslog-server/.secret-key (อ่านได้เฉพาะ root)


2) ติดตั้งเครื่อง client Windows
----------------------------------
  แบบทีละเครื่อง: ดับเบิลคลิก SyslogAgent-1.4.0.msi > Install
    เมื่อเสร็จ หน้าต่าง Syslog Agent จะเปิดขึ้น ใส่ IP ของเครื่องกลาง แล้วกด "บันทึกค่า"
  แบบหลายเครื่อง (ไม่ถามอะไร เหมาะกับ GPO, SCCM, Intune หรือสั่งผ่าน remote):
    msiexec /i SyslogAgent-1.4.0.msi SERVER=192.168.3.29 /qn
    msiexec /i SyslogAgent-1.4.0.msi SERVER=192.168.3.29 CHANNELS=Application,System,Security /qn
  agent ทำงานเป็น Windows service "Syslog Agent" ส่งตลอดเวลาที่เครื่องเปิด อ่าน log Security ได้
  ค่าตั้งอยู่ที่ C:\ProgramData\SyslogAgent\agent.json
  ถ้าเคยติดตั้งรุ่น 1.0 (install-agent.cmd) ไว้ ตัวติดตั้งจะเอาแบบเก่าออกให้ จะได้ไม่ส่งซ้ำ


3) เครื่อง Linux
-----------------
  คัดลอก syslog-forward.sh ไปที่เครื่อง Linux แล้วรัน:
    sudo sh syslog-forward.sh 192.168.3.29              (UDP 514)
    sudo sh syslog-forward.sh 192.168.3.29 tcp          (TCP 1468 มีคิวบนดิสก์ ไม่หายตอน server ดับ;
                                                         เปิด TCP ที่ Setup > Inputs > TCP ก่อน)
    sudo sh syslog-forward.sh 192.168.3.29 udp 514 /var/log/nginx/error.log   (ส่งไฟล์ log ของโปรแกรมด้วย)
    sudo sh syslog-forward.sh --remove                  (เลิกส่ง)
  ใช้ได้กับ Ubuntu, Debian, RHEL, CentOS, Rocky, Alma, Fedora, SUSE (ติดตั้ง rsyslog ให้ถ้ายังไม่มี)


3ก) เครื่อง Mac (macOS 10.15 ขึ้นไป, Intel และ Apple silicon)
------------------------------------------------------------------
  คัดลอก syslog-forward-mac.sh ไปที่เครื่อง Mac แล้วเปิดแอป Terminal รัน (ใส่รหัสผ่านเครื่อง Mac เมื่อถูกถาม):
    sudo bash syslog-forward-mac.sh 192.168.3.29                 (UDP 514 เฉพาะเหตุการณ์สำคัญ)
    sudo bash syslog-forward-mac.sh 192.168.3.29 tcp             (TCP 1468; เปิด TCP ที่ server ก่อน)
    sudo bash syslog-forward-mac.sh 192.168.3.29 udp 514 --all   (ทุกเหตุการณ์ระดับ default ขึ้นไป; log เยอะ)
    sudo bash syslog-forward-mac.sh 192.168.3.29 udp 514 --files "/var/log/install.log"
  "เหตุการณ์สำคัญ" = error / fault ของทุกโปรแกรม, login, sudo, su, ssh, screen sharing, การขอสิทธิ์
  ผู้ดูแล และ firewall ของ macOS  ส่งเป็น facility User (error = Error, fault = Critical)
  สคริปต์ติดตั้งตัวเองเป็น launchd daemon (th.bugpairoj.syslog-forward) ทำงานเบื้องหลังทุกครั้งที่เปิดเครื่อง
  ถ้าส่งไม่ได้จะเริ่มใหม่เองทุก 10 วินาที และส่งข้อความทดสอบให้ทันทีหลังติดตั้ง
    ส่งทดสอบอีกครั้ง:   sudo bash /usr/local/libexec/syslog-forward/syslog-forward-mac.sh --test
    ดูก่อนว่าจะส่งอะไร: bash syslog-forward-mac.sh --print
    เลิกส่ง:           sudo bash /usr/local/libexec/syslog-forward/syslog-forward-mac.sh --remove
  ทดสอบการแปลงข้อความและการส่ง UDP / TCP / ไฟล์กับ Syslog Server แล้ว แต่ยังไม่ได้ลองบนเครื่อง Mac จริง
  แนะนำให้ลองกับ Mac 1 เครื่องก่อน (ดูผลด้วย --print)


4) ตรวจว่าใช้ได้
------------------
  - หน้าต่าง Syslog Server หน้า "แหล่ง log" มี IP ของเครื่องนี้ วิธีตั้งค่า และคำสั่งทดสอบ
  - Syslog Agent มีปุ่ม "ส่งข้อความทดสอบ"  /  Linux: สคริปต์ส่งข้อความทดสอบให้เอง
  - ถ้าไม่มี log เข้า: ping เครื่องกลางจาก client, ตรวจ firewall ระหว่างทาง
    และดู status bar ของ Syslog Server ว่ามีโปรแกรมอื่นใช้พอร์ต 514 อยู่หรือไม่


5) ถอนการติดตั้ง
-----------------
  Settings > Apps (Add or remove programs) > Syslog Server / Syslog Agent > Uninstall
  ไฟล์ log ใน C:\ProgramData\SyslogServer ยังอยู่ ลบเองได้ถ้าไม่ใช้แล้ว


6) ข้อจำกัดของรุ่นนี้
----------------------
  - ใบรับรองเป็นแบบออกเอง (ดูข้อ 0)
  - ตัวติดตั้ง agent แบบสั่งหลายเครื่อง (msiexec) ยังตั้งไฟล์ log ไม่ได้ ให้ตั้งในหน้าต่าง agent หรือ
    สั่ง: "C:\Program Files\SyslogAgent\syslog-agent.exe" --files "C:\Windows\System32\dhcp\DhcpSrvLog-*.log"
  - ไม่รับ SNMPv3 trap (รับ v1 และ v2c)
  - อีเมลส่งผ่าน PowerShell ของ Windows (STARTTLS พอร์ต 587 ได้ แต่ SSL แบบพอร์ต 465 ไม่ได้)
  - ทดสอบบน Windows 11 เครื่องเดียว: รับ/ส่ง/เก็บ log, SNMP trap, service, ฐานข้อมูล Access,
    และตรวจสคริปต์ Linux กับ rsyslog 8.2312 แล้ว แนะนำให้ทดลองกับ 1-2 เครื่องก่อนใช้ทั้งองค์กร
