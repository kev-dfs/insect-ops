# Spec Delta

## ADDED Requirements

### Requirement: Tipos de mapa
La partida DEBE (MUST) permitir elegir Llanura, Colinas, Valles, Ruinas o Al azar.

#### Scenario: Ruinas
- **WHEN** se elige Ruinas
- **THEN** el mapa es casi plano y tiene refugios de concreto

#### Scenario: Valles
- **WHEN** se elige Valles
- **THEN** hay zonas bajas rodeadas de cerros que se pueden subir caminando

### Requirement: Vista previa del mapa
La pantalla de la partida DEBE (MUST) mostrar de fondo una isla del tipo elegido, a la vista y no tapada por el panel.

#### Scenario: Cambiar de tipo
- **WHEN** se pasa de Colinas a Ruinas
- **THEN** el fondo muestra una isla con búnkeres

### Requirement: Sin bloques indestructibles
Todos los bloques DEBEN (MUST) poder romperse, incluida la capa del fondo.

#### Scenario: Hasta el agua
- **WHEN** se dispara varias veces al mismo punto
- **THEN** queda un hoyo con agua donde un insecto se ahoga
