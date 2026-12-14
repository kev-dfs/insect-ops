# Spec Delta

## Purpose

El lanzallamas como chorro de fuego que dura unos segundos.

## ADDED Requirements

### Requirement: Lanzallamas continuo
El lanzallamas DEBE (MUST) lanzar un chorro de fuego de 3 segundos hasta 5 bloques al frente, durante el cual se puede seguir apuntando. Cada insecto dentro de la llama DEBE (MUST) perder vida de a poco, hasta 35 en total, y ser empujado levemente hacia afuera sin ser levantado. El chorro DEBE (MUST) prender la madera y encender la TNT y las minas que alcance, y NO DEBE (MUST NOT) atravesar bloques.

#### Scenario: Todo el chorro
- **WHEN** un rival se queda los 3 segundos dentro de la llama
- **THEN** pierde 35 de vida y se corre uno o dos bloques

#### Scenario: Escapar de la llama
- **WHEN** el rival sale de la llama a mitad del chorro
- **THEN** deja de perder vida

#### Scenario: Rival detrás de un muro
- **WHEN** hay un bloque entre el fuego y el rival
- **THEN** el rival no recibe daño y la llama se ve cortada en el muro

#### Scenario: Corregir la puntería
- **WHEN** la persona mueve el mouse durante el chorro
- **THEN** la llama sigue hacia donde apunta
