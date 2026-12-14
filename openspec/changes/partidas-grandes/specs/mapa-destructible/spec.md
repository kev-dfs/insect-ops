# Spec Delta

## MODIFIED Requirements

### Requirement: Mapa de cubos
Cada partida DEBE (MUST) generar un mapa nuevo, con relieve de pasto, tierra y piedra, rodeado de agua, cuyo lado depende del total de insectos: 48 hasta 6, 72 con 12, 80 con 16, 96 con 24 y 112 con 32.

#### Scenario: Partida chica
- **WHEN** juegan 2 jugadores con 3 insectos
- **THEN** el mapa es de 48 por 48 bloques

#### Scenario: Partida llena
- **WHEN** juegan 8 jugadores con 4 insectos
- **THEN** el mapa es de 112 por 112 bloques

#### Scenario: Inicio de partida
- **WHEN** comienza una partida
- **THEN** los insectos aparecen repartidos por la isla principal, sobre bloques firmes, nunca en islotes separados
