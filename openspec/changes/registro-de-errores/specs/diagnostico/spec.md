# Spec Delta

## Purpose

Define qué registra el juego para poder entender una falla después.

## ADDED Requirements

### Requirement: Bitácora del juego
El juego DEBE (MUST) guardar en `user://logs/insect-ops.log` la versión y el equipo al abrir, las opciones de cada partida y un resumen de cada turno, conservando las últimas 10 sesiones.

#### Scenario: Abrir el juego
- **WHEN** se abre el juego
- **THEN** la bitácora anota la versión, el sistema operativo y la tarjeta de video

#### Scenario: Partida
- **WHEN** empieza una partida
- **THEN** la bitácora anota los jugadores, el mapa, la semilla y las reglas

### Requirement: Errores con contexto
El juego DEBE (MUST) anotar en la bitácora todo error o advertencia de Godot junto con la pantalla, el turno, la fase y el arma del momento, y DEBE (MUST) escribirlo al instante.

#### Scenario: Error de script
- **WHEN** ocurre un error en un script durante una partida
- **THEN** la bitácora tiene una línea con el error, el archivo y la línea, y el turno y el arma de ese momento

#### Scenario: Error repetido
- **WHEN** el mismo error ocurre en cada cuadro
- **THEN** se anota a lo más una vez por segundo, con cuántas veces se repitió

### Requirement: Encontrar los registros
Los Ajustes DEBEN (MUST) tener un botón que abra la carpeta de registros.

#### Scenario: Abrir carpeta
- **WHEN** el jugador presiona "Abrir carpeta de registros"
- **THEN** se abre la carpeta con `godot.log` e `insect-ops.log`
