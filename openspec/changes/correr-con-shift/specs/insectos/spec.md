## ADDED Requirements

### Requirement: Correr con Shift

El insecto activo MUST correr a 1,8 veces la velocidad de caminar mientras se mantiene Shift, se camina y le queda aliento. El aliento MUST ser de 2,5 segundos y llenarse al empezar cada turno. Sin aliento, MUST volver a caminar normal.

#### Scenario: Corre y se cansa

- **WHEN** la persona camina con Shift más de 2,5 segundos
- **THEN** corre 2,5 segundos y después camina a la velocidad normal

#### Scenario: Salto largo

- **WHEN** salta mientras corre
- **THEN** el salto llega más lejos que sin correr, y en el aire no gasta aliento

### Requirement: Bajar volando con Shift

Mientras la libélula vuela, Shift MUST hacerla bajar (y Espacio subir).

#### Scenario: Baja

- **WHEN** la libélula vuela y se mantiene Shift
- **THEN** baja
