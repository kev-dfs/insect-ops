# mapa-destructible Specification

## Purpose

Define el terreno de cubos donde se juega, cómo se destruye y qué pasa al caer desde altura o al agua.

## Requirements

### Requirement: Mapa de cubos
Cada partida DEBE (MUST) generar un mapa nuevo de 32 por 32 bloques, con relieve de pasto, tierra y piedra, rodeado de agua.

#### Scenario: Inicio de partida
- **WHEN** comienza una partida
- **THEN** los 6 insectos aparecen sobre bloques firmes y separados entre sí

### Requirement: Destrucción de bloques
Todos los bloques DEBEN (MUST) poder destruirse con las armas.

#### Scenario: Explosión de bazuca
- **WHEN** un proyectil de bazuca explota
- **THEN** desaparecen los bloques a 2 bloques o menos del impacto

#### Scenario: Balas sobre tierra o pasto
- **WHEN** un bloque de tierra o pasto recibe 3 balas
- **THEN** el bloque desaparece

#### Scenario: Balas sobre piedra
- **WHEN** un bloque de piedra recibe 5 balas
- **THEN** el bloque desaparece

### Requirement: Caída al vacío
Un insecto que pierde el piso DEBE (MUST) caer hasta apoyarse en otro bloque o llegar al agua.

#### Scenario: Se destruye el piso
- **WHEN** desaparecen los bloques bajo un insecto
- **THEN** el insecto cae

### Requirement: Daño por caída
Una caída de más de 3 bloques DEBE (MUST) quitar 10 de vida por cada bloque adicional.

#### Scenario: Caída de 5 bloques
- **WHEN** un insecto que no es libélula cae 5 bloques
- **THEN** pierde 20 de vida

### Requirement: Agua
Un insecto que toca el agua DEBE (MUST) quedar eliminado.

#### Scenario: Cae al agua
- **WHEN** un insecto llega al agua, con la vida que tenga
- **THEN** queda eliminado
