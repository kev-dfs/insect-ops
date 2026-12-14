# rival-bot Specification

## Purpose

Define un rival simple controlado por el computador para poder jugar una sola persona.

## Requirements

### Requirement: El bot juega su turno
El bot DEBE (MUST) elegir un enemigo, acercarse si hace falta y atacar antes de que se acabe el tiempo.

#### Scenario: Enemigo a la vista
- **WHEN** tiene un enemigo cercano y sin bloques en medio
- **THEN** dispara con la metralleta

#### Scenario: Enemigo cubierto
- **WHEN** el enemigo está detrás de bloques o lejos
- **THEN** dispara la bazuca en arco hacia él

### Requirement: El bot se puede vencer
El bot DEBE (MUST) tener un margen de error al apuntar, menor mientras más alto sea el nivel.

#### Scenario: Comparar niveles
- **WHEN** dispara muchas veces al mismo blanco en cada nivel
- **THEN** en promedio hace más daño en Normal que en Fácil, y más en Difícil que en Normal

### Requirement: Habilidades según el nivel
El bot DEBE (MUST) usar el caparazón en todos los niveles, y el vuelo, el gran salto y el túnel nunca en Fácil, a veces en Normal y cada vez que le sirvan en Difícil.

#### Scenario: Turno de un escarabajo del bot
- **WHEN** le toca a un escarabajo del computador
- **THEN** cierra el caparazón antes de atacar

#### Scenario: Rival tapado en Difícil
- **WHEN** hay un muro entre el bot y su rival, y su habilidad permite quedar a tiro o más cerca
- **THEN** la usa antes de atacar

#### Scenario: Fácil
- **WHEN** le toca a una libélula, un saltamontes o una hormiga en Fácil
- **THEN** no usa su habilidad
