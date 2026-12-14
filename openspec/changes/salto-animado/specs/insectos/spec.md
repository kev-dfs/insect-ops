## ADDED Requirements

### Requirement: Salto con cuerpo
Al saltar, un insecto DEBE (MUST) mostrar con el cuerpo y las patas que despega, que está en el aire y que aterriza, sin cambiar su movimiento.

#### Scenario: Aterrizaje
- **WHEN** un insecto cae al suelo después de un salto
- **THEN** su cuerpo se aplasta un momento y sus patas se doblan antes de volver a la forma normal

#### Scenario: Escalón
- **WHEN** un insecto baja un escalón caminando
- **THEN** no se aplasta
