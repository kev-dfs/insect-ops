## ADDED Requirements

### Requirement: La metralleta pierde fuerza con la distancia

La ráfaga de la metralleta MUST abrirse con la distancia: a 4 bloques MUST entrar todas las balas y a 13 bloques MUST quitar menos de la mitad del daño máximo.

#### Scenario: De cerca

- **WHEN** se dispara la ráfaga completa a un insecto a 4 bloques
- **THEN** le quita el daño máximo (24 balas de 2)

#### Scenario: De lejos

- **WHEN** se dispara la ráfaga completa a un insecto a 13 bloques
- **THEN** le quita menos de la mitad del máximo

### Requirement: Los bots varían entre bazuca y granada

Aunque la bazuca tenga un buen tiro, el bot MUST comparar a veces con la granada y MUST quedarse con el tiro que más rinde.

#### Scenario: Buen tiro de bazuca

- **WHEN** el bot tiene un buen tiro de bazuca y le quedan granadas
- **THEN** algunas veces prueba también la granada y elige el mejor de los dos
