## ADDED Requirements

### Requirement: Los pasos de una partida nueva caben en pantalla

En cada paso de "Nueva partida", los botones de abajo MUST quedar dentro de la pantalla de 1280 × 720, con 13 armas y con 8 equipos. El encabezado MUST decir solo "Paso N de 3", sin repetir el título.

#### Scenario: 13 armas

- **WHEN** se abre el paso 2 con las 13 armas
- **THEN** se ven "Atrás" y "Elegir insectos"

#### Scenario: 8 equipos

- **WHEN** se abre el paso 3 con 8 equipos
- **THEN** se ven los 8 equipos y "¡A la batalla!"
