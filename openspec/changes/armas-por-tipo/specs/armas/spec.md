## ADDED Requirements

### Requirement: Armas por tipo con las teclas 1 a 5

Las armas MUST ir en 5 columnas por tipo (Disparos, Lanzables, Trampas, De cerca, Desde el aire). La tecla del número de la columna MUST elegir su primera arma disponible; apretarla otra vez MUST bajar a la siguiente disponible de esa columna y, después de la última, volver arriba. Ninguna arma MUST NOT necesitar una letra.

#### Scenario: Bajar en la columna

- **WHEN** con la bazuca elegida se aprieta 1 dos veces
- **THEN** queda la metralleta (bazuca → escopeta → metralleta)

#### Scenario: Una que no queda

- **WHEN** no quedan escopetas y, con la bazuca elegida, se aprieta 1
- **THEN** queda la metralleta
