## ADDED Requirements

### Requirement: Mostrar lo que pasa solo
Cuando, después de un ataque, un insecto queda fuera y va a explotar, o estalla TNT o una mina, la cámara DEBE (MUST) mostrarlo en el turno de cualquier jugador, persona o bot, y el turno NO DEBE (MUST NOT) cambiar hasta que termine de mostrarlo.

#### Scenario: Explosiones en cadena
- **WHEN** tu bazuca deja fuera a un rival lejano y su explosión deja fuera a otro
- **THEN** la cámara va al primero, muestra su explosión, va al segundo, muestra la suya y después pasa al turno siguiente

#### Scenario: Mientras apuntas
- **WHEN** estás apuntando y estalla una TNT que picaste al excavar
- **THEN** la cámara sigue en tu insecto
