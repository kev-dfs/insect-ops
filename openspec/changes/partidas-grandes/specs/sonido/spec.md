# Spec Delta

## Purpose

Define qué suena en el juego y cómo se regula.

## ADDED Requirements

### Requirement: Efectos de sonido
El juego DEBE (MUST) sonar al disparar cada arma, al explotar, al romperse un bloque, al saltar, al caer al agua, al recibir daño, al usar una habilidad, al cambiar de turno, al terminar la partida y al presionar botones del menú.

#### Scenario: Bazucazo
- **WHEN** se dispara la bazuca y explota
- **THEN** se oye el disparo y después la explosión

### Requirement: Volumen
El jugador DEBE (MUST) poder subir, bajar o apagar el sonido desde Ajustes, tanto en el menú principal como en la pausa.

#### Scenario: Silencio
- **WHEN** el volumen está en cero
- **THEN** no suena nada

#### Scenario: Se recuerda
- **WHEN** se cierra y se vuelve a abrir el juego
- **THEN** el volumen sigue como se dejó
