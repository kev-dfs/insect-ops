## ADDED Requirements

### Requirement: Todo cabe en la pantalla

Toda pantalla y ventana del juego MUST caber en 1280 × 720 con hasta 8 jugadores y 4 insectos cada uno, y una prueba automática MUST revisarlo.

#### Scenario: Historial con 8 jugadores

- **WHEN** en una partida de 8 jugadores se abre el historial (J)
- **THEN** la ventana completa queda dentro de la pantalla

#### Scenario: Paso 3 con 8 equipos

- **WHEN** se arma una partida de 8 jugadores con 4 insectos y se llega al paso 3
- **THEN** se ven todas las tarjetas y el botón ¡A la batalla!
