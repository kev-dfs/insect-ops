## ADDED Requirements

### Requirement: Elegir antes de jugar

En la pantalla Historia, tocar una misión abierta MUST mostrar su detalle sin empezarla. La misión MUST empezar solo con el botón Jugar.

#### Scenario: Tocar una misión

- **WHEN** se toca la misión 1-1 ya ganada
- **THEN** se ve su detalle, el botón dice "Iniciar misión" y no empieza ninguna partida

### Requirement: Llegar es estar arriba

Una misión de llegar MUST contar a un insecto solo si está dentro del anillo y a la altura de la meta (±1,2 bloques). La meta MUST poder alcanzarse caminando desde tus insectos, subiendo de a un bloque.

#### Scenario: Al pie del cerro

- **WHEN** un insecto queda dentro del anillo pero dos bloques más abajo
- **THEN** no cuenta como llegado
