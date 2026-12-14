# partida-turnos Specification

## Purpose

Define cómo avanzan los turnos entre los dos equipos y cuándo se gana, pierde o empata la partida.

## Requirements

### Requirement: Turnos alternados
Los equipos DEBEN (MUST) jugar en turnos alternados, y dentro de cada equipo los insectos vivos se turnan en orden.

#### Scenario: Cambio de turno
- **WHEN** termina el turno del equipo 1
- **THEN** juega el siguiente insecto vivo del equipo 2

#### Scenario: Insecto eliminado
- **WHEN** le tocaría a un insecto eliminado
- **THEN** juega el siguiente insecto vivo de ese equipo

### Requirement: Sorteo de quién parte
Cada partida DEBE (MUST) sortear al azar qué equipo juega el primer turno, y avisarlo en pantalla.

#### Scenario: Partida nueva
- **WHEN** comienza una partida
- **THEN** puede partir cualquiera de los dos equipos y la pantalla dice cuál

### Requirement: Tiempo del turno
Cada turno DEBE (MUST) durar como máximo 45 segundos.

#### Scenario: Se acaba el tiempo
- **WHEN** pasan 45 segundos sin disparar
- **THEN** el turno termina

#### Scenario: Muere el insecto activo
- **WHEN** el insecto activo queda eliminado durante su turno
- **THEN** el turno termina

### Requirement: Un ataque por turno
El turno DEBE (MUST) permitir un solo ataque, seguido de 3 segundos para alejarse.

#### Scenario: Retirada
- **WHEN** el insecto termina de disparar
- **THEN** puede moverse 3 segundos, sin volver a atacar, y el turno termina

### Requirement: Resultado
El juego DEBE (MUST) declarar ganador al equipo que quede con insectos vivos.

#### Scenario: Victoria
- **WHEN** todos los insectos de un equipo quedan eliminados y el otro tiene al menos uno vivo
- **THEN** gana el equipo con insectos vivos

#### Scenario: Empate
- **WHEN** los últimos insectos de ambos equipos quedan eliminados a la vez
- **THEN** la partida termina en empate
