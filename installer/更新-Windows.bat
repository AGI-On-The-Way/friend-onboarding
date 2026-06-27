@echo off
chcp 65001 >nul
echo 正在启动更新程序...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0update.ps1"
