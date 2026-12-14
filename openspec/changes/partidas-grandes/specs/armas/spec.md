# Spec Delta

## MODIFIED Requirements

### Requirement: Elegir y apuntar
El jugador DEBE (MUST) poder cambiar entre las armas activas de la partida y apuntar en cualquier dirección con el mouse, con munición ilimitada.

#### Scenario: Cambio de arma
- **WHEN** presiona la tecla de otra arma activa antes de atacar
- **THEN** la pantalla muestra el arma elegida

#### Scenario: Arma desactivada
- **WHEN** presiona la tecla de un arma desactivada
- **THEN** sigue con el arma que tenía

## ADDED Requirements

### Requirement: Alcance limitado
En terreno plano, la bazuca a máxima potencia DEBE (MUST) llegar a unos 20 bloques (entre 18 y 23), y las balas de la metralleta a no más de 15.

#### Scenario: Rival lejano
- **WHEN** un rival está a 16 bloques y le disparan con la metralleta
- **THEN** no recibe daño

#### Scenario: Bazuca al máximo
- **WHEN** se dispara en terreno plano con la carga completa y el mejor ángulo
- **THEN** el cohete cae entre 18 y 23 bloques

### Requirement: Dejar TNT
La tercera arma DEBE (MUST) dejar un bloque de TNT a 4 bloques o menos, pegado a lo que se apunta o en el aire, como el ataque del turno. No explota hasta que la alcance algo.

#### Scenario: En el aire
- **WHEN** se deja donde no hay apoyo
- **THEN** cae hasta el suelo

#### Scenario: Lugar ocupado
- **WHEN** se apunta donde hay un insecto o un bloque
- **THEN** no se deja y el turno sigue
