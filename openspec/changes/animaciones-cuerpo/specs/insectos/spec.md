## ADDED Requirements

### Requirement: El cuerpo del insecto reacciona a lo que hace

La vista del insecto MUST inclinarse hacia adelante mientras corre y MUST volver a ir derecha al dejar de correr. Al perder vida MUST sacudirse y teñirse de rojo un momento, y luego volver a la normalidad.

#### Scenario: Corre

- **WHEN** el insecto corre con Shift sobre el suelo
- **THEN** su cuerpo se inclina hacia adelante y levanta polvo

#### Scenario: Recibe daño

- **WHEN** el insecto pierde vida
- **THEN** se sacude y se pone rojo, y al rato se le pasa
