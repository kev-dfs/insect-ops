# menu-inicio Specification

## Purpose

Permite comenzar una partida eligiendo contra quién jugar y con qué insectos, y volver a jugar al terminar.

## Requirements

### Requirement: Elegir modo de juego
El menú de inicio DEBE (MUST) preguntar si se juega contra el bot o 2 jugadores en el mismo computador.

#### Scenario: Contra el bot
- **WHEN** el jugador elige "Contra el bot"
- **THEN** el equipo 1 lo controla la persona y el equipo 2 el computador

#### Scenario: Dos jugadores
- **WHEN** el jugador elige "2 jugadores"
- **THEN** ambos equipos se controlan por turnos con el mismo teclado y mouse

### Requirement: Elegir dificultad
Al jugar contra el bot, el menú DEBE (MUST) permitir elegir entre Fácil, Normal y Difícil.

#### Scenario: Partida difícil
- **WHEN** el jugador elige "Difícil"
- **THEN** el bot juega con ese nivel y la pantalla lo indica en su turno

### Requirement: Elegir insectos
Antes de la partida, cada persona DEBE (MUST) elegir los 3 insectos de su equipo entre los 4 tipos, pudiendo repetir.

#### Scenario: Equipo con repetidos
- **WHEN** una persona elige 2 libélulas y 1 hormiga
- **THEN** la partida comienza con ese equipo

#### Scenario: Equipo del bot
- **WHEN** se juega contra el bot
- **THEN** el equipo del computador se arma al azar

### Requirement: Fin de la partida
Al terminar la partida, el juego DEBE (MUST) mostrar el resultado y permitir jugar otra vez o volver al menú.

#### Scenario: Jugar otra vez
- **WHEN** la partida terminó y se elige "Jugar otra vez"
- **THEN** comienza una partida nueva con los mismos equipos y un mapa nuevo
