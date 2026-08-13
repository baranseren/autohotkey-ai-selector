@echo off
setlocal
chcp 65001 >nul
set "INSTALLER=%~dp0Kur.ps1"
if not exist "%INSTALLER%" (
  echo Kur.ps1 bulunamadı.
  exit /b 1
)
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%INSTALLER%" -StartNow
set "EXIT_CODE=%ERRORLEVEL%"
if not "%EXIT_CODE%"=="0" (
  echo.
  echo Kurulum başarısız oldu. Hata kodu: %EXIT_CODE%
  pause
)
exit /b %EXIT_CODE%
