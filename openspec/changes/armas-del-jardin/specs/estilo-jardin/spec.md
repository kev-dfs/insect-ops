## ADDED Requirements

### Requirement: Armas del jardín

En el estilo jardín, las armas en la mano, los proyectiles, las minas y el fuego MUST dibujarse con formas redondeadas de cosas del jardín, no con cajas. El estilo de cubos MUST quedar igual.

#### Scenario: Bazuca en el jardín
- **WHEN** se juega en el estilo jardín con la bazuca
- **THEN** el insecto lleva una caña y el disparo es una bellota

#### Scenario: Mina en el jardín
- **WHEN** hay una mina en el mapa en el estilo jardín
- **THEN** se ve un hongo rojo cuyas pintas parpadean cuando está armada

### Requirement: Barra de potencia clara

La barra de potencia MUST tener un título y cambiar de color según la carga (verde, amarillo, rojo).

#### Scenario: Cargando un tiro
- **WHEN** se carga la bazuca o la granada
- **THEN** la barra dice POTENCIA y pasa de verde a rojo mientras se llena
