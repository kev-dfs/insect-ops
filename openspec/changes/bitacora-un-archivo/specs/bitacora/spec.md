## ADDED Requirements

### Requirement: Bitácora en un solo archivo

La bitácora MUST guardarse en un solo archivo donde cada sesión se agrega al final con su fecha, y MUST conservar solo las últimas 10 sesiones.

#### Scenario: Abrir el juego otra vez
- **WHEN** se abre el juego después de una partida con errores
- **THEN** la sesión anterior sigue en el mismo archivo, antes de la nueva

#### Scenario: Muchas sesiones
- **WHEN** ya hay 10 sesiones y se abre el juego
- **THEN** se borra la más vieja y quedan 10
