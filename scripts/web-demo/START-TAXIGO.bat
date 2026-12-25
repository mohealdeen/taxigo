@echo off
setlocal
set "launcher=%~dp0server\TaxiGo-Demo-Server-x64.exe"
if /I "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "launcher=%~dp0server\TaxiGo-Demo-Server-arm64.exe"
if /I "%PROCESSOR_ARCHITEW6432%"=="ARM64" set "launcher=%~dp0server\TaxiGo-Demo-Server-arm64.exe"
if not exist "%launcher%" (
  echo TaxiGo launcher not found. Extract all files from TaxiGo-Web-Demo.zip, then try again.
  pause
  exit /b 1
)
"%launcher%"
if errorlevel 1 (
  echo TaxiGo could not start. See README-AR.html and the message above.
  pause
  exit /b 1
)
