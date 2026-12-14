# Spec Delta

## REMOVED Requirements

### Requirement: Elegir modo de juego
**Reason**: La pantalla de configuración define cada jugador por separado.
**Migration**: Ver `configuracion-partida`, "Jugadores de la partida".

### Requirement: Elegir dificultad
**Reason**: El nivel ahora se elige por cada bot.
**Migration**: Ver `configuracion-partida`, "Nivel por bot".

## MODIFIED Requirements

### Requirement: Elegir insectos
Antes de la partida, cada Persona DEBE (MUST) elegir sus insectos, en la cantidad configurada, entre los 4 tipos y pudiendo repetir.

#### Scenario: Equipo con repetidos
- **WHEN** son 3 insectos por jugador y una persona elige 2 libélulas y 1 hormiga
- **THEN** ese jugador parte con ese equipo

#### Scenario: Varias personas
- **WHEN** hay más de una Persona
- **THEN** eligen una después de otra, viendo el color de quien elige

#### Scenario: Equipo del bot
- **WHEN** un jugador es Bot
- **THEN** su equipo se arma al azar

### Requirement: Fin de la partida
Al terminar la partida, el juego DEBE (MUST) mostrar el resultado y permitir jugar otra vez o volver al menú.

#### Scenario: Jugar otra vez
- **WHEN** la partida terminó y se elige "Jugar otra vez"
- **THEN** comienza una partida nueva con los mismos jugadores, equipos y opciones, y un mapa nuevo
