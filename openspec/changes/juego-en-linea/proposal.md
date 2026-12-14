## Why

Hoy Insect Ops se juega solo en un computador. El dueño quiere que se pueda jugar en línea con amigos y, más adelante, **vender el juego en Steam**. Por eso el camino se elige pensando en Steam desde el principio y sin perder calidad técnica: nada de rebajar el juego para que corra en el navegador.

## What Changes

**Decisión del dueño (2026-12-14):** el destino es Steam, en PC. itch.io sirve como lugar de pruebas privado, con descarga (no navegador). No se usa servidor propio: en Steam, las salas, las invitaciones y el puente entre casas los pone Steam.

Por versiones:

| Versión | Qué | Costo |
|---|---|---|
| 0.4 | Exportar a `.exe` de Windows con la calidad de hoy (Forward+). Página privada en itch.io y subida automática con cada versión | Gratis |
| 0.5 | Red con la "tubería" de Godot (ENet): la Sala y la partida entre dos ventanas en el mismo PC. El anfitrión calcula todo | Gratis |
| 0.6 | Partidas reales con amigos por red local virtual (Tailscale, ZeroTier) o con un puerto abierto. Reglas del anfitrión y votación de mapa en pantalla | Gratis |
| 0.7 | Steam: registrar el juego, GodotSteam, salas e invitaciones de Steam, y un bot que reemplaza al que se desconecta | 100 USD (Steam Direct) |

- La lógica de red se programa una sola vez sobre la red de Godot (`MultiplayerPeer`). Pasar a Steam es cambiar la tubería (ENet por la de GodotSteam), no reescribir el juego.
- **Plan B**, solo si algún día se quiere jugar entre tiendas distintas (por ejemplo, itch.io contra Steam): un servidor puente propio (AWS API Gateway WebSocket + Lambda, o Render).

## Capabilities

### New Capabilities

- `juego-en-linea`: salas, anfitrión que manda, partida sincronizada y desconexiones.

### Modified Capabilities

Ninguna por ahora.

## Impact

- Exportación (`export_presets.cfg`) y CI que arma el `.exe`.
- Módulo de red nuevo (`red.gd`).
- Separar en `juego.gd` lo que decide el anfitrión de lo que se dibuja.
- Más adelante, el plugin GodotSteam.
