## Context

`Registro` ya guarda cada daño con autor, víctima, cuánto y con qué, y cada baja con quién la causó. Falta la vida de cada equipo a lo largo de la partida. La ventana del historial ya existe, con el estilo "panel táctico".

## Goals / Non-Goals

**Goals:** ver de un vistazo quién hizo más daño, cómo fue cambiando la pelea y qué armas pesaron más.

**Non-Goals:**
- Guardar estadísticas entre partidas.
- Gráficos de torta o de dos ejes.

## Decisions

- **Vida por turno.** `Registro.turno()` guarda en la línea la vida total de cada jugador (suma de sus insectos en juego). El último punto se calcula al abrir la ventana con la vida de ese momento. No hace falta más registro.
- **Cálculo en `Registro.estadisticas()`**, sin dibujar: así se prueba sin ventana.
- **Gráficos con `_draw()`** en un `Control` propio (`estadisticas_vista.gd`), sin librerías:
  - **Daño por jugador:** barras horizontales ordenadas, porque se comparan magnitudes entre jugadores.
  - **Vida por turno:** líneas de 2 px con un solo eje, porque es cambio en el tiempo. El nombre va al final de cada línea y una línea guía vertical sigue al mouse.
  - **Daño por arma:** barras de un solo tono (amarillo), porque ahí el color no distingue jugadores.
- **Colores.** Cada jugador lleva su color del juego. La paleta tiene blanco, negro y gris a propósito, así que no pasa las pruebas de una paleta de gráficos. Por eso:
  - el color nunca va solo: cada barra y cada línea lleva el nombre del jugador;
  - el negro y el café se dibujan más claros sobre el fondo oscuro (`Registro.color_de`), como en el historial;
  - los números y nombres van en blanco o gris, no en el color del jugador.
- **Tabla.** Además de los gráficos hay una tabla con los mismos números, para leerlos exactos.

## Risks / Trade-offs

- [Con 8 jugadores las líneas se cruzan mucho] → el nombre al final y la guía del mouse con los valores ordenados ayudan a leerlas.
- [Partidas muy cortas: 1 o 2 turnos] → el gráfico de vida avisa "Juega más turnos para ver la pelea" si hay menos de 2 puntos.
