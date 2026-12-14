@echo off
rem Corre todas las pruebas automaticas: cada archivo pruebas\probar_*.gd, sin tener que anotarlo aqui.
rem --quit-after corta una prueba trabada (por ejemplo, con un error de escritura) a los 5 minutos.
set G=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe
for %%f in ("%~dp0pruebas\probar_*.gd") do (
	echo.
	echo === %%~nf
	"%G%" --headless --quit-after 300000 --path "%~dp0." --script res://pruebas/%%~nxf
)
pause
