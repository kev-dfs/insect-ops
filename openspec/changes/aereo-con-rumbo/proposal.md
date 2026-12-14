## Why

Al probar el ataque aéreo, el dueño sintió que el avión viene siempre de la misma dirección. El juego ya permite girarlo (clic derecho, de a 45°), pero no se nota: la marca son 5 cubitos en fila, que se ven iguales en un sentido y en el otro, nada dice de dónde viene el avión y la ayuda no explica cómo girarlo.

## What Changes

- **Flecha de pasada en el suelo**: una franja que cruza las 5 marcas con una punta de flecha hacia donde va el avión, más una silueta del avión en el borde por donde entra.
- **Girar más fino y más fácil**: la rueda del mouse gira de a 15° mientras se apunta el aéreo; el clic derecho sigue girando de a 45°.
- **Vista desde arriba** al apuntar el aéreo, para ver la línea completa y el terreno alrededor (con M sigue la vista del mapa entero).
- **Ayuda en pantalla** mientras se apunta: "Mover: mouse o WASD · Girar: rueda o clic derecho · Bombardear: clic".
- El rumbo inicial sigue siendo hacia donde mira la cámara.

## Capabilities

### Modified Capabilities
- `armas`: el ataque aéreo muestra y deja elegir el rumbo. Complementa el requisito "Ataque aéreo" del cambio `armas-nuevas`.

## Impact

- `scripts/juego.gd` (marca, flecha, rueda, cámara y ayuda al apuntar), `LEEME.md`, `pruebas/probar_arsenal.gd`.
