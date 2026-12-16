## Why

La subida del mar se sentía repentina: solo había un texto en el marcador. El jugador quiere verla venir, como la zona de un battle royale: cuánto falta, en qué nivel va y qué parte se va a inundar.

## What Changes

- Mapa.por_inundar(): las columnas que quedarían bajo el agua en la próxima subida (simulación, sin cambiar nada).
- Medidor del agua sobre el radar (medidor_agua.gd): nivel, barra y cuánto falta; naranja cuando sube al terminar el turno.
- Radar: la zona por inundar a rayas celestes.
- Lámina celeste que late sobre la zona (zona_agua.gd) cuando se acerca, y siempre en el mapa completo.
- Aviso «¡El agua sube al terminar este turno!» y subida visual más lenta.

## Impact

- scripts: mapa, juego, radar, agua_vista, zona_agua (nuevo), medidor_agua (nuevo). Solo dibujo: no cambia la simulación ni la red.
- pruebas/probar_mapa.gd, LEEME, CHANGELOG.
