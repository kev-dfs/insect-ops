## Why

El dueño quiere una presentación al empezar cada partida: un paneo aéreo del mapa junto a los equipos. Además, en el marcador no se distinguía el orden de los turnos ni quién era persona y quién bot.

## What Changes

- **Presentación** (`presentacion.gd`): al empezar, unos 6,5 segundos.
  - La cámara vuela alrededor de la isla, alta, y al final baja detrás del insecto que parte.
  - Un panel a la izquierda muestra "Isla Colinas", cuántos jugadores e insectos hay y una fila por jugador en el orden de los turnos: J1, J2…, el nombre en su color, "Persona" o "Bot normal" y sus insectos.
  - La isla se ve a la derecha del panel; la ayuda de teclas, la mira, la ficha y la barra de armas se esconden durante el paneo.
  - En una partida local cualquier tecla o clic la salta. En línea no se salta.
- **La partida espera** en "Prepárate…" durante la presentación (`Partida.esperar`). Es parte de la simulación, así que en línea pasa igual en todos los computadores y sigue sincronizada.
- No sale en el tutorial, la historia ni las pruebas que no pasan por el menú.
- **Marcador:** las filas van en el orden de los turnos, empezando por el que partió, con J1, J2… a la izquierda, y "bot" en gris al lado del nombre de los bots. El nombre se acorta según el espacio, no a 9 letras fijas.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `partida-turnos`: presentación al empezar y orden de turnos en el marcador.

## Impact

- `scripts/presentacion.gd` (nuevo).
- `scripts/juego.gd` (paneo, saltar, pantalla limpia).
- `scripts/partida.gd` (`esperar`).
- `scripts/marcador.gd`.
- `scripts/mision.gd`.
- `scripts/principal.gd`.
- `pruebas/probar_principal.gd`.
