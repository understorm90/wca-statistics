@echo off
rem Trascina la cartella dell'export TSV della WCA su questo file per creare o aggiornare wca.duckdb.
chcp 65001 >nul
set "DUCKDB=%LOCALAPPDATA%\Microsoft\WinGet\Packages\DuckDB.cli_Microsoft.Winget.Source_8wekyb3d8bbwe\duckdb.exe"
if not exist "%~1\WCA_export_results.tsv" (
  echo Trascina su questo file la cartella che contiene i file WCA_export_*.tsv
  goto fine
)
pushd "%~1"
del "%~dp0wca_nuovo.duckdb" 2>nul
"%DUCKDB%" -no-agent -bail "%~dp0wca_nuovo.duckdb" -f "%~dp0carica_wca.sql"
if errorlevel 1 goto errore
popd
move /y "%~dp0wca_nuovo.duckdb" "%~dp0wca.duckdb" >nul
if errorlevel 1 (
  echo wca.duckdb e' aperto: chiudi la finestra di apri_wca.cmd e riprova.
  goto fine
)
echo Fatto: la cartella con i file .tsv ora si puo' eliminare.
goto fine
:errore
popd
del "%~dp0wca_nuovo.duckdb" 2>nul
echo Caricamento non riuscito, il database precedente non e' stato toccato.
:fine
echo.
pause
