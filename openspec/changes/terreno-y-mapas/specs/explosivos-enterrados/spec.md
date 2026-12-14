# Spec Delta

## Purpose

Define la TNT escondida en el terreno.

## ADDED Requirements

### Requirement: TNT escondida
Con la opción activa, el mapa DEBE (MUST) tener bloques de TNT, algunos a la vista y la mayoría enterrados, que se ven solo cuando quedan descubiertos.

#### Scenario: Se descubre
- **WHEN** se rompen los bloques que la tapan
- **THEN** se ve el bloque de TNT

### Requirement: Estallido
La TNT alcanzada por una bala o una explosión DEBE (MUST) explotar, con daño propio, y puede alcanzar a otra.

#### Scenario: Cadena
- **WHEN** explota una TNT junto a otras
- **THEN** explotan de a una, y cada una pega un 20 % más que la primera, hasta el doble

#### Scenario: Túnel
- **WHEN** una hormiga excava hacia una TNT
- **THEN** la TNT estalla al picarla y el túnel termina ahí

#### Scenario: Bot
- **WHEN** la TNT está a la vista
- **THEN** el bot no excava contra ella

### Requirement: La TNT no flota
Un bloque de TNT sin apoyo DEBE (MUST) bajar hasta apoyarse, y desaparecer si cae al agua.

#### Scenario: Le sacan el piso
- **WHEN** una explosión rompe el bloque que la sostiene
- **THEN** la TNT cae

### Requirement: Empujón de la TNT
La TNT DEBE (MUST) lanzar a los insectos más fuerte que la bazuca y hacia arriba, y en una cadena los empujones DEBEN (MUST) sumarse hasta un tope.

#### Scenario: Salto visible
- **WHEN** explota una TNT junto a un insecto
- **THEN** sube más de un bloque y cae varios bloques más allá
