## Why

Al armar una partida no se podía quitar la metralleta si ya no estaba la bazuca, sin explicar por qué: la regla venía de cuando había 3 armas. Además, la "TNT escondida en el mapa" aparecía entre las armas aunque no es un arma, y los insectos por jugador estaban en la pantalla de jugadores en vez de con las demás reglas.

## What Changes

- Basta con dejar **cualquier arma** marcada, menos "Dejar TNT" sola (no tiene con qué explotar). Si se intenta quitar la última, queda marcada y aparece un aviso que lo explica.
- La TNT escondida pasa al bloque **Mapa y agua**.
- "Insectos por jugador" pasa a la pantalla **2 · La partida**, en Reglas, junto con el tamaño del mapa que resulta.
- Las opciones que llegan desde fuera del menú usan la misma regla de armas.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `configuracion-partida`: qué va en cada pantalla y la regla de armas activas.

## Impact

`menu.gd`, `principal.gd` (revisión de opciones y recorrido de capturas), `probar_bitacora.gd`, LEEME.
