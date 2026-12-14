## ADDED Requirements

### Requirement: Partida de práctica
El menú principal DEBE (MUST) tener un botón "Tutorial" que abre una partida con un insecto de cada tipo para quien juega, contra muñecos que no atacan y pasan su turno solos, sin que suba el agua.

#### Scenario: Turno de un muñeco
- **WHEN** le toca a un muñeco
- **THEN** pasa su turno sin moverse ni atacar

### Requirement: Pasos que se marcan solos
El tutorial DEBE (MUST) mostrar una lista de pasos (moverse, girar, saltar, habilidad, armas, ataque sin arma, selector, mapa, pasar el turno, probar insectos) y marcar cada uno cuando quien juega lo hace, sin apretar nada más.

#### Scenario: Saltar
- **WHEN** el paso que toca es "Salta con Espacio" y quien juega salta
- **THEN** el paso queda marcado y se resalta el siguiente
