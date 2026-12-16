## ADDED Requirements

### Requirement: El ataque aéreo no congela en cada golpe

El ataque aéreo MUST congelar la partida como mucho una vez, aunque sus bombas golpeen varias veces.

#### Scenario: Cinco bombas que dañan
- **WHEN** las bombas del ataque aéreo hieren varias veces con 10 o más de daño
- **THEN** la partida se congela solo con el primer golpe

### Requirement: La zona del agua no da tirones

La zona que se va a inundar MUST calcularse sin diccionarios y dar lo mismo que la subida real del agua.

#### Scenario: Explosión con el agua activa
- **WHEN** una bomba rompe el terreno en una partida donde sube el agua
- **THEN** la zona se recalcula en pocos milisegundos y coincide con lo que se inunda al subir
