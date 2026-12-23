@echo off
rem Two windows on this computer, to try company alone, without Steam. Neither touches the real save.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0two.ps1"
if errorlevel 1 pause
