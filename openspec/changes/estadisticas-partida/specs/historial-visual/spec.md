## ADDED Requirements

### Requirement: Estadísticas de la partida
La ventana del historial DEBE (MUST) tener una pestaña "Estadísticas" con:
- una tabla por jugador (daño hecho a rivales, daño recibido, bajas causadas, mejor golpe e insectos en pie);
- barras de daño hecho por jugador, de mayor a menor;
- la vida total de cada jugador turno a turno;
- el daño por arma.

Cada barra y cada línea DEBE (MUST) llevar el nombre del jugador, no solo su color.

#### Scenario: Ver quién hizo más daño
- **WHEN** Rojo hizo 120 de daño a rivales y Amarillo 80
- **THEN** la barra de Rojo va primero, más larga, con "Rojo" y "120" escritos

#### Scenario: Vida en el tiempo
- **WHEN** se pasa el mouse sobre el gráfico de vida en el turno 4
- **THEN** se ve una línea guía en ese turno y la vida de cada jugador en ese momento

#### Scenario: Partida muy corta
- **WHEN** se abre en el primer turno
- **THEN** el gráfico de vida dice que hay que jugar más turnos para verlo

### Requirement: Estadísticas al terminar
La pantalla final DEBE (MUST) tener un botón "Estadísticas" que abre el historial directo en esa pestaña.

#### Scenario: Fin de partida
- **WHEN** termina la partida y se toca "Estadísticas"
- **THEN** se abre la ventana en la pestaña Estadísticas
