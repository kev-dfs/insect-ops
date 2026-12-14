## ADDED Requirements

### Requirement: Trofeos guardados en el PC
El juego DEBE (MUST) guardar los trofeos ganados, su fecha y los contadores acumulados en `user://guardado/trofeos.json`. DEBEN (MUST) funcionar sin Steam y sin internet, y no perderse al cerrar el juego.

#### Scenario: Cerrar y volver a abrir
- **WHEN** el jugador gana "Al agua, pato", cierra el juego y lo vuelve a abrir
- **THEN** en la pantalla Trofeos sigue apareciendo "Al agua, pato" como ganado, con su fecha

#### Scenario: Contador acumulado
- **WHEN** la hormiga del jugador excavó 60 bloques en una partida y 40 en otra
- **THEN** se gana "Topo con diploma"

### Requirement: Aviso al ganar
Al ganar un trofeo, el juego DEBE (MUST) mostrar un aviso con su ícono y nombre por unos segundos, sin pausar la partida ni tapar la mira. Un trofeo ya ganado NO DEBE (MUST NOT) avisarse de nuevo.

#### Scenario: Mordida que deja fuera
- **WHEN** la hormiga de una persona deja fuera a un rival con la mordida por primera vez
- **THEN** aparece abajo a la derecha "Mordida de gracia" y la partida sigue sin pausa

### Requirement: Solo las personas ganan trofeos
Una jugada hecha por un bot NO DEBE (MUST NOT) dar trofeos.

#### Scenario: Patada de un bot
- **WHEN** el saltamontes de un bot bota a un rival al agua
- **THEN** no se gana "Al agua, pato"

### Requirement: Trofeos ocultos
Los trofeos ocultos DEBEN (MUST) verse como "???" en la pantalla Trofeos hasta ganarlos. Al ganarlos DEBEN (MUST) mostrar su nombre y cómo se ganaron.

#### Scenario: Autogol
- **WHEN** el jugador no ha ganado "Autogol" y abre la pantalla Trofeos
- **THEN** ve un trofeo gris con "???" en su lugar

### Requirement: Mismo trofeo en Steam
Cada trofeo DEBE (MUST) tener un identificador fijo que no cambia entre versiones, y que es el mismo del logro en Steam.

#### Scenario: Nueva versión del juego
- **WHEN** el jugador actualiza el juego a una versión que cambia el nombre visible de un trofeo
- **THEN** el trofeo sigue ganado, porque su identificador no cambió
