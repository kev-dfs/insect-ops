## Why

El dueño jugó en línea con un amigo y le funcionó, pero vio tres cosas:
- No sabía quién era cada uno.
- Siempre entraba un bot, aunque no lo quisieran.
- Los insectos salían al azar.

Faltaba la "página para jugar todos": una Sala en línea como la del menú.

## What Changes

- **Nombre:** en "Jugar en línea" se escribe "Tu nombre" (queda guardado). En la partida se ve "Kevin (Rojo)" en el turno, los avisos y el final; en el marcador va solo el nombre, porque el punto ya dice el color.
- **Sala en línea:** después de Crear o Unirse, todos entran a una Sala:
  - **Arriba, las reglas:** insectos por jugador, mapa, bots (desde 0) y su nivel. Solo el anfitrión las cambia; los demás las ven.
  - **Una columna por persona:** su nombre, su color, los insectos que eligió y si está lista. Los bots van al final, con equipo al azar.
  - **El catálogo de los 8 insectos,** con foto, vida y habilidad. Tocar uno lo agrega a tu equipo; tocar uno de los tuyos lo quita.
  - **Abajo:** "¡Listo!" para cada uno, y "¡Empezar con N personas!" para el anfitrión, que se enciende cuando todos están listos.
- **El anfitrión valida todo:** un invitado no puede cambiar las reglas ni elegir de más. Si el anfitrión cambia el número de insectos, los equipos se recortan y hay que marcar Listo de nuevo.
- **Las demás reglas** (armas, vida, tiempo, agua) son las de la última partida que armó el anfitrión en el menú.
- **Al empezar, la sala se cierra:** nadie más puede entrar.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `menu-inicio`: la Sala en línea y los nombres.

## Impact

- `scripts/sala_red.gd` (nuevo: reglas y validación, sin dibujo).
- `scripts/sala_red_vista.gd` (nuevo: la pantalla).
- `scripts/red.gd` (`sala`, `pedir_sala`, reparto).
- `scripts/principal.gd`.
- `scripts/menu.gd` ("Tu nombre", `solo_fondo`).
- `scripts/marcador.gd`.
- `scripts/partida_red.gd` (no pregunta a la red si ya se cortó).
- `pruebas/probar_red.gd`.
