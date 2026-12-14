# armas Specification

## Purpose

Define las dos armas de la primera versión, cómo se apunta con ellas y cuánto daño hacen.

## Requirements

### Requirement: Elegir y apuntar
El jugador DEBE (MUST) poder cambiar entre bazuca y metralleta y apuntar en cualquier dirección con el mouse, con munición ilimitada.

#### Scenario: Cambio de arma
- **WHEN** presiona la tecla de la otra arma antes de atacar
- **THEN** la pantalla muestra el arma elegida

### Requirement: Potencia de la bazuca
La bazuca DEBE (MUST) cargar potencia mientras se mantiene el botón y disparar al soltarlo, con trayectoria en arco y sin viento.

#### Scenario: Más potencia
- **WHEN** se mantiene el botón más tiempo
- **THEN** el proyectil llega más lejos

### Requirement: Daño de la bazuca
La explosión DEBE (MUST) quitar 50 de vida en un impacto directo y bajar de forma pareja hasta 0 a 3 bloques de distancia.

#### Scenario: Explosión a media distancia
- **WHEN** explota a 1,5 bloques de un insecto
- **THEN** le quita 25 de vida

#### Scenario: Daño propio y de compañeros
- **WHEN** la explosión alcanza al que dispara o a un compañero
- **THEN** recibe daño igual que un rival

### Requirement: Empuje de la explosión
La explosión DEBE (MUST) empujar a los insectos alcanzados, más fuerte mientras más cerca estén.

#### Scenario: Empujado al agua
- **WHEN** el empuje saca del mapa a un insecto
- **THEN** cae al agua y queda eliminado

### Requirement: Ráfaga de metralleta
La metralleta DEBE (MUST) disparar 30 balas en 1,5 segundos, con leve dispersión, permitiendo corregir la puntería durante la ráfaga.

#### Scenario: Ráfaga completa en el blanco
- **WHEN** las 30 balas pegan en un insecto sin caparazón
- **THEN** pierde 60 de vida

#### Scenario: Bloque en medio
- **WHEN** hay un bloque entre el arma y el rival
- **THEN** las balas pegan en el bloque y no dañan al rival
