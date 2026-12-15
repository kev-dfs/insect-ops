## ADDED Requirements

### Requirement: Música según la isla

Al empezar una partida, la música MUST ser la del estilo de la isla: Llanura y Colinas el tema de partida, Valles el suyo, Ruinas y Pueblo el de ruinas, y Nevado el suyo. Cuando sube el agua MUST sonar el tema de tensión, como antes.

#### Scenario: Isla nevada

- **WHEN** empieza una partida en una isla de estilo Nevado
- **THEN** suena el tema "nevado"

#### Scenario: Isla al azar

- **WHEN** el mapa es "Al azar"
- **THEN** suena el tema del estilo que salió
