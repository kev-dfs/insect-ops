# Spec Delta

## Purpose

Define cuánto resiste y cuánto protege cada material del terreno.

## ADDED Requirements

### Requirement: Dureza
Cada material DEBE (MUST) resistir distinto, con la bala como unidad de daño: arena 2 balas, tierra y pasto 3, piedra 5 y concreto 10. Una explosión DEBE (MUST) valer en balas lo mismo que contra un insecto (bazuca 25, TNT 20), menos mientras más lejos; lo que no alcanza a romperse queda trizado y conserva ese daño.

#### Scenario: Un bazucazo pesa más que una bala
- **WHEN** un cohete pega en concreto
- **THEN** rompe el bloque golpeado y los pegados a él, y triza los siguientes

#### Scenario: Daño acumulado
- **WHEN** un bloque trizado recibe las balas que le faltaban
- **THEN** se rompe

### Requirement: Protección
El daño de una explosión DEBE (MUST) reducirse por cada bloque que haya en medio: la arena deja pasar 75 %, la tierra 50 %, la piedra 25 % y el concreto nada.

#### Scenario: Bajo concreto
- **WHEN** explota un cohete sobre un techo de concreto
- **THEN** el insecto de abajo no recibe daño
