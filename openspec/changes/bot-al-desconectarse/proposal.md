## Why

Si alguien se desconectaba en plena partida en línea, nadie jugaba su equipo: la partida podía quedar trabada en su turno.

## What Changes

- **Un bot toma su equipo:**
  - Cuando un invitado se desconecta, el anfitrión elige el paso siguiente y avisa a todos.
  - Justo antes de ese paso, en todos los computadores, ese equipo pasa a ser bot (nivel Normal).
  - Si era su turno, el bot lo sigue desde donde quedó.
  - Sale el aviso "Pedro (Amarillo) se desconectó: ahora lo juega un bot", también en el historial. El marcador lo muestra con "bot".
- **No se puede volver a mitad de partida:** con el "paso a paso a la par" habría que rehacer toda la partida en su computador. Queda para la versión de Steam.
- **Si se va el anfitrión,** la partida termina, como antes.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `partida-turnos`: qué pasa cuando alguien se va en línea.

## Impact

`scripts/partida_red.gd` (`_se_fue`, `_a_bot`, `_aplicar_cambios`), `scripts/juego.gd` (`pasar_a_bot`), `pruebas/probar_red.gd`.
