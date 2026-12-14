## Why

Al terminar las tareas del tutorial la partida seguía igual, sin un cierre claro, y cumplir cada tarea apenas sonaba (el mismo clic de los botones).

## What Changes

- **Sonido por tarea:** cada tarea cumplida suena con un sonido propio ("logro": dos notas que suben). La última suena como un final ("fin").
- **Panel final:** "¡Terminaste el tutorial!", con lo que aprendiste y qué probar después.
  - **Seguir practicando:** cierra el panel y la partida sigue.
  - **Volver al menú:** vuelve al menú.
- **La lista** queda con el título "TUTORIAL TERMINADO ✔".

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `menu-inicio`: el cierre del tutorial.

## Impact

`scripts/tutorial.gd`, `scripts/sonidos.gd` (sonido "logro"), `pruebas/probar_tutorial.gd`.
