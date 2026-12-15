## ADDED Requirements

### Requirement: Bot al desconectarse
Si una persona se desconecta en una partida en línea, un bot DEBE (MUST) jugar su equipo desde ese momento, igual en todos los computadores.

#### Scenario: Se va en su turno
- **WHEN** Pedro se desconecta mientras juega su turno
- **THEN** un bot sigue ese turno y todos ven "Pedro se desconectó: ahora lo juega un bot"
