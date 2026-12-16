## ADDED Requirements

### Requirement: Estilo de dibujo jardín

El juego MUST ofrecer en Ajustes dos estilos de dibujo, jardín y clásico, y MUST guardar la elección. En el jardín la tierra, el pasto y la arena MUST verse como lomas suaves y todo lo que no es tierra MUST verse con su forma de bloque redondeada. El estilo MUST NOT cambiar las reglas, los choques ni el resultado de la partida.

#### Scenario: Lo que se ve es lo que tapa

- **WHEN** hay una roca sobre una loma en el estilo jardín
- **THEN** la roca se dibuja con su forma de bloque y bloquea igual que en el clásico

#### Scenario: Una explosión en el jardín

- **WHEN** una explosión rompe bloques de tierra
- **THEN** se ve un cráter redondo y solo se rehacen los trozos que cambiaron

#### Scenario: El insecto se apoya en la loma

- **WHEN** un insecto camina por tierra en el estilo jardín
- **THEN** su dibujo queda tocando la loma y se inclina con ella, sin cambiar su posición en las reglas
