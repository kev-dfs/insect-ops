# Spec Delta

## ADDED Requirements

### Requirement: Mapas Nevado y Pueblo
El juego DEBE (MUST) ofrecer además los mapas Nevado, con nieve y manchones de hielo, y Pueblo, con casas de madera, camas elásticas de goma y cajas de metal. Ambos DEBEN (MUST) poder salir con la opción "Al azar".

#### Scenario: Elegir Pueblo
- **WHEN** se elige el mapa Pueblo y empieza la partida
- **THEN** hay casas de madera, goma y metal, y los insectos parten sobre terreno donde pueden caminar

### Requirement: Partida lejos de la orilla
Al empezar, ningún insecto DEBE (MUST) quedar a menos de 7 bloques del agua. Solo si no caben separados al menos 6 bloques entre sí se achica ese margen.

#### Scenario: Primer bazucazo
- **WHEN** comienza una partida en cualquier tipo de mapa
- **THEN** un solo bazucazo no basta para empujar a un insecto desde su lugar de partida hasta el agua
