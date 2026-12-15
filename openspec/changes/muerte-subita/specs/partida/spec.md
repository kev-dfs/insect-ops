## ADDED Requirements

### Requirement: Una sola forma de terminar la partida

La partida MUST terminar por una sola de tres reglas elegidas en el menú: el agua que sube, la muerte súbita o nada. Con muerte súbita, a la hora elegida cada insecto vivo MUST quedar con a lo más 1 de vida y el agua MUST NOT subir. Con el agua, su subida MUST NOT cambiar la vida de nadie. La historia MUST jugarse sin muerte súbita.

#### Scenario: Llega la muerte súbita

- **WHEN** se eligió muerte súbita y llega su hora
- **THEN** todos los insectos vivos quedan con 1 de vida, los que estaban fuera siguen fuera y el agua no sube

#### Scenario: Se eligió el agua

- **WHEN** se eligió que sube el agua y llega su hora
- **THEN** el agua sube y nadie pierde vida por eso

#### Scenario: Guardado de antes

- **WHEN** las opciones guardadas tienen el agua en "nunca" y no dicen cómo termina
- **THEN** la partida queda sin final por tiempo
