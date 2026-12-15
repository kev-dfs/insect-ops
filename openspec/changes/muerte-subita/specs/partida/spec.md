## ADDED Requirements

### Requirement: Muerte súbita al subir el agua

Con la opción encendida, cuando el agua sube por primera vez en la partida, cada insecto vivo MUST quedar con a lo más 1 de vida, y el juego MUST avisarlo en pantalla y en el historial. Con la opción apagada, la subida del agua MUST NOT cambiar la vida de nadie. La historia MUST jugarse sin muerte súbita.

#### Scenario: Llega la muerte súbita

- **WHEN** la opción está encendida y el agua sube por primera vez
- **THEN** todos los insectos vivos quedan con 1 de vida y los que estaban fuera siguen fuera

#### Scenario: Opción apagada

- **WHEN** la opción está apagada y el agua sube
- **THEN** nadie pierde vida por eso
