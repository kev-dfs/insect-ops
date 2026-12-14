## Why

El dueño notó que, cuando un insecto queda fuera con vida 0, la cámara vuelve al que atacó: la explosión del que quedó fuera (y a quién alcanza) solo se escucha "en algún lado del mapa". Pasaba porque la cámara solo seguía las explosiones en el turno de un bot; en el turno de una persona se quedaba en su insecto.

## What Changes

- Lo que pasa solo después de un ataque (un insecto que explota al quedar fuera, TNT en cadena, una mina) se muestra en el turno de cualquiera, persona o bot.
- La cámara va al próximo insecto que va a explotar (lo sigue si va volando), se queda mirando la explosión y, si alcanza a otro que también queda fuera, va a ese. Recién al terminar la última vuelve al juego y cambia el turno.
- Mientras alguien está apuntando, la cámara no se mueve sola (por ejemplo, si la hormiga pica una TNT al excavar).
- La espera entre que el insecto cae y explota sube de 0,6 a 1,0 s, para que la cámara alcance a llegar.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `camara-radar`: la cámara muestra lo que pasa solo (explosiones de los que quedan fuera, TNT, minas) en el turno de cualquiera.

## Impact

`scripts/juego.gd` (`_mirar_suceso`, `_elegir_toma`, muertes, TNT y minas), `config.gd` (`MUERTE_ESPERA`). Prueba nueva en `probar_tnt.gd`. El cambio de turno espera a que termine lo que muestra la cámara: los turnos con muertes duran 1–2 s más.
