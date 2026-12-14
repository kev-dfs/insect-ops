# Spec Delta

## MODIFIED Requirements

### Requirement: El bot juega su turno
El bot DEBE (MUST) elegir un insecto de cualquier otro jugador, acercarse si hace falta y atacar con un arma activa antes de que se acabe el tiempo.

#### Scenario: Enemigo a la vista
- **WHEN** tiene un enemigo a 15 bloques o menos, sin bloques en medio, y la metralleta está activa
- **THEN** dispara con la metralleta

#### Scenario: Enemigo cubierto
- **WHEN** el enemigo está detrás de bloques o fuera del alcance de la metralleta, y la bazuca está activa
- **THEN** se acerca si lo necesita y dispara la bazuca en arco

#### Scenario: Nadie al alcance
- **WHEN** ni caminando puede dejar a alguien a tiro en su turno
- **THEN** avanza hacia el rival más cercano y termina sin disparar

#### Scenario: Turnos cortos
- **WHEN** el turno es de 15 segundos
- **THEN** el bot igual alcanza a atacar si tiene a alguien a tiro

## ADDED Requirements

### Requirement: El bot y la TNT
El bot DEBE (MUST) tomar en cuenta la TNT a la vista al apuntar, y puede dejarle una al rival cercano cuando no tiene otro ataque.

#### Scenario: Solo TNT
- **WHEN** no tiene tiro y el rival está al lado
- **THEN** le deja una TNT
