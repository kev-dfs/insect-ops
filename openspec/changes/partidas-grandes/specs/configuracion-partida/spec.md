# Spec Delta

## Purpose

Define el menú y las pantallas donde se arma la partida antes de jugar.

## ADDED Requirements

### Requirement: Menú principal
El juego DEBE (MUST) abrir en un menú con Partida rápida, Nueva partida, Ajustes y Salir.

#### Scenario: Partida rápida
- **WHEN** se presiona "Partida rápida"
- **THEN** se juega de inmediato con lo último elegido y los insectos al azar

#### Scenario: Ajustes generales
- **WHEN** se abre "Ajustes" desde el menú o desde la pausa
- **THEN** se ve la misma ventana, con el volumen

### Requirement: Jugadores y partida por separado
Armar una partida DEBE (MUST) tener un paso de jugadores (quiénes y cuántos insectos) y otro de la partida (armas, TNT, vida, turno, mapa y agua), pudiendo volver atrás.

#### Scenario: Volver
- **WHEN** en "La partida" se presiona "Atrás" o Esc
- **THEN** vuelve a "Jugadores" sin perder lo elegido

### Requirement: Jugadores de la partida
La pantalla DEBE (MUST) permitir armar de 2 a 8 jugadores, cada uno con su color, y elegir para cada uno si es Persona o Bot.

#### Scenario: Agregar un jugador
- **WHEN** hay menos de 8 jugadores y se presiona "Agregar"
- **THEN** aparece un jugador nuevo con un color que nadie más usa

#### Scenario: Límites
- **WHEN** hay 8 jugadores, o hay 2
- **THEN** no se puede agregar más, o no se puede quitar, respectivamente

#### Scenario: Solo bots
- **WHEN** todos los jugadores son Bot
- **THEN** la partida se puede jugar igual, para mirarla

#### Scenario: Nivel por bot
- **WHEN** un jugador es Bot
- **THEN** se elige su nivel: Fácil, Normal o Difícil, mostrando solo el nombre

### Requirement: Colores a elección
Cada jugador DEBE (MUST) poder elegir su color entre 8, sin repetirse.

#### Scenario: Color ocupado
- **WHEN** se elige el color que tiene otro jugador
- **THEN** los dos intercambian colores

### Requirement: Armas activas
La pantalla DEBE (MUST) mostrar las 3 armas en una tabla con casillas, y exigir que quede la bazuca o la metralleta.

#### Scenario: Solo bazuca
- **WHEN** se desmarca la metralleta
- **THEN** en la partida nadie puede usarla

#### Scenario: Última arma
- **WHEN** se intenta dejar solo "Dejar TNT", o ninguna
- **THEN** queda marcada

### Requirement: Opciones de la partida
La pantalla DEBE (MUST) permitir elegir insectos por jugador (1 a 4, por defecto 3), vida base (50 a 200 de a 25, por defecto 100) y segundos por turno (15 a 60 de a 5, por defecto 30).

#### Scenario: Valores por defecto
- **WHEN** se abre la pantalla por primera vez
- **THEN** hay 2 jugadores (una Persona y un Bot en Normal), las 3 armas marcadas, 3 insectos, 100 de vida y 30 segundos

#### Scenario: Volver a la pantalla
- **WHEN** termina una partida y se vuelve al menú sin cerrar el juego
- **THEN** la pantalla conserva lo que se había elegido
