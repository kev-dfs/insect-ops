@echo off
rem Prueba del juego en red en este computador: abre dos ventanas, el anfitrion y un invitado.
rem Para jugar con un amigo: tu abres JUGAR_RED.bat anfitrion y el abre JUGAR_RED.bat con tu direccion.
set G=%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64.exe
if "%1"=="anfitrion" (
	start "" "%G%" --path "%~dp0." -- --anfitrion
	goto :eof
)
if not "%1"=="" (
	start "" "%G%" --path "%~dp0." -- --unirse=%1
	goto :eof
)
start "" "%G%" --path "%~dp0." --position 0,40 --resolution 960x540 -- --anfitrion
timeout /t 3 /nobreak > nul
start "" "%G%" --path "%~dp0." --position 960,40 --resolution 960x540 -- --unirse=127.0.0.1
