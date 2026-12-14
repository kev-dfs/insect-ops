## Why

El juego se presenta como "Insectos en guerra por la isla", pero al ganar solo aparece un panel con "¡Gana Rojo!" sobre la vista del mapa. Falta un momento de triunfo que cierre la historia: el ganador se queda con la isla.

## What Changes

- Al ganar, junto al insecto sobreviviente con más vida:
  - sube un mástil y se iza una bandera del color del ganador, con un insecto dibujado, que flamea con el viento;
  - caen papelitos de colores;
  - el insecto salta de alegría;
  - suena una fanfarria.
- La cámara gira lento alrededor de la bandera.
- El panel final aparece a los 3 segundos, a la derecha, para no tapar la bandera. Un clic o una tecla lo muestra antes. Su título dice "¡Rojo conquistó la isla!".
- En un empate no hay bandera: queda la vista del mapa como hoy.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `partida-turnos`: el fin de la partida con ganador muestra la celebración de conquista.

## Impact

Un script nuevo `conquista.gd` (mástil, bandera, papelitos), `juego.gd` (cámara, salto, panel final con espera), `sonidos.gd` (fanfarria), el recorrido de capturas y pruebas.
