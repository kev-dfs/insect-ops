## ADDED Requirements

### Requirement: Votar el mapa
En la Sala en línea cada persona DEBE (MUST) poder votar el mapa, los bots DEBEN (MUST) votar también, y la partida DEBE (MUST) jugarse en el más votado.

#### Scenario: Mayoría
- **WHEN** dos personas votan Nevado y el bot vota Ruinas
- **THEN** la partida se juega en Nevado

#### Scenario: Empate
- **WHEN** hay empate entre dos mapas
- **THEN** sale uno de los dos, el mismo en todos los computadores
