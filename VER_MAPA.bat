@echo off
rem Visor para elegir el tamano del mapa. Doble clic.
set G=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe
start "" "%G%" --path "%~dp0." -- --ver-mapa
