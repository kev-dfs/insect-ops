## Why

En el tutorial, una tarea hecha fuera del orden de la lista no se marcaba; al mirar el mapa se marcaban solas las dos últimas (pasar el turno contaba cualquier cambio de turno); y al terminar el reloj de la partida seguía corriendo detrás del panel final.

## What Changes

- Cada tarea se marca cuando se cumple, en cualquier orden; la flecha ▶ sugiere la primera que falta.
- «Termina tu turno» cuenta solo con Enter (juego.pasadas).
- Al completar todo, la partida queda en pausa; Seguir practicando la reanuda.

## Impact

- scripts/tutorial.gd, scripts/juego.gd, pruebas/probar_tutorial.gd, LEEME, CHANGELOG.
