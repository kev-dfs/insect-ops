## ADDED Requirements

### Requirement: Túnel por donde se pueda andar
El túnel de la hormiga DEBE (MUST) tener espacio para la hormiga y la cámara, y no DEBE (MUST NOT) dejarla enterrada en un cerro ancho.

#### Scenario: Cerro ancho
- **WHEN** la hormiga excava hacia un cerro de 8 bloques de ancho
- **THEN** el túnel sigue hasta salir por el otro lado

#### Scenario: Cámara en el túnel
- **WHEN** la hormiga está dentro del túnel mirando hacia adelante
- **THEN** la cámara queda detrás de ella, en el aire del túnel y no dentro de la tierra
