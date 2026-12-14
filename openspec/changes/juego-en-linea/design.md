## Context

El juego es por turnos: en cada momento juega una sola persona y se mandan pocos datos. Hoy todo pasa en un solo programa (`juego.gd` decide y dibuja a la vez), sin red. El destino final es Steam, en PC.

## Decisiones

### 1. Nada de versión de navegador
La web obliga a cambiar el modo de dibujo a "Compatibilidad" (menos sombras y efectos). Como Steam es PC, se mantiene Forward+ y se prueba con el `.exe`.

### 2. itch.io para pruebas privadas
- Página con clave (visibilidad restringida), con el `.exe` como descarga.
- El CI de GitHub arma el `.exe` en cada etiqueta, lo adjunta al Release y, si existe el secreto `BUTLER_API_KEY`, lo sube a itch.io con `butler`. Sin el secreto, ese paso se salta.
- Los amigos usan la app de itch.io, que actualiza el juego sola.

### 3. El anfitrión manda, todos calculan "a la par" (lockstep)
**Decisión de la 0.5 (2026-12-14), cambia lo que decía el borrador:** en vez de mandar el estado entero (bloques, insectos, proyectiles, efectos), todos los computadores corren la misma simulación con los mismos mandos, como los juegos clásicos de gusanos.
- `juego.paso(delta, mando)` es toda la simulación. No lee teclado ni cámara: lo que la persona hace llega en el `mando` (dirección, subir, giro, inclinación, punto de la mira, marca y rumbo del avión, y acciones como saltar, elegir arma, apretar y soltar el disparo).
- `partida_red.gd`: el anfitrión da cada paso con el mando que corresponde (el suyo, el del invitado al que le toca, o nada si juega un bot) y se lo manda a todos. Los invitados dan los mismos pasos en el mismo orden.
- Todo el azar sale de la semilla de la partida. Los efectos visuales usan azar propio, que no cambia nada del juego.
- Cada 60 pasos el anfitrión manda una "huella" (`juego.huella()`); si un invitado saca otra, queda anotado como desincronizado.
- Ventajas: se manda muy poco, y explosiones, sonidos y avisos salen solos en cada pantalla. El que juega ve su insecto con el retraso de ida y vuelta al anfitrión; su cámara y su mira responden al instante.
- Riesgo: que algo de la simulación dependa de cada pantalla. La prueba `probar_red.gd` lo vigila: dos partidas conectadas deben terminar con la misma huella, el mismo historial y las mismas vidas.

### 4. Una sola lógica, tuberías intercambiables
- Todo va por la red de alto nivel de Godot (`MultiplayerAPI`, RPC) sobre un `MultiplayerPeer`.
- Pruebas: `ENetMultiplayerPeer` (gratis, sin servidor). Por internet: red local virtual (Tailscale o ZeroTier) o un puerto abierto en el router del anfitrión.
- Steam: `SteamMultiplayerPeer` de GodotSteam. Las salas de Steam (lobbies) reemplazan al código y la clave; las invitaciones salen de la lista de amigos de Steam.
- No se usa el App ID 480 ("Spacewar") para probar: hay reportes de salas que fallan y va contra los términos. Se prueba con el App ID propio del juego.

### 5. La Sala ya está lista para la red
`sala.gd` trae dueños, anfitrión, "¡Listo!" y votación. En línea, cada acción de la Sala (`elegir`, `quitar`, `marcar_listo`, `votar`) pasa a ser un mensaje que el anfitrión valida con los mismos permisos.

## Riesgos
- **GodotSteam:** revisar que su versión calce con Godot 4.7 al llegar a la 0.7.
- **Partidas grandes:** con 8 jugadores el mapa es de 112×112; se mandan solo los cambios, nunca el mapa entero.

## Preguntas para el dueño (pendientes)
1. ¿Partidas en línea con personas y bots mezclados? (Propuesta: sí.)
2. ¿Máximo 8 jugadores en línea, igual que en local? (Propuesta: sí.)
3. ¿Celular algún día? Pide controles táctiles nuevos; no entra en este plan.
