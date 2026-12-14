## ADDED Requirements

### Requirement: Ataques sin arma de los insectos nuevos
Cada insecto nuevo DEBE (MUST) poder golpear sin límite de usos a un rival que tenga al lado:
- la termita con **Mordisco** (20 de daño, y triza los bloques que tiene alrededor el rival);
- la abeja con **Aguijón** (10 de daño, y envenena por 3 turnos);
- la araña con **Atrapar** (15 de daño, y deja al rival pegado su próximo turno);
- la luciérnaga con **Chispazo** (20 de daño, y prende la madera a menos de 2 bloques del rival).

#### Scenario: Aguijón
- **WHEN** la abeja pica a un rival con 70 de vida
- **THEN** queda con 60 y envenenado, y en sus 3 turnos siguientes pierde 5 al empezar

#### Scenario: Chispazo junto a una casa
- **WHEN** la luciérnaga ataca a un rival parado junto a una pared de madera
- **THEN** el rival pierde 20 y la madera de al lado se prende
