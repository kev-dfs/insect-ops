## ADDED Requirements

### Requirement: Aliento a la vista

El aliento para correr MUST verse siempre, sobre cada insecto vivo y en la ficha del insecto que juega, aunque esté lleno.

#### Scenario: Al empezar el turno

- **WHEN** empieza el turno de un insecto con el aliento lleno
- **THEN** su barra de aliento y la de la ficha se ven llenas

### Requirement: Autogol justo

El trofeo Autogol MUST ganarse solo si el propio golpe deja fuera al insecto o lo lanza al agua dentro de 3 segundos.

#### Scenario: Tirarse al agua después

- **WHEN** un insecto se daña con su arma y 15 segundos después se tira al agua
- **THEN** no se gana Autogol

### Requirement: Escalones caminando

Caminando sobre el suelo, un insecto MUST subir solo un escalón de un bloque si arriba hay espacio para su cuerpo. Un desnivel de dos bloques MUST seguir pidiendo salto.

#### Scenario: Terraza de un bloque

- **WHEN** un insecto camina hacia una terraza un bloque más alta
- **THEN** queda arriba sin haber saltado

#### Scenario: Pared de dos bloques

- **WHEN** un insecto camina hacia una pared de dos bloques
- **THEN** se queda abajo

### Requirement: Lanzallamas en movimiento

Mientras sale el chorro del lanzallamas, el insecto que lo usa MUST poder caminar y la llama MUST seguir a la mira. La llama MUST quemar a un insecto si alcanza sus pies, su centro o su cabeza.

#### Scenario: Caminar quemando

- **WHEN** se enciende el lanzallamas, se camina y se apunta a otro rival
- **THEN** el insecto se movió y el rival apuntado perdió vida
