## ADDED Requirements

### Requirement: Un solo criterio de ataque en curso
El turno NO DEBE (MUST NOT) terminar mientras quede algo del ataque en curso (proyectil, ráfaga, llamas, granada, bombas del avión, segundo escopetazo, cadena de TNT o insectos por explotar), y todas las partes del juego DEBEN (MUST) usar el mismo criterio para saberlo.

#### Scenario: Cadena de TNT después de una granada
- **WHEN** una granada hace estallar una TNT que hace estallar otra
- **THEN** el turno espera a que termine la última explosión, y en ese tiempo no se puede elegir otra arma
