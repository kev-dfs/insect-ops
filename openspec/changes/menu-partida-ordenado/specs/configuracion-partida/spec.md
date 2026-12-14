## MODIFIED Requirements

### Requirement: Jugadores y partida por separado
Armar una partida DEBE (MUST) tener un paso de jugadores (quiénes, color y nivel) y otro de la partida (armas, insectos por jugador, vida, turno, mapa, agua y TNT escondida), pudiendo volver atrás.

#### Scenario: Volver
- **WHEN** en "La partida" se presiona "Atrás" o Esc
- **THEN** vuelve a "Jugadores" sin perder lo elegido

#### Scenario: Insectos por jugador con las reglas
- **WHEN** se cambian los insectos por jugador en "La partida"
- **THEN** se actualiza ahí mismo cuántos insectos habrá y el tamaño del mapa

### Requirement: Armas activas
La pantalla DEBE (MUST) mostrar las armas con casillas y exigir que quede al menos un arma distinta de "Dejar TNT". La TNT escondida en el mapa NO DEBE (MUST NOT) estar entre las armas: va con el mapa y el agua.

#### Scenario: Quitar la metralleta
- **WHEN** se desmarcan la bazuca y la metralleta y queda otra arma, como la escopeta
- **THEN** se puede, y en la partida nadie puede usarlas

#### Scenario: Última arma
- **WHEN** se intenta dejar solo "Dejar TNT", o ninguna
- **THEN** la casilla queda marcada y aparece un aviso que explica por qué
