## ADDED Requirements

### Requirement: Presentación al empezar
Al empezar una partida desde el menú o en línea, el juego DEBE (MUST) mostrar un paneo de la isla con los jugadores en el orden de los turnos, y la partida DEBE (MUST) esperar a que termine.

#### Scenario: Partida nueva
- **WHEN** empieza una partida de 4 jugadores, 2 personas y 2 bots
- **THEN** se ve un panel con J1 a J4 en el orden de los turnos, cada uno con "Persona" o "Bot" y sus insectos, mientras la cámara vuela sobre la isla

#### Scenario: Saltar
- **WHEN** en una partida local se aprieta una tecla durante la presentación
- **THEN** la presentación termina y empieza el turno

### Requirement: Orden de turnos en el marcador
El marcador DEBE (MUST) mostrar los jugadores en el orden de los turnos, numerados, y marcar a los bots.

#### Scenario: Bot en el marcador
- **WHEN** el segundo en jugar es un bot
- **THEN** su fila dice J2 y "bot" al lado del nombre
