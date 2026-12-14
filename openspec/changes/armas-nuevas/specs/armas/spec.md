# Spec Delta

## ADDED Requirements

### Requirement: Armas limitadas
Cada jugador DEBE (MUST) tener por partida 3 usos de dejar TNT, 4 de granada, 4 de escopeta, 2 de mina, 2 de lanzallamas y 1 de ataque aéreo; la bazuca y la metralleta no tienen límite. El menú DEBE (MUST) permitir desactivar cada arma, sin dejar la partida sin bazuca ni metralleta.

#### Scenario: Se acaban los usos
- **WHEN** un jugador ya usó su ataque aéreo
- **THEN** no puede volver a elegirlo en esa partida

### Requirement: Granada
La granada DEBE (MUST) rebotar y explotar 3 segundos después de salir, con hasta 45 de daño.

#### Scenario: Cae detrás de un cerro
- **WHEN** se lanza una granada por encima de un obstáculo
- **THEN** rebota donde cae y explota al cumplirse la mecha

### Requirement: Escopeta
La escopeta DEBE (MUST) dar dos tiros en el mismo turno, de 25 de daño cada uno y hasta 8 bloques.

#### Scenario: Segundo tiro
- **WHEN** se dispara el primer tiro
- **THEN** se puede disparar el segundo, sin cambiar de arma ni usar la habilidad entre ambos

### Requirement: Mina
La mina DEBE (MUST) armarse al terminar el turno en que se deja y explotar cuando cualquier insecto pasa cerca, con hasta 45 de daño.

#### Scenario: Pasar junto a una mina armada
- **WHEN** un insecto llega a 1,4 bloques o menos de una mina armada
- **THEN** la mina explota

### Requirement: Lanzallamas
El lanzallamas DEBE (MUST) quitar 35 a quien esté al frente a 5 bloques o menos sin nada en medio, prender la madera y encender la TNT y las minas que alcance.

#### Scenario: Rival detrás de un muro
- **WHEN** hay un bloque entre el fuego y el rival
- **THEN** el rival no recibe daño

### Requirement: Ataque aéreo
El ataque aéreo DEBE (MUST) dejar elegir un punto y una dirección desde una vista de arriba, y entonces un avión DEBE (MUST) pasar soltando 5 bombas en línea. La cámara DEBE (MUST) mostrar la pasada. Un mismo ataque NO DEBE (MUST NOT) quitarle más de 60 de vida a un insecto.

#### Scenario: Elegir el blanco
- **WHEN** la persona elige el ataque aéreo
- **THEN** ve la marca de dónde caerán las bombas, la mueve, la gira y confirma con un clic

#### Scenario: Insecto en el centro de la línea
- **WHEN** varias bombas alcanzan al mismo insecto
- **THEN** pierde a lo más 60 de vida y el registro lo anota en una línea

### Requirement: Ataque sin arma
Cada insecto DEBE (MUST) poder golpear sin límite de usos a un rival que tenga al lado: la libélula con Picada (30, alcanza hasta 4 bloques más abajo), el saltamontes con Patada (15, lanza lejos), la hormiga con Mordida (35) y el escarabajo con Cornada (25, levanta).

#### Scenario: Nadie al alcance
- **WHEN** se ataca sin un rival al lado
- **THEN** no pasa nada y el turno sigue
