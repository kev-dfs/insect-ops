# camara-radar Specification

## Purpose

Define cómo ve el jugador la partida: cámara, mapa completo, radar e información en pantalla.

## Requirements

### Requirement: Cámara detrás del insecto
La cámara DEBE (MUST) seguir desde atrás al insecto activo y girar con el mouse, sin quedar escondida dentro de los bloques.

#### Scenario: Muro detrás
- **WHEN** hay un muro entre la cámara y el insecto
- **THEN** la cámara se acerca y el insecto sigue visible

### Requirement: Mapa completo
El jugador DEBE (MUST) poder alternar a una vista de todo el mapa y volver.

#### Scenario: Ver el mapa
- **WHEN** presiona la tecla M
- **THEN** ve el mapa completo, puede girarlo, y el tiempo del turno sigue corriendo

### Requirement: Radar
La pantalla DEBE (MUST) mostrar un radar con un solo ícono por insecto vivo, con el color de su equipo, orientado según la cámara.

#### Scenario: Enemigo a la derecha
- **WHEN** un enemigo está a la derecha de la vista
- **THEN** aparece a la derecha en el radar

#### Scenario: Distinta altura
- **WHEN** un insecto está más de 1,5 bloques más arriba o más abajo que el que juega
- **THEN** su ícono es un triángulo que apunta hacia arriba o hacia abajo, en vez de un círculo

### Requirement: Ver el disparo del bot
En el turno del bot, la cámara DEBE (MUST) mostrar a quién apunta, seguir el disparo y quedarse un momento en el golpe.

#### Scenario: Cohete por sobre un cerro
- **WHEN** el bot dispara la bazuca hacia un rival que está detrás de un cerro
- **THEN** la cámara acompaña el cohete y muestra la explosión antes de pasar el turno

### Requirement: Información en pantalla
La pantalla DEBE (MUST) mostrar el turno, el tiempo restante, el arma, la habilidad disponible y la vida sobre cada insecto.

#### Scenario: Recibe daño
- **WHEN** un insecto pierde vida
- **THEN** su número baja y se ve cuánto perdió
