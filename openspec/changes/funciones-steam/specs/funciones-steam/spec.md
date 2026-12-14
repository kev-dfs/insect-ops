## ADDED Requirements

### Requirement: El juego funciona sin Steam
Todas las funciones de Steam DEBEN (MUST) ser opcionales. Si Steam no está abierto, o el juego viene de itch.io o de `JUGAR.bat`, el juego DEBE (MUST) abrir y jugarse igual, sin mensajes de error.

#### Scenario: Copia de itch.io
- **WHEN** un amigo abre la versión descargada de itch.io sin Steam
- **THEN** el juego abre normal, los trofeos se guardan solo en su PC y no aparece ningún error de Steam

### Requirement: Identidad de Steam sin login propio
El juego NO DEBE (MUST NOT) pedir usuario ni contraseña. Con Steam abierto, DEBE (MUST) usar el nombre de Steam del jugador como nombre por defecto en la Sala.

#### Scenario: Abrir desde Steam
- **WHEN** un jugador abre el juego desde Steam y crea una partida
- **THEN** el primer jugador de la Sala aparece con su nombre de Steam

### Requirement: Logros de Steam
Cada trofeo propio del juego DEBE (MUST) tener un logro de Steam con el mismo identificador. Al ganarse un trofeo con Steam abierto, DEBE (MUST) desbloquearse también en Steam. Los trofeos ganados antes sin Steam DEBEN (MUST) subirse la primera vez que se abre con Steam.

#### Scenario: Trofeo con Steam
- **WHEN** la hormiga deja fuera a un rival con su mordida
- **THEN** aparece el aviso de "Mordida de gracia" del juego y también el de Steam

#### Scenario: Trofeos ganados antes
- **WHEN** alguien jugó en itch.io, ganó 5 trofeos y después compra el juego en Steam en el mismo PC
- **THEN** al abrirlo con Steam, esos 5 logros quedan desbloqueados en su perfil

### Requirement: Guardado en la nube
Ajustes, trofeos y progreso DEBEN (MUST) guardarse en una sola carpeta dentro de `user://`, para que Steam Cloud (Auto-Cloud) la copie sin cambiar el código.

#### Scenario: Cambio de PC
- **WHEN** el jugador avanza el modo historia en un PC y abre el juego desde Steam en otro
- **THEN** encuentra su progreso, sus trofeos y su volumen tal como los dejó

### Requirement: Presencia para los amigos
Con Steam abierto, el juego DEBE (MUST) mostrar a los amigos qué está haciendo el jugador: en el menú, en la Sala o jugando (con mapa y turno).

#### Scenario: Partida en curso
- **WHEN** el jugador está en el turno 12 de una partida en Valles
- **THEN** sus amigos ven en Steam "Jugando en Valles, turno 12"

### Requirement: Puntajes contra amigos
Cuando haya tablas de puntaje, el juego DEBE (MUST) mostrar al menos dos vistas: todos los jugadores y solo amigos.

#### Scenario: Comparar con amigos
- **WHEN** el jugador abre la tabla de una misión y elige "Amigos"
- **THEN** ve solo a sus amigos de Steam ordenados por puntaje, con él incluido

### Requirement: Remote Play Together
El modo local DEBE (MUST) poder jugarse con Remote Play Together: el que tiene el turno DEBE (MUST) poder apuntar y disparar sin que los controles de los demás lo interrumpan.

#### Scenario: Partida con amigos remotos
- **WHEN** el anfitrión invita a dos amigos por Remote Play Together y le toca a uno de ellos
- **THEN** ese amigo juega su turno desde su casa y los demás lo ven en directo
