@echo off
rem Prototipo del estilo "jardin" (no va en el juego). Doble clic. Tab cambia de estilo.
set G=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe
start "" "%G%" --path "%~dp0.." -s res://prototipos/jardin.gd
