@echo off
rem todos [-full] -- see find-todos.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0find-todos.ps1" %*
exit /b %ERRORLEVEL%
