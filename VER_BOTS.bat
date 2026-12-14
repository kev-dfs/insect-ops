@echo off
rem Partida de puros bots, para mirar y escuchar. Doble clic.
set G=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe
start "" "%G%" --path "%~dp0." -- --espectar
