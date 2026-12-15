## ADDED Requirements

### Requirement: Los bots atacan la estructura que defiendes

En una misión de proteger, el bot MUST valorar cada tiro por el daño a los insectos rivales más los bloques de la estructura que rompe, y MUST elegir el que más rinde. Sin estructura, el bot MUST jugar como antes.

#### Scenario: Nadie a tiro

- **WHEN** ningún insecto de la persona está a tiro y el hormiguero sí
- **THEN** el bot le dispara al hormiguero

#### Scenario: Un insecto débil a tiro

- **WHEN** un insecto de la persona, con poca vida, está a tiro
- **THEN** el bot prefiere dejarlo fuera antes que romper bloques

#### Scenario: Partida normal

- **WHEN** la partida no es de la historia
- **THEN** romper bloques no le suma nada al bot
