@echo off
rem Trascina un file .sql del repository su questo file per provarlo in locale.
chcp 65001 >nul
if "%~1"=="" (
  echo Trascina un file .sql su esegui_query.cmd per eseguirlo.
) else (
  python "%~dp0converti_query.py" "%~1"
)
echo.
pause
