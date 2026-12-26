@echo off
rem Look at the new wizard from all sides. Silent, and it does not touch the save.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0wizard.ps1"
if errorlevel 1 pause
