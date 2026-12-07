@echo off
rem Abruf von Hand, z. B. wenn der Tracker "Freigabe nötig" meldet.
echo Pruefe Python-Umgebung ...
call "%~dp0_venv.cmd" || (echo Einrichtung fehlgeschlagen & pause & exit /b 1)
set "TAGE="
set /p "TAGE=Wie viele Tage zurueck abfragen? (Enter = Standard): "
set "EXTRA="
if defined TAGE set "EXTRA=--days %TAGE%"
"%LOCALAPPDATA%\TrackMyBudget\venv\Scripts\python.exe" "%~dp0collector.py" run -i %EXTRA%
echo.
pause
