@echo off
rem Gets the latest version of Hearth & Haze and starts it.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dev\play.ps1" %*
if errorlevel 1 pause
