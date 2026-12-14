## ADDED Requirements

### Requirement: Sala en línea
Antes de una partida en línea, cada persona DEBE (MUST) poder elegir sus insectos y marcarse lista, y el anfitrión DEBE (MUST) poder fijar las reglas, incluido jugar sin bots.

#### Scenario: Elegir el equipo
- **WHEN** un invitado toca tres insectos del catálogo y aprieta ¡Listo!
- **THEN** todos ven su columna con esos insectos y "✓ Listo"

#### Scenario: Empezar
- **WHEN** todas las personas están listas
- **THEN** el anfitrión puede apretar "¡Empezar!" y la partida parte con los equipos elegidos

#### Scenario: Reglas
- **WHEN** un invitado intenta cambiar las reglas
- **THEN** no cambian: solo el anfitrión puede

### Requirement: Nombre en línea
En una partida en línea, cada persona DEBE (MUST) verse con su nombre y su color.

#### Scenario: Turno
- **WHEN** le toca a Kevin, que juega con el color rojo
- **THEN** el turno dice "Turno de Kevin (Rojo)"
