## Context

Los avisos en pantalla duran 3 segundos y solo muestran el último.

## Decisions

- **El historial es una lista aparte del dibujo** (`registro.gd`), para probarlo sin pantalla.
- **La metralleta anota una línea por víctima**, no una por bala.
- **Abrirlo detiene la partida**, para no gastar el turno leyendo.

## Risks / Trade-offs

- En el costado izquierdo hay harto texto junto. → Se ajusta si molesta al probarlo.
