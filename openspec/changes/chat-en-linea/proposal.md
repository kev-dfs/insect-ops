## Why

Jugando en línea con amigos, el dueño notó que, sin chat ni voz, es raro jugar sin poder decirse nada.

## What Changes

- **Chat** en la Sala en línea y en la partida:
  - **T** abre una barra abajo a la izquierda. Se escribe y **Enter** manda; **Esc** cierra. Mientras se escribe, las letras no mueven al insecto.
  - **6 mensajes rápidos** para tocar con el mouse: "¡Buena!", "¡Nooo!", "Jajaja", "¡Bien jugado!", "Ups" y "¡Apúrate!".
  - Los mensajes salen con el nombre en el color de cada persona, quedan unos 10 segundos y se van solos. Con la barra abierta se ven los últimos 8.
- **El anfitrión reparte los mensajes,** con el id real de quien escribió (nadie puede hacerse pasar por otro). Máximo 80 letras; los vacíos no salen.
- **Voz:** no se hace por ahora. Es mucho más compleja (micrófono, compresión, ancho de banda del túnel, eco). Se recomienda Discord o una llamada.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `menu-inicio`: el chat del juego en línea.

## Impact

- `scripts/chat.gd` (nuevo).
- `scripts/red.gd` (`decir`, señal `mensaje`).
- `scripts/principal.gd` (crea y cierra el chat con la red).
- `scripts/juego.gd` (no mueve con las teclas mientras se escribe).
- `pruebas/probar_red.gd`.
