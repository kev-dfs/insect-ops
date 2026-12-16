## ADDED Requirements

### Requirement: La gota de rocío moja

Un insecto alcanzado por la gota de rocío MUST quedar mojado: en su próximo turno no puede usar su habilidad ni correr. Al terminar ese turno MUST dejar de estar mojado.

#### Scenario: Rival mojado
- **WHEN** la gota alcanza a un rival
- **THEN** en su próximo turno empieza sin estamina y sin poder usar Q, con un aviso

#### Scenario: Se seca
- **WHEN** termina el turno del insecto mojado
- **THEN** en su turno siguiente vuelve a tener Q y estamina
