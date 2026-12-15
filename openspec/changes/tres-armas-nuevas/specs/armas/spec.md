## ADDED Requirements

### Requirement: Piña, gota de rocío y hormiga kamikaze

La piña MUST estallar con poco daño y soltar semillas que estallan solas alrededor. La gota de rocío MUST NOT quitar vida ni romper bloques; MUST empujar a los insectos que moja y apagar el fuego cercano. La hormiga kamikaze MUST caminar derecho, subir escalones de un bloque y explotar al tocar un insecto, al chocar con un muro de dos bloques o al acabarse su tiempo; en el agua MUST ahogarse sin explotar.

#### Scenario: Piña

- **WHEN** la piña estalla
- **THEN** suelta 5 semillas que caen alrededor y estallan antes de lo que tarda una granada

#### Scenario: Gota de rocío

- **WHEN** la gota moja a un rival junto a madera ardiendo
- **THEN** el rival sale empujado con la misma vida y el fuego se apaga

#### Scenario: Hormiga kamikaze

- **WHEN** se suelta la hormiga hacia un rival con un escalón de un bloque al medio
- **THEN** sube el escalón, llega al rival y explota

#### Scenario: Opciones de antes

- **WHEN** llegan opciones guardadas con 10 armas
- **THEN** las 3 nuevas quedan encendidas, con sus usos normales
