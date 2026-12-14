# Spec Delta

## Purpose

Define el historial de lo que pasa durante una partida.

## ADDED Requirements

### Requirement: Historial cronológico
El juego DEBE (MUST) anotar en orden, con la hora de la partida, el daño, las bajas, los ahogados, los estallidos de TNT, las habilidades, los turnos, las subidas del agua y el resultado.

#### Scenario: Daño
- **WHEN** un insecto le quita vida a otro
- **THEN** se anota quién, a quién, cuánto y con qué arma

#### Scenario: Insectos repetidos
- **WHEN** un jugador tiene dos insectos del mismo tipo
- **THEN** se distinguen con un número

### Requirement: Verlo
El juego DEBE (MUST) mostrar las últimas líneas durante la partida y la lista completa con la tecla H, desde la pausa y al terminar, deteniendo la partida mientras está abierta.

#### Scenario: Abrir y cerrar
- **WHEN** se presiona H y luego H o Esc
- **THEN** la partida se detiene, se muestra el historial y después continúa
