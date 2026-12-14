## ADDED Requirements

### Requirement: Campaña por capítulos
El modo historia DEBE (MUST) tener 6 capítulos, uno por mapa (Llanura, Colinas, Valles, Ruinas, Nevado, Pueblo), con 3 misiones cada uno. Una misión DEBE (MUST) abrirse solo al ganar la anterior.

#### Scenario: Partir de cero
- **WHEN** un jugador abre "Historia" por primera vez
- **THEN** solo puede jugar la misión 1 del capítulo 1; las demás se ven con candado

### Requirement: Insectos y armas que se van sumando
En cada misión DEBEN (MUST) estar disponibles solo los insectos y armas ganados hasta ese capítulo, salvo que la misión diga otra cosa. Las partidas sueltas NO DEBEN (MUST NOT) cambiar: ahí todo sigue disponible.

#### Scenario: Primera misión
- **WHEN** empieza la misión 1 del capítulo 1
- **THEN** el equipo tiene solo hormiga y saltamontes, y la ventana de armas muestra solo la bazuca (y el ataque sin arma con F)

### Requirement: Objetivos distintos a eliminar a todos
Cada misión DEBE (MUST) tener un objetivo que se muestra al empezar y en pantalla durante la partida: eliminar, llegar a un punto, proteger, destruir, sobrevivir o rescatar.

#### Scenario: Defender el hormiguero
- **WHEN** los rivales no logran romper los bloques marcados del hormiguero en 6 turnos
- **THEN** la misión se gana aunque queden rivales en pie

#### Scenario: Hormiguero roto
- **WHEN** los rivales rompen todos los bloques marcados
- **THEN** la misión se pierde y se puede reintentar

### Requirement: Diálogos
Antes y después de cada misión DEBE (MUST) poder mostrarse un diálogo con retrato y texto, que avanza con clic o Enter y que se puede saltar entero.

#### Scenario: Saltar el diálogo
- **WHEN** el jugador aprieta Esc durante el diálogo inicial
- **THEN** el diálogo termina y empieza la misión

### Requirement: Progreso guardado
Las misiones ganadas, las estrellas y las mudas DEBEN (MUST) guardarse en `user://guardado/historia.json` al terminar cada misión.

#### Scenario: Volver otro día
- **WHEN** el jugador ganó hasta la misión 2 del capítulo 3, cierra el juego y lo abre al día siguiente
- **THEN** en la pantalla de campaña está abierta la misión 3 del capítulo 3, con sus estrellas de antes

### Requirement: Estrellas
Cada misión DEBE (MUST) dar hasta 3 estrellas: una por ganarla, una por cumplir su desafío y una por ganarla en los turnos indicados. Se guarda el mejor resultado.

#### Scenario: Mejorar un resultado
- **WHEN** el jugador tenía 1 estrella en una misión y la repite ganando sin perder insectos y en pocos turnos
- **THEN** la misión queda con 3 estrellas

### Requirement: Mudas solo en historia
Las mudas DEBEN (MUST) mejorar al insecto solo dentro del modo historia. En partidas sueltas y en línea, todos los insectos DEBEN (MUST) tener sus valores normales.

#### Scenario: Hormiga mejorada
- **WHEN** el jugador le dio a su hormiga la muda "túnel de 7 bloques" y después juega una partida suelta
- **THEN** en la partida suelta la hormiga excava hasta 5 bloques, como siempre

### Requirement: Jefes
Las misiones de jefe DEBEN (MUST) tener un rival con más vida y una forma de jugar propia, avisada en el diálogo antes de la misión.

#### Scenario: La Langosta
- **WHEN** empieza la misión de jefe del capítulo 5
- **THEN** aparece un saltamontes gigante con mucha más vida que salta lejos en cada turno y llama a otros saltamontes
