# Spec Delta

## MODIFIED Requirements

### Requirement: Turnos alternados
Los jugadores DEBEN (MUST) jugar uno después de otro en un orden fijo, y dentro de cada jugador los insectos vivos se turnan en orden.

#### Scenario: Cambio de turno
- **WHEN** termina el turno de un jugador
- **THEN** juega el siguiente jugador que tenga insectos vivos

#### Scenario: Insecto eliminado
- **WHEN** le tocaría a un insecto eliminado
- **THEN** juega el siguiente insecto vivo de ese jugador

### Requirement: Sorteo de quién parte
Cada partida DEBE (MUST) sortear al azar qué jugador juega el primer turno, y avisarlo en pantalla.

#### Scenario: Partida nueva
- **WHEN** comienza una partida
- **THEN** puede partir cualquiera de los jugadores y la pantalla dice cuál

### Requirement: Tiempo del turno
Cada turno DEBE (MUST) durar como máximo los segundos configurados (30 por defecto), sin límite de bloques caminados.

#### Scenario: Se acaba el tiempo
- **WHEN** pasa el tiempo del turno sin disparar
- **THEN** el turno termina

#### Scenario: Muere el insecto activo
- **WHEN** el insecto activo queda eliminado durante su turno
- **THEN** el turno termina

### Requirement: Resultado
El juego DEBE (MUST) declarar ganador al último jugador que quede con insectos vivos.

#### Scenario: Victoria
- **WHEN** solo un jugador conserva insectos vivos
- **THEN** ese jugador gana

#### Scenario: Empate
- **WHEN** los últimos insectos de todos los jugadores que quedaban caen a la vez
- **THEN** la partida termina en empate

## ADDED Requirements

### Requirement: Pasar el turno
Una Persona DEBE (MUST) poder terminar su turno cuando quiera con la tecla Enter, salvo mientras dispara.

#### Scenario: No quiere atacar
- **WHEN** presiona Enter antes de atacar
- **THEN** juega de inmediato el siguiente

#### Scenario: Ya se escondió
- **WHEN** presiona Enter durante los segundos de retirada
- **THEN** no tiene que esperar que se acaben
