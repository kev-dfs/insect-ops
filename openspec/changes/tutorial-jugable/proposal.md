## Why

El dueño pidió un tutorial para probar las armas, los movimientos y los insectos sin la presión de una partida. Hoy quien abre el juego tiene que aprender todo jugando contra bots que atacan. Más adelante, el modo historia (`openspec/changes/modo-historia`) enseñará de a poco; esto es la práctica libre de base.

## What Changes

- Botón **Tutorial** en el menú principal.
- Partida de práctica: tus 8 insectos (uno de cada tipo) contra 8 muñecos grises que no atacan y pasan su turno solos. Turnos de 90 s, el agua no sube, vida 200, todas las armas.
- A la izquierda, una lista de 11 cosas por probar. Cada una se marca sola cuando la haces: caminar, girar la cámara, saltar, habilidad, bazuca, granada, ataque sin arma, selector de armas, mapa, pasar el turno y probar 4 insectos distintos.
- Al terminar la lista, un aviso dice que ya sabes lo básico; se puede seguir practicando o volver con Esc.

## Capabilities

### New Capabilities

- `tutorial`: la partida de práctica y su lista de pasos.

### Modified Capabilities

Ninguna.

## Impact

`scripts/tutorial.gd` (nuevo), `menu.gd` (botón), `principal.gd` (arma la partida de práctica), `juego.gd` (`bots_quietos`: muñecos que pasan). Prueba nueva `probar_tutorial.gd`.
