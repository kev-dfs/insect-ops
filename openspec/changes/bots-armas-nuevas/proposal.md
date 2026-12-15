## Why

La Espina y el Ramazo llegaron en la 0.12.0, pero los bots no las usaban: jugar contra ellos no mostraba las armas nuevas y, con "solo Espina" o "solo Ramazo" en la partida personalizada, el bot quedaba sin nada que hacer.

## What Changes

- El bot usa la **Espina** cuando tiene un rival a la vista (tiro recto, hasta 40 bloques) y ningún cohete rinde más. Apunta al más débil de los que ve; el error crece con la distancia.
- La Espina también entra entre las armas de cerca que elige al azar (con la metralleta, escopeta y llamas).
- El bot usa el **Ramazo** en vez del golpe sin arma cuando el rival está en la orilla: el empujón lo bota al agua.
- Si solo queda la Espina, el bot ya no se considera "sin armas a distancia".

## Impact

- `scripts/bot.gd` (`blanco_espina`, `al_borde`, `_decidir`, `_disparar`), `scripts/juego.gd` (órdenes `espina` y `ramazo`).
- Pruebas en `pruebas/probar_bot.gd` (`_armas_nuevas`).
