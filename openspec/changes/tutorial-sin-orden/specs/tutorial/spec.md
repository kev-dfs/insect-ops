## ADDED Requirements

### Requirement: Tareas en cualquier orden

Cada tarea del tutorial MUST marcarse cuando el jugador la cumple, aunque no sea la que sigue en la lista.

#### Scenario: Saltar antes de caminar
- **WHEN** el jugador salta antes de caminar
- **THEN** la tarea de saltar queda marcada y la flecha sigue en caminar

### Requirement: Pasar el turno con Enter

La tarea de terminar el turno MUST marcarse solo cuando el jugador aprieta Enter, no cuando el turno se acaba solo ni al mirar el mapa.

#### Scenario: Mirar el mapa
- **WHEN** el jugador abre y cierra el mapa con M
- **THEN** no se marcan otras tareas

### Requirement: Pausa al terminar

Al completar todas las tareas, la partida MUST quedar en pausa hasta que el jugador elige Seguir practicando o Volver al menú.

#### Scenario: Completar el tutorial
- **WHEN** se marca la última tarea
- **THEN** sale el panel final y el reloj de la partida se detiene
