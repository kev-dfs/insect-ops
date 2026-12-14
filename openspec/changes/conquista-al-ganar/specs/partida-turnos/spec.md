## ADDED Requirements

### Requirement: Conquista al ganar
Cuando un jugador gana, el juego DEBE (MUST) mostrar junto a su insecto sobreviviente con más vida un mástil con una bandera de su color que se iza y flamea, con papelitos y una fanfarria. El insecto DEBE (MUST) saltar de alegría y la cámara girar alrededor de la bandera. El panel final DEBE (MUST) aparecer a la derecha después de unos segundos, o antes si se hace clic o se toca una tecla.

#### Scenario: Gana Rojo
- **WHEN** quedan solo insectos rojos
- **THEN** se iza una bandera roja junto al rojo con más vida y el panel dice "¡Rojo conquistó la isla!"

#### Scenario: Apurar el panel
- **WHEN** se hace clic durante la celebración
- **THEN** el panel final aparece en ese momento

#### Scenario: Empate
- **WHEN** la partida termina en empate
- **THEN** no hay bandera y se ve el mapa completo, como antes
