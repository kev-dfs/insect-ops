## ADDED Requirements

### Requirement: Medidor del agua

Con el agua activada, la pantalla MUST mostrar junto al mapa chico el nivel del mar, una barra hasta la próxima subida y cuánto falta.

#### Scenario: A mitad de la espera
- **WHEN** faltan 30 de 60 segundos para que suba
- **THEN** la barra va a la mitad y dice «sube en 0:30»

### Requirement: Zona por inundar

La tierra que quedará bajo el agua en la próxima subida MUST marcarse en el mapa chico, y sobre la isla cuando la subida es al terminar el turno; lo marcado MUST ser exactamente lo que se inunda.

#### Scenario: Sube al terminar el turno
- **WHEN** el agua va a subir al terminar el turno que se juega
- **THEN** la zona late en el mapa chico y sobre la isla, y sale un aviso
