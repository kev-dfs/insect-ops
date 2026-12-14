## Why

El historial cuenta lo que pasó línea por línea, pero cuesta ver quién jugó mejor. Los juegos competitivos cierran la partida con estadísticas graficadas (daño por jugador, cómo fue la pelea en el tiempo). El dueño pidió algo así.

## What Changes

- La ventana del historial (H) tiene dos pestañas: **Lo que pasó** (la lista de hoy) y **Estadísticas**.
- Estadísticas muestra:
  - **Tabla por jugador:** daño hecho a rivales, daño recibido, bajas causadas, mejor golpe e insectos que siguen en pie.
  - **Daño hecho por jugador:** barras horizontales ordenadas de mayor a menor, con el color de cada jugador, su nombre y el número.
  - **Vida de cada equipo turno a turno:** una línea por jugador, con su nombre al final de la línea. Al pasar el mouse se ven los valores de ese turno.
  - **Daño por arma:** barras de un solo color, con el ícono de cada arma.
- Al terminar la partida, la pantalla final suma el botón **Estadísticas**, que abre directo esa pestaña.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `historial-visual`: se suma la pestaña de estadísticas con sus gráficos.

## Impact

`registro.gd` (vida por equipo en cada turno y cálculo de estadísticas), un script nuevo `estadisticas_vista.gd` (gráficos dibujados por código), `registro_vista.gd` (pestañas), `juego.gd` (botón en la pantalla final), pruebas y LEEME.
