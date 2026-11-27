@echo off
cd /d "%~dp0"
where py >nul 2>nul
if errorlevel 1 (
  where python >nul 2>nul
  if errorlevel 1 (
    echo Python is required. Install Python or use the static hosting option in README.
    pause
    exit /b 1
  )
  start "iPhone test static server" python -m http.server 8765 --bind 127.0.0.1 --directory site
) else (
  start "iPhone test static server" py -3 -m http.server 8765 --bind 127.0.0.1 --directory site
)
if exist cloudflared.exe goto tunnel
where cloudflared >nul 2>nul
if not errorlevel 1 goto tunnel
echo Downloading official Cloudflare tunnel executable...
powershell -NoProfile -Command "Invoke-WebRequest -UseBasicParsing 'https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe' -OutFile 'cloudflared.exe'"
if errorlevel 1 (
 echo Download failed. See README.
 pause
 exit /b 1
)
:tunnel
echo Open the printed https://...trycloudflare.com link in iPhone Safari.
echo Keep both windows open. Close them after the test.
if exist cloudflared.exe (cloudflared.exe tunnel --url http://127.0.0.1:8765) else (cloudflared tunnel --url http://127.0.0.1:8765)
pause
