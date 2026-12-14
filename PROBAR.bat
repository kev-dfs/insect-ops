@echo off
rem Corre las pruebas automaticas.
set G=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_mapa.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_insectos.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_armas.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_partida.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_bot.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_terreno.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_registro.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_tnt.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_arsenal.gd
"%G%" --headless --path "%~dp0." --script res://pruebas/probar_bitacora.gd
pause
