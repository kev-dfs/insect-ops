## Why

Todas las partidas sonaban con el mismo tema, cualquiera fuera la isla. Cambiar la música según el lugar le da identidad a cada mapa y ayuda a que las partidas no se sientan iguales.

## What Changes

- Tres temas nuevos, hechos por código como los demás: **Valles** (alegre, Sol mayor), **Ruinas** (misterio, Mi menor, para Ruinas y Pueblo) y **Nevado** (claro, Re mayor, melodía tipo campanitas).
- Llanura y Colinas siguen con el tema de siempre; "tensión" sigue sonando cuando sube el agua.
- Cada tema puede elegir con qué onda va la melodía (`melodia_con`).

## Impact

- `scripts/musica.gd` (temas y `tema_de`), `scripts/sonidos.gd` (se arman al partir), `scripts/juego.gd` (al empezar la partida).
- `pruebas/probar_musica.gd`.
