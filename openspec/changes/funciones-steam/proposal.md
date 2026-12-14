## Why

El dueño decidió vender Insect Ops en Steam (ver `openspec/changes/juego-en-linea`). Steam trae de regalo muchas cosas que los jugadores esperan: logros, amigos, guardado en la nube, invitaciones. Algunas cuestan casi nada y otras son un proyecto entero. Esta propuesta las ordena para hacer primero las que más rinden.

**El "login con tu usuario" lo da Steam.** El jugador ya entró a Steam antes de abrir el juego: el juego solo le pregunta a Steam quién es (nombre y foto). No se programa un login propio, ni contraseñas, ni cuentas.

## What Changes

### Tabla resumen

Esfuerzo: **bajo** = un par de días; **medio** = una a dos semanas; **alto** = un mes o más. "GodotSteam" = necesita el complemento que conecta Godot con Steam.

| # | Función | Qué es, en simple | ¿Vale la pena? | Esfuerzo | ¿GodotSteam? |
|---|---|---|---|---|---|
| 1 | **Remote Play Together** | Steam transmite la pantalla del anfitrión a sus amigos y les manda sus controles por internet. El modo local (varias personas en un PC) se vuelve en línea **sin programar red** | **Sí, victoria rápida.** Insect Ops ya es por turnos en un PC: calza perfecto. Solo el anfitrión compra el juego | Bajo | No |
| 2 | **Login y nombre de Steam** | Leer el nombre y la foto del jugador para la Sala y el historial | Sí: viene con todo lo demás | Bajo | Sí |
| 3 | **Logros (achievements)** | Trofeos que salen en el perfil de Steam, con aviso emergente y "% de jugadores que lo tienen" | **Sí, mucho.** Los jugadores de Steam los buscan. Se arman sobre los trofeos propios (`openspec/changes/logros`) | Bajo (con los trofeos propios hechos) | Sí |
| 4 | **Steam Cloud** | Guarda ajustes, trofeos y progreso de historia en la nube; si cambias de PC, sigue igual | Sí. Con "Auto-Cloud" se configura en la página de Steamworks **sin tocar el código**: solo se indica la carpeta `user://` | Bajo | No (con Auto-Cloud) |
| 5 | **Steam Playtest** | Prueba cerrada gratis dentro de Steam: la gente pide entrar desde la página del juego | Sí, después de itch.io y antes de vender. Gratis, no tiene reseñas y deja agregar a la lista de deseos | Bajo | No |
| 6 | **Rich Presence** | Texto que ven tus amigos: "Jugando en Valles, turno 12". Con salas, aparece "Unirse" en la lista de amigos | Sí: barato y hace que el juego se vea vivo | Bajo | Sí |
| 7 | **Estadísticas del jugador** | Números que Steam guarda por jugador (partidas ganadas, daño total, bajas). Sirven para logros de "acumula X" | Sí, junto con los logros | Bajo | Sí |
| 8 | **Tablas de puntaje con filtro de amigos** | Rankings: global, "alrededor mío" y **solo amigos**. Compara cómo te va contra tus amigos | Sí, pero necesita un puntaje que tenga sentido: estrellas del modo historia, desafío diario con semilla fija o "victorias contra bots difíciles" | Medio | Sí |
| 9 | **Invitaciones y salas (lobbies)** | Crear sala, invitar desde la lista de amigos, unirse desde su perfil | Sí: es la versión 0.7 de `juego-en-linea` | Alto (es la red completa) | Sí |
| 10 | **Steam Input y Steam Deck** | Jugar con control (mando). Para el sello "Verificado en Steam Deck": todo se maneja con el control, los botones en pantalla se ven como los del control, texto legible y teclado en pantalla | Sí, a mediano plazo. Hoy se juega con mouse y teclado: apuntar con palanca y el selector de armas piden trabajo | Medio a alto | Opcional (Steam Input sí; un control básico funciona con Godot solo) |
| 11 | **Workshop** | Los jugadores suben y bajan contenido: semillas de mapa, reglas favoritas, misiones | Más adelante. Primero, "compartir semilla" como texto (gratis y sin Steam). Workshop cuando haya editor de mapas | Medio a alto | Sí |
| 12 | **Timeline / Grabación de partidas** | Steam graba la partida; el juego marca momentos ("TNT en cadena", "Ganó Azul") en la línea de tiempo | Sí, barato: la grabación funciona sola; las marcas son unas pocas llamadas | Bajo | Sí (la versión debe traer la interfaz de Timeline) |

### Orden recomendado

1. **Ya (versión 0.4–0.5, sin GodotSteam):** marcar Remote Play Together en la página de Steam y probarlo; Steam Cloud con Auto-Cloud; preparar Steam Playtest para cuando haya App ID.
2. **Con GodotSteam (versión 0.7):** nombre de Steam, logros y estadísticas (conectar los trofeos propios), Rich Presence, Timeline.
3. **Junto con la red de Steam:** salas e invitaciones (ya planeado en `juego-en-linea`).
4. **Después del modo historia:** tablas de puntaje con filtro de amigos (las estrellas por misión dan un buen puntaje).
5. **Más adelante:** control y Steam Deck; Workshop.

### Remote Play Together: la victoria rápida

- Steam incluye solo a los juegos con multijugador local. Valve dice que soporta oficialmente hasta 4 jugadores (pueden entrar más, pero con menos calidad).
- Los invitados **no necesitan comprar el juego** y pueden entrar con un enlace, incluso sin cuenta de Steam.
- Calza con Insect Ops porque es por turnos: el retraso de la transmisión casi no se nota.
- Detalle a revisar: hoy cada persona juega con el mouse y el teclado del anfitrión. Con Remote Play, el anfitrión puede dejar que cada invitado use su propio mouse y teclado (o control), que llegan al juego como si estuvieran conectados al PC del anfitrión. No se encontró documentación que lo detalle para mouse: hay que probar que el que juega su turno pueda apuntar sin que el mouse de otro lo moleste.

## Capabilities

### New Capabilities

- `funciones-steam`: lo que el juego usa de Steam (identidad, logros, nube, presencia, puntajes, grabación) y cómo sigue funcionando sin Steam.

### Modified Capabilities

Ninguna.

## Impact

- Plugin GodotSteam (versión GDExtension para Godot 4) desde la versión 0.7.
- Un módulo nuevo `steam.gd` que **no hace nada** si Steam no está (itch.io, pruebas, `JUGAR.bat`).
- Configuración en el sitio de Steamworks: logros, estadísticas, tablas, Auto-Cloud, archivo de textos de Rich Presence, banderas de la página de la tienda (Remote Play Together, Timeline).
- Costo: los 100 USD de Steam Direct ya contados en `juego-en-linea`. Todo lo de esta propuesta es gratis después.

## Fuentes

Detalle en `investigacion.md`. Principales:

- Remote Play: https://partner.steamgames.com/doc/features/remoteplay
- Logros: https://partner.steamgames.com/doc/features/achievements
- Tablas de puntaje: https://partner.steamgames.com/doc/features/leaderboards
- Steam Cloud: https://partner.steamgames.com/doc/features/cloud
- Rich Presence: https://partner.steamgames.com/doc/features/enhancedrichpresence
- Playtest: https://partner.steamgames.com/doc/features/playtest
- Timeline: https://partner.steamgames.com/doc/features/timeline
- Steam Deck: https://partner.steamgames.com/doc/steamdeck/compat
- Workshop: https://partner.steamgames.com/doc/features/workshop
- GodotSteam: https://github.com/GodotSteam/GodotSteam
