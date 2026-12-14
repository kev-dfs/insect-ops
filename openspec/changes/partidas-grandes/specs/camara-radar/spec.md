# Spec Delta

## ADDED Requirements

### Requirement: Distinguir a los jugadores
Cada jugador DEBE (MUST) tener un color propio, usado en sus insectos, su vida, el radar y los avisos: rojo, amarillo, morado, blanco, naranjo, rosado, negro y turquesa.

#### Scenario: Partida de 8
- **WHEN** juegan 8 jugadores
- **THEN** los 8 colores se distinguen en el radar y sobre los insectos

### Requirement: Mapas grandes
El mapa completo DEBE (MUST) mostrar la isla entera en cualquier tamaño, y el radar, los rivales cercanos.

#### Scenario: Mapa de 112
- **WHEN** se presiona M en un mapa de 112
- **THEN** se ve toda la isla y se ubica cada insecto

### Requirement: Marcador
La pantalla DEBE (MUST) mostrar por cada jugador sus insectos vivos y eliminados, la vida de cada uno y el total.

#### Scenario: Pierde un insecto
- **WHEN** un insecto queda eliminado
- **THEN** su tramo se marca con una cruz y el total baja
