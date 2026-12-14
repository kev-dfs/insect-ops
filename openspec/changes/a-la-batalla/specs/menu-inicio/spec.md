## ADDED Requirements

### Requirement: Elección de equipos en paralelo
El paso 3 DEBE (MUST) mostrar en una sola pantalla una columna por jugador, donde cada persona elige sus insectos en cualquier orden y marca "¡Listo!". Los bots DEBEN (MUST) aparecer con su equipo sorteado y listos. Cada insecto elegido DEBE (MUST) verse como una tarjeta con su retrato, el color del jugador y su número.

#### Scenario: Tres personas eligen
- **WHEN** juegan tres personas
- **THEN** se ven tres columnas a la vez y cada una puede completar su equipo en el orden que quiera

#### Scenario: Todos listos
- **WHEN** todas las columnas están listas
- **THEN** se activa "¡A la batalla!"

### Requirement: Pantalla ¡A la batalla!
Antes de empezar DEBE (MUST) aparecer una pantalla con todos los equipos frente a frente, con "Atrás" y "¡Jugar!". La partida DEBE (MUST) usar exactamente esos insectos.

#### Scenario: Con bots
- **WHEN** juegan una persona y dos bots
- **THEN** se ven los tres equipos, y los insectos de los bots son los que aparecen en la partida

#### Scenario: Partida rápida
- **WHEN** se elige Partida rápida
- **THEN** se juega directo, sin la sala ni esta pantalla

### Requirement: Permisos de anfitrión y votación
Cada columna DEBE (MUST) poder cambiarla solo su dueño. Las reglas base DEBE (MUST) cambiarlas solo el anfitrión. Cuando hay más de un dueño, el mapa DEBE (MUST) poder votarse: gana el más votado y un empate se sortea igual para todos.

#### Scenario: Un invitado intenta cambiar las reglas
- **WHEN** un jugador que no es anfitrión intenta cambiar la vida base
- **THEN** el cambio no se hace

#### Scenario: Votación con empate
- **WHEN** dos jugadores votan Colinas y dos votan Valles
- **THEN** el mapa se sortea entre esos dos, con el mismo resultado para todos
