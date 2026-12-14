# Spec Delta

## Purpose

Define cómo el jugador ve qué arma tiene y cómo elige otra.

## ADDED Requirements

### Requirement: Indicador del arma elegida
Durante el turno de una persona, la pantalla DEBE (MUST) mostrar abajo al centro solo el arma elegida, con su ícono, su nombre, los usos que quedan y cómo abrir el selector.

#### Scenario: Cambiar con una tecla
- **WHEN** la persona presiona 4
- **THEN** el indicador muestra la granada y los usos que le quedan

#### Scenario: Turno de un bot
- **WHEN** juega un bot
- **THEN** no se muestra el indicador

### Requirement: Selector de armas
Con la tecla Tab, el juego DEBE (MUST) abrir una ventana con todas las armas y el ataque sin arma, cada una con ícono, nombre, tecla y usos, y una descripción del arma señalada.

#### Scenario: Elegir con el mouse
- **WHEN** la persona abre el selector y hace clic en la escopeta
- **THEN** queda elegida la escopeta, el selector se cierra y el mouse vuelve a apuntar

#### Scenario: Mantener Tab
- **WHEN** la persona mantiene Tab, pasa el mouse sobre la mina y suelta Tab
- **THEN** queda elegida la mina

#### Scenario: Arma agotada
- **WHEN** la persona hace clic en un arma sin usos o desactivada
- **THEN** no cambia el arma y la casilla se ve apagada

#### Scenario: El tiempo sigue
- **WHEN** el selector está abierto
- **THEN** el reloj del turno sigue corriendo
