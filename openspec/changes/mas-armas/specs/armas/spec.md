## ADDED Requirements

### Requirement: Espina y Ramazo

El juego MUST tener la Espina (un tiro recto de 35 hasta 40 bloques, que no atraviesa bloques) y el Ramazo (15 de daño al rival pegado y un empujón mayor que el de la bazuca).

#### Scenario: Espina a la vista

- **WHEN** se dispara la espina a un rival a la vista a menos de 40 bloques
- **THEN** le quita 35

#### Scenario: Espina contra un muro

- **WHEN** hay un muro entre el tirador y el rival
- **THEN** el rival no recibe daño

### Requirement: Cantidad de cada arma

En una partida nueva, la persona MUST poder elegir los usos de cada arma (1 a 10 o sin límite). Esos usos MUST aplicarse a cada jugador en la partida, y las cantidades inválidas MUST volver a las normales.

#### Scenario: Solo ataque aéreo infinito

- **WHEN** se enciende solo el ataque aéreo con usos ∞
- **THEN** en la partida se puede usar siempre y las demás armas no están

### Requirement: Daños con sentido

La TNT MUST pegar más que la bazuca, y la Espina MUST pegar entre la escopeta y la bazuca.

#### Scenario: Comparación

- **WHEN** se revisan los daños
- **THEN** TNT > bazuca > espina > escopeta
