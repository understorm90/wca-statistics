@echo off
rem Apre il database WCA nell'interfaccia grafica di DuckDB (nel browser).
rem Lascia aperta questa finestra finche' usi l'interfaccia; chiudila per terminare.
set "DUCKDB=%LOCALAPPDATA%\Microsoft\WinGet\Packages\DuckDB.cli_Microsoft.Winget.Source_8wekyb3d8bbwe\duckdb.exe"
echo.
echo  Interfaccia DuckDB:  http://localhost:4213
echo  (se il browser non si apre da solo, copia questo indirizzo nel browser)
echo  Incolla le query gia' convertite che trovi nella cartella risultati.
echo  Lascia aperta questa finestra finche' usi l'interfaccia.
echo.
"%DUCKDB%" -ui "%~dp0wca.duckdb"
