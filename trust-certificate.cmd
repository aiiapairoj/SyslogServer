@echo off
rem Makes this computer trust programs signed with the Syslog Server code-signing
rem certificate (SyslogServer-CodeSigning.cer, in the same folder). Run once per
rem computer, or push the certificate to all computers with Group Policy:
rem   Computer Configuration > Policies > Windows Settings > Security Settings >
rem   Public Key Policies > Trusted Root Certification Authorities and Trusted Publishers.
setlocal
net session >nul 2>&1
if errorlevel 1 (
    echo Asking Windows for administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
certutil -addstore -f Root "%~dp0SyslogServer-CodeSigning.cer"
certutil -addstore -f TrustedPublisher "%~dp0SyslogServer-CodeSigning.cer"
echo.
echo  This computer now trusts programs signed by "BUGpairoj Code Signing".
echo.
pause
