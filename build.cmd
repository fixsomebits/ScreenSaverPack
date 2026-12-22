@echo off
rem SPDX-License-Identifier: GPL-3.0-or-later
rem ScreenSaverPack - Copyright (c) 2026 Markus Debus
rem
rem build.cmd - builds dist\ScreenSaverPack-<version>-Setup.exe
rem
rem   build.cmd                                   unsigned test build
rem   build.cmd -Sign                             signed build (signtool /a)
rem   build.cmd -Sign -CertThumbprint <sha1>      signed build with this certificate
rem   build.cmd -Sign -SignCommand "<command>"    signed build with your own tool
rem
rem All parameters are passed to tools\Build.ps1 (see there for details).
rem Requires Windows, PowerShell 5.1 or later and Inno Setup 6.4 or later.

setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Build.ps1" %*
set "RC=%ERRORLEVEL%"

rem Keep the window open when started by double-click
echo %CMDCMDLINE% | find /i "%~nx0" >nul && pause
exit /b %RC%
