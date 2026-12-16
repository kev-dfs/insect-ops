## ADDED Requirements

### Requirement: Insectos a la vista en el jardín

En el estilo jardín, un insecto MUST dibujarse sin flotar sobre el suelo en que se apoya, y MUST verse aunque esté en un túnel o cueva bajo la loma.

#### Scenario: En el borde de un bloque

- **WHEN** un insecto se apoya en el borde de una columna más alta con su centro sobre una más baja
- **THEN** su dibujo no queda por encima de sus patas ni de la loma

#### Scenario: En un túnel

- **WHEN** un insecto está en un túnel con tierra encima
- **THEN** la loma se abre a su alrededor, y no sobre los que caminan arriba
