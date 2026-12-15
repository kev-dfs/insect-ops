## Why

Varias veces una pantalla se salió del borde (los pasos de "Nueva partida", el paso 3 con 8 equipos) y se vio recién al jugar. Hace falta una prueba que lo revise sola en cada cambio.

## What Changes

- Prueba nueva `pruebas/probar_pantallas.gd`: recorre el menú (inicio, ajustes, trofeos, historia, en línea), los 3 pasos de "Nueva partida" con 2 y 8 jugadores y 1 y 4 insectos (con sus pestañas, Munición y Mapa y agua) y, en partida con 8 jugadores, la ayuda (F1), el selector de armas, el historial, las estadísticas y la pausa. Avisa si algo visible se sale de los 1280 × 720.
- Arreglo que encontró: el historial (J) con más de 4 jugadores medía 744 de alto; ahora la lista se achica lo que ocupa la segunda fila del resumen.

## Capabilities

### Modified Capabilities

- `menu-inicio`: todas las pantallas caben en 1280 × 720, revisado por una prueba.
