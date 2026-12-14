## Why

Una revisión de las pruebas (2026-12-14) encontró que las reglas del juego están bien cubiertas (cerca de 70–85 % de sus funciones), pero el paso del menú a la partida, la interfaz y varias piezas chicas casi no tienen pruebas (10–30 %). Con el juego en red, las opciones de la partida llegan por la red: hay que revisarlas bien. Y `PROBAR.bat` se saltaba 3 pruebas.

## What Changes

- `PROBAR.bat` corre todos los `pruebas/probar_*.gd` solo (hecho).
- `principal.validar` también revisa el nivel de cada bot, su color y los insectos elegidos (en red llegan del anfitrión).
- Prueba nueva `probar_principal.gd`: opciones raras, del menú a la partida (reglas, colores, bots, insectos alternados, semilla), horario del agua, volumen guardado, sonidos pedidos, marcador e historial.
- Pendientes, en orden de riesgo: ahogarse en el cambio de turno, avisos de veneno/pegado/encandilado, fin de partida y "jugar otra vez", líneas de daño por fuego y caída, el bot que pasa, reglas del menú.

## Capabilities

### New Capabilities

- `calidad`: qué debe revisarse con pruebas automáticas.

### Modified Capabilities

Ninguna.

## Impact

`pruebas/`, `PROBAR.bat`, `scripts/principal.gd` (`validar`). Sin cambios para el jugador.
