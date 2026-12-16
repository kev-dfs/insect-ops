## ADDED Requirements

### Requirement: La mina se ve antes de la retirada

Al dejar una mina, MUST armarse a los 2 segundos con la cámara mirándola, y la retirada MUST empezar después de que se arme (y de su explosión, si salta).

#### Scenario: Mina junto a un rival
- **WHEN** se deja una mina con un rival encima
- **THEN** a los 2 segundos salta, se ve, y recién después parten los 3 segundos para escapar

### Requirement: El agua sube de a un bloque por turno

El mar MUST subir solo al cambiar de turno, como mucho un bloque por cambio, y la siguiente subida MUST contarse desde la última.

#### Scenario: Turno más largo que el intervalo
- **WHEN** el agua sube cada 10 segundos y el turno duró 30
- **THEN** al cambiar de turno sube un solo bloque
