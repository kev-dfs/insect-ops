## ADDED Requirements

### Requirement: Sin armas, ataque sin arma
Cuando al bot no le queda ningún arma a distancia (por usos gastados o porque no están activas en la partida), DEBE (MUST) caminar hasta quedar al lado de un rival y atacarlo sin arma. Solo DEBE (MUST) pasar el turno si no hay camino hasta ningún rival.

#### Scenario: Partida solo con ataque aéreo
- **WHEN** un bot ya gastó su único ataque aéreo y tiene un rival al que se puede llegar caminando
- **THEN** camina hacia él y, al quedar al lado, le pega sin arma

#### Scenario: Rival lejos
- **WHEN** el rival está más lejos de lo que el bot alcanza a caminar en un turno
- **THEN** avanza hacia él sin pasar el turno al verlo, y en el turno siguiente sigue acercándose

#### Scenario: Ya pegado
- **WHEN** el bot está al lado de un rival y no tiene armas a distancia
- **THEN** siempre le pega sin arma
