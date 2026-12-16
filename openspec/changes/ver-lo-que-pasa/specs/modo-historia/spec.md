## ADDED Requirements

### Requirement: La meta siempre se ve

Toda misión de llegar MUST mostrar en el mundo el poste, el anillo y el rótulo de la meta, no solo en el mapa.

#### Scenario: Meta en un plano de 3 × 3
- **WHEN** la meta se ubica en un plano de 3 × 3
- **THEN** hay poste y anillo en ese lugar

### Requirement: Derrota cuando ya no se puede llegar

Si quedan menos insectos vivos del equipo que los que la misión pide llevar a la meta, la misión MUST perderse sin esperar a que caigan todos.

#### Scenario: Piden 2 y queda 1
- **WHEN** la misión pide 2 en la meta y solo queda 1 insecto vivo
- **THEN** la misión termina perdida con un motivo que lo explica
