# insectos Specification

## Purpose

Define los tipos de insectos, su vida, cómo se mueven y la habilidad especial de cada uno.

## Requirements

### Requirement: Vida por tipo
Cada insecto DEBE (MUST) comenzar con la vida de su tipo: libélula 80, saltamontes 100, hormiga 100 y escarabajo 125.

#### Scenario: Sin vida
- **WHEN** la vida de un insecto llega a 0
- **THEN** queda eliminado y sale del mapa

### Requirement: Movimiento
El insecto activo DEBE (MUST) poder caminar y saltar 1 bloque de alto.

#### Scenario: Escalón
- **WHEN** salta frente a un bloque de 1 de alto
- **THEN** queda arriba del bloque

### Requirement: Una habilidad por turno
La habilidad DEBE (MUST) poder usarse una vez por turno y solo antes de atacar.

#### Scenario: Segundo intento
- **WHEN** ya usó la habilidad en el turno o ya atacó
- **THEN** la habilidad no se activa

### Requirement: Vuelo de la libélula
La libélula DEBE (MUST) poder volar 3 segundos en cualquier dirección y no recibir daño por caída.

#### Scenario: Termina el vuelo
- **WHEN** pasan los 3 segundos
- **THEN** baja sin daño, y si debajo hay agua queda eliminada

### Requirement: Gran salto del saltamontes
El saltamontes DEBE (MUST) poder dar un salto de hasta 6 bloques de alto y 8 de largo, sin daño por ese salto.

#### Scenario: Subir a un cerro
- **WHEN** usa el gran salto hacia un cerro de 5 bloques
- **THEN** llega arriba sin perder vida

### Requirement: Túnel de la hormiga
La hormiga DEBE (MUST) poder excavar un túnel de hasta 5 bloques hacia donde mira, horizontal o en bajada, y avanzar por él.

#### Scenario: Atravesar un muro
- **WHEN** usa el túnel frente a un muro de 3 bloques de grosor
- **THEN** se abre el paso y la hormiga queda al otro lado

### Requirement: Caparazón del escarabajo
El escarabajo DEBE (MUST) poder cerrar su caparazón para recibir la mitad del daño hasta que comience su próximo turno.

#### Scenario: Recibe un bazucazo directo
- **WHEN** tiene el caparazón cerrado y recibe 50 de daño
- **THEN** pierde 25 de vida
