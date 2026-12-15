## Why

Jugando con WASD se siente que falta algo en el Shift: en otros juegos sirve para correr. Además se pidió revisar la movilidad de los insectos al saltar, volar y "correr".

**Medidas de hoy (prueba `probar_movimiento`):**
- Caminar: 2 bloques por segundo, igual para todos.
- Salto: sube 1,17 bloques (un escalón de 1 sí, uno de 2 no) y avanza 1,4.
- Gran salto del saltamontes: sube 6,2 y avanza 7,9.
- Vuelo de la libélula: 14,5 bloques en 3 segundos.

Está bien equilibrado, pero en una isla grande caminar se hace lento y saltar un hoyo de 2 bloques no se puede.

## What Changes

- **Shift izquierdo = correr:**
  - Mientras caminas, el insecto va 1,8 veces más rápido (3,6 bloques por segundo).
  - Solo mientras le quede aliento: 2,5 segundos por turno, que se llenan al empezar cada turno.
  - Es un empujón corto, no cambia el equilibrio: en un turno de 40 s recorre unos 84 bloques en vez de 80.
- **Espacio sigue siendo saltar. Saltar corriendo = salto largo:** llega a 2,5 bloques en vez de 1,4 (cruza hoyos de 2). En el aire no gasta aliento.
- **Volando, Shift baja** (Espacio sube), en vez de tener que mirar hacia abajo.
- El aliento se ve como una barrita celeste bajo la vida, solo cuando ya gastaste algo.
- En línea, "correr" viaja con el resto del mando, así que todos ven lo mismo.
- Los bots no corren.

## Capabilities

### New Capabilities

### Modified Capabilities

- `insectos`: correr con Shift, salto largo y bajar volando.

## Impact

- `config.gd`: `CORRER` y `ALIENTO`.
- `insecto.gd`: `aliento`, `corriendo`, `_correr` y el parámetro `correr` de `avanzar`.
- `partida.gd`: llena el aliento al empezar el turno.
- `juego.gd`: Shift en el mando, la ayuda de teclas y bajar volando.
- `partida_red.gd`: corta "correr" si no llegan noticias.
- `insecto_vista.gd`: la barrita de aliento.
- Prueba nueva `probar_movimiento`.
