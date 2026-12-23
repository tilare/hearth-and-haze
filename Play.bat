@echo off
rem Opens the launcher of Hearth & Haze. Play.bat -Simple does without it.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dev\play.ps1" %*
if errorlevel 1 pause
