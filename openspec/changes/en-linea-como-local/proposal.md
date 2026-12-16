## Why

La partida en línea tenía su propia pantalla (Sala en línea), distinta de "Nueva partida": no dejaba elegir color, nivel de cada bot ni varias reglas, y se veía diferente. El dueño pidió que fueran lo mismo, incluso visualmente.

## What Changes

- La Sala en línea (`sala_red_vista.gd`) desaparece: `menu.gd` dibuja en línea los mismos pasos de Nueva partida con lo que trae la sala de la red.
- `sala_red.gd` guarda la partida que se arma (jugadores con dueño, nombre, color, equipo, listo y voto, más las reglas) y el paso. El anfitrión la valida: manda la partida de su menú, lleva los pasos y maneja los bots; cada uno elige su color, vota y arma su columna.
- Las personas aparecen solas al conectarse (antes de los bots); si no caben, sale un bot.
- Paso nuevo solo en línea: Voten el mapa.

## Impact

- `scripts/menu.gd`, `sala_red.gd`, `red.gd`, `principal.gd`, `chat.gd`; se borra `sala_red_vista.gd`.
- `pruebas/probar_red.gd` (sala y pantallas en línea), LEEME, README y CHANGELOG.
