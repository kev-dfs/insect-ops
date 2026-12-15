## Why

En las partidas de prueba la metralleta hizo 388 de daño y la granada 2. Medido: la metralleta quitaba 60 a cualquier distancia hasta 15 bloques (más que un bazucazo directo) y con usos infinitos. La granada, en cambio, acierta bien cuando el bot la usa, pero el bot solo la probaba si la bazuca no servía.

## What Changes

- Metralleta: 24 balas (antes 30) y más dispersión (0,05 rad, antes 0,02). Daño medido: 48 a 3-6 bloques, ~37 a 9, ~23 a 12, ~15 a 14. Fuerte de cerca; de lejos le toca a la Espina.
- Bots: aunque la bazuca rinda, el 30 % de las veces también prueban la granada y se quedan con el mejor tiro.

## Impact

- `scripts/config.gd`, `scripts/bot.gd`, texto del selector y LEEME.
- `pruebas/probar_armas.gd` (ráfaga y caída del daño con la distancia).
