## ADDED Requirements

### Requirement: Aviso de los últimos segundos

En los últimos 5 segundos del turno, el juego MUST sonar un tic por segundo (más agudo en los 3 últimos) y MUST mostrar el reloj en rojo.

#### Scenario: Se acaba el tiempo

- **WHEN** quedan 5 segundos o menos del turno
- **THEN** suena un tic por segundo y el número se pone rojo

### Requirement: Reacciones de los insectos

Al atacar, el insecto MUST mostrar un grito según el arma ("¡Aleluya!" con coro para la granada). Al recibir daño, MUST mostrar cara de enojo, y los compañeros del atacante MUST reírse (si no se dañó él mismo). Si el que juega queda quieto 5 segundos, MUST salir una nube de pensar que se va al moverse.

#### Scenario: Granada

- **WHEN** se lanza una granada
- **THEN** el insecto grita "¡Aleluya!" y suena un coro

#### Scenario: Daño

- **WHEN** un insecto recibe daño de un rival
- **THEN** pone cara de enojo y los compañeros del rival se ríen

#### Scenario: Pensando

- **WHEN** la persona no se mueve en 5 segundos de su turno
- **THEN** sale una nube "mmm…" que se va al moverse
