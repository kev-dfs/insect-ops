# Spec Delta

## Purpose

Define con qué nombre y versión se presenta el juego.

## ADDED Requirements

### Requirement: Nombre del juego
El juego DEBE (MUST) llamarse "Insect Ops" en el menú principal, en el título de la ventana y en los Releases.

#### Scenario: Abrir el juego
- **WHEN** se abre el juego
- **THEN** la ventana se titula "Insect Ops" y el menú muestra "INSECT OPS"

### Requirement: Versión visible
El menú principal DEBE (MUST) mostrar la versión de `config/version` de `project.godot`, y cada Release DEBE (MUST) tener ese mismo número.

#### Scenario: Versión beta
- **WHEN** la versión es una beta
- **THEN** el menú muestra el número seguido de "· beta"
