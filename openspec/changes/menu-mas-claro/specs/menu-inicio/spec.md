## ADDED Requirements

### Requirement: Inicio compacto
La pantalla de inicio DEBE (MUST) mostrar el nombre del juego con su frase debajo, el botón de partida rápida, las formas de jugar en una fila y Ajustes y Salir como íconos con su nombre al pasar el mouse.

#### Scenario: Ajustes
- **WHEN** quien juega pasa el mouse por el engranaje
- **THEN** ve "Ajustes", y al hacer clic se abren los ajustes

### Requirement: Comparar insectos sin pasar el mouse
Cada insecto del catálogo de la Sala DEBE (MUST) mostrar su vida y su habilidad a la vista, sin pasar el mouse.

#### Scenario: Elegir con más vida
- **WHEN** quien juega mira el catálogo
- **THEN** ve la vida de cada uno con un número y una barra, y el nombre de su habilidad

### Requirement: Listo se nota
El botón "¡Listo!" DEBE (MUST) verse como botón principal cuando el equipo está completo, y decir cuántos faltan mientras no lo está.

#### Scenario: Equipo completo
- **WHEN** un jugador eligió todos sus insectos
- **THEN** su botón "¡Listo!" se ve amarillo, como "¡A la batalla!"
