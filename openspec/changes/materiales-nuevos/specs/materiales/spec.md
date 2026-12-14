# Spec Delta

## ADDED Requirements

### Requirement: Materiales nuevos
El hielo DEBE (MUST) romperse con 2 balas y dejar pasar 75 % del daño; la madera con 4 y 50 %; la goma con 6 y 50 %; el metal con 20 y nada.

#### Scenario: Bazucazo directo en metal
- **WHEN** un cohete pega en un bloque de metal
- **THEN** ese bloque se rompe y los de al lado quedan trizados

### Requirement: Hielo resbaloso
Sobre hielo un insecto DEBE (MUST) tardar en partir y en frenar, y el que aterriza volando por una explosión DEBE (MUST) seguir deslizándose.

#### Scenario: Soltar la tecla
- **WHEN** un insecto camina sobre hielo y se suelta la tecla
- **THEN** avanza un poco más antes de detenerse

### Requirement: Madera que se quema
La madera que una explosión alcanza sin romperla DEBE (MUST) prenderse. En cada cambio de turno el fuego DEBE (MUST) pasar a la madera vecina, consumir los bloques que ardían, quitar 10 de vida a quien los esté tocando y encender la TNT vecina.

#### Scenario: Fuego junto a un insecto
- **WHEN** cambia el turno y un insecto está pegado a un bloque que arde
- **THEN** pierde 10 de vida y el registro lo anota

#### Scenario: Las balas no prenden
- **WHEN** la madera recibe balas
- **THEN** se rompe con 4, sin prenderse

### Requirement: Goma que rebota
Un insecto que cae sobre goma DEBE (MUST) rebotar sin recibir daño por la caída, y el que choca de lado volando por una explosión DEBE (MUST) rebotar hacia atrás.

#### Scenario: Caída alta sobre goma
- **WHEN** un insecto cae 8 bloques sobre goma
- **THEN** rebota hacia arriba y no pierde vida
