## ADDED Requirements

### Requirement: La marca de la luciérnaga dice qué es y la ve solo su dueño

Cada rombo amarillo que pone la luciérnaga MUST llevar un letrero: "TNT" sobre la TNT (también la escondida) y "MINA" sobre las minas. Las marcas MUST NOT verse en la pantalla de un rival: solo las ve el equipo dueño de la luciérnaga.

#### Scenario: Mina cerca de una luciérnaga

- **WHEN** hay una mina a menos de 10 bloques de una luciérnaga
- **THEN** sobre la mina flota un rombo amarillo con el letrero "MINA"

#### Scenario: Luciérnaga del bot

- **WHEN** una persona juega contra un bot que tiene una luciérnaga
- **THEN** la persona no ve las marcas de esa luciérnaga
