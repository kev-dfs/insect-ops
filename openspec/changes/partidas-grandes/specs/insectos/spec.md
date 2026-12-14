# Spec Delta

## MODIFIED Requirements

### Requirement: Vida por tipo
Cada insecto DEBE (MUST) comenzar con la vida base de la partida ajustada según su tipo: libélula 80 %, saltamontes 100 %, hormiga 100 % y escarabajo 125 %.

#### Scenario: Vida base 100
- **WHEN** la vida base es 100
- **THEN** la libélula parte con 80, el saltamontes y la hormiga con 100 y el escarabajo con 125

#### Scenario: Sin vida
- **WHEN** la vida de un insecto llega a 0
- **THEN** queda eliminado y sale del mapa

## ADDED Requirements

### Requirement: Explosión al quedar fuera
Un insecto que queda fuera en tierra DEBE (MUST) salir volando como los demás, terminar de caer y recién ahí explotar, quitando vida a los cercanos; el que se ahoga no.

#### Scenario: Vecino
- **WHEN** un insecto llega a 0 de vida junto a otro
- **THEN** el otro pierde vida
