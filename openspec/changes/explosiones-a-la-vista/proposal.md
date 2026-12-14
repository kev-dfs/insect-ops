## Why

Jugando en línea, el dueño vio dos cosas raras:
- Cuando un insecto llegaba a 0 de vida, su explosión no parecía romper el terreno.
- En las tomas de explosiones (granada, TNT, insectos que explotan), a veces un cerro tapaba lo que pasaba.

## What Changes

- **Explosión al morir:**
  - el hueco pasa de 1 a 1,8 bloques de radio, casi como una granada;
  - sale a la altura de las patas, no del cuerpo, así que se ve en el suelo;
  - el daño no cambia.
- **Tomas sin cerros delante:**
  - antes la cámara de una explosión salía siempre desde la misma esquina y solo subía si quedaba dentro de un bloque;
  - ahora revisa que nada tape la vista. Si algo tapa, da la vuelta alrededor del punto (8 lados) y, si hace falta, sube;
  - vale para los insectos que explotan, la TNT, las minas, la granada en vuelo y el impacto en el turno del bot.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `camara-radar`: las tomas de explosiones buscan un ángulo libre.

## Impact

`scripts/juego.gd` (`vista_libre`), `scripts/config.gd` (`MUERTE_CRATER`), `pruebas/probar_armas.gd`, `pruebas/probar_tnt.gd`.
