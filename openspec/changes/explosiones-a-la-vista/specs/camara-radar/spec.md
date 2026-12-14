## ADDED Requirements

### Requirement: Explosiones a la vista
Cuando la cámara muestra una explosión, DEBE (MUST) buscar un ángulo desde donde ningún cerro la tape.

#### Scenario: Cerro delante
- **WHEN** un insecto explota detrás de un cerro, visto desde la toma de siempre
- **THEN** la cámara se va a otro lado alrededor del punto y la explosión se ve
