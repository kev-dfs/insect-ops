## Context

Hoy `juego.gd` arma 9 `PanelContainer` con un `Label` cada uno (`_barra_armas`) y los repinta cada cuadro en `_dibujar_barra_armas`. El mouse está capturado para apuntar. El clic derecho ya se usa para girar el ataque aéreo y la rueda cambia de arma.

## Decisions

- **Tab abre el selector.** Mantener Tab lo deja abierto y al soltarlo se cierra con lo elegido; un toque corto lo deja abierto hasta elegir o volver a presionar Tab o Esc. Así sirve para quien prefiere rapidez y para quien prefiere mirar con calma.
- **Con el selector abierto se libera el mouse** para hacer clic. Al cerrarlo se vuelve a capturar y la cámara queda donde estaba, sin saltos.
- **Íconos dibujados por código** en `scripts/iconos.gd`, con el mismo estilo pixelado de `texturas.gd` (16 × 16, escalados sin suavizado). No se agregan archivos de imagen, igual que el resto del juego. Los usa también el historial.
- **Usos como puntitos**: hasta 4 puntitos llenos o vacíos; "∞" para las que no tienen límite.
- **El ataque sin arma** va en la casilla 9 con el nombre propio del insecto (Picada, Patada, Mordida, Cornada).
- **No pausa el turno**: abrir el selector no debe servir para ganar tiempo.
- **En el turno de un bot** no se muestra ni el indicador ni el selector.
- **El selector es un nodo aparte** (`selector_armas.gd`, un `Control`) que recibe qué arma está elegida y cuántos usos quedan, y emite `elegida(arma)`. `juego.gd` solo lo conecta.

## Risks / Trade-offs

- Tab era una tecla libre, pero hay que avisarlo en la ayuda de pantalla y en el LEEME → Se actualizan los dos.
- Íconos de 16 × 16 pueden parecerse entre sí → Cada uno con una silueta y un color distintos; se ajustan después de que el dueño los vea.
