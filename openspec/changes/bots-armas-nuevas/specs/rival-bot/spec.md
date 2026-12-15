## ADDED Requirements

### Requirement: Los bots usan la Espina y el Ramazo

El bot MUST usar la Espina cuando tiene un rival a la vista con tiro recto y ningún tiro con cohete rinde más que ella. El bot MUST usar el Ramazo en vez del golpe sin arma cuando el rival pegado está en la orilla y el empujón lo sacaría de la isla.

#### Scenario: Rival lejos pero a la vista

- **WHEN** solo está activa la Espina y hay un rival a 25 bloques sin nada al medio
- **THEN** el bot dispara la Espina hacia él

#### Scenario: Rival tras un muro

- **WHEN** un muro alto tapa la línea recta al rival
- **THEN** el bot no elige ese rival para la Espina

#### Scenario: Rival en la orilla

- **WHEN** el bot está pegado a un rival que está en la orilla y le queda el Ramazo
- **THEN** usa el Ramazo
