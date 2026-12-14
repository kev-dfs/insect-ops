## ADDED Requirements

### Requirement: Chat en línea
En la Sala y en la partida en línea, cada persona DEBE (MUST) poder mandar mensajes escritos o rápidos que todos ven con su nombre.

#### Scenario: Mensaje escrito
- **WHEN** Pedro aprieta T, escribe "hola" y aprieta Enter
- **THEN** todos ven "Pedro: hola" con el nombre en su color

#### Scenario: Escribir no mueve
- **WHEN** alguien escribe una W en el chat durante su turno
- **THEN** su insecto no avanza
