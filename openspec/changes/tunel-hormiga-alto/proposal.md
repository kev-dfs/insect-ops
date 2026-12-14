## Why

Jugando en línea, el dueño excavó un túnel con la hormiga y la cámara "se volvió loca": no sabía cómo moverse y quedó atrapado. El túnel medía 1 bloque de alto, así que la cámara no cabía detrás de la hormiga. Además, con un cerro más ancho que 5 bloques, el túnel terminaba adentro de la tierra, en un callejón sin salida.

## What Changes

- El túnel mide **2 bloques de alto** (3 si va en bajada). La hormiga cabe con holgura y la cámara entra detrás de ella.
- Si el cerro es más ancho que el largo normal (5), el túnel **sigue hasta salir por el otro lado**, hasta 10 bloques. Pasado el largo normal, solo sigue mientras haya tierra por delante, y solo si así sale. Si ni con 10 sale, queda de 5 como antes: enterrarse más hondo dejaba a la hormiga donde nadie la alcanzaba (los bots se quedaban sin poder terminar la partida).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `insectos`: el túnel de la hormiga.

## Impact

`scripts/insecto.gd` (`_planear_tunel`), `scripts/config.gd` (`TUNEL_TOPE`), `pruebas/probar_partida.gd`.
