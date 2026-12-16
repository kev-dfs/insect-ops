## Por qué

Al caer el ataque aéreo se sentía lag. Medido en una partida de verdad (RTX 3060 Ti, estilo jardín): un cuadro normal dura ~7 ms, y el ataque daba tirones de 40 a 60 ms, más el juego congelado a propósito en cada golpe.

## Qué cambia

- **Un solo congelado por ataque aéreo:** cada golpe de 10 o más congela la partida 30 a 120 ms para que se sienta; con 5 bombas seguidas eso se notaba como lag. Ahora el ataque aéreo congela solo en el primer golpe.
- **Abejorro y abejitas preparados al empezar:** se dibujan diminutos un instante al empezar la partida, así la tarjeta de video no da un tirón (~40 ms) la primera vez que alguien pide el ataque.
- **Zona del agua más rápida:** la zona celeste se recalcula después de cada explosión; ahora usa índices en vez de diccionarios (12 ms → 2,5 ms).
- **Lomas de a 2 trozos por cuadro:** un cráter que toca 4 trozos se dibuja en 2 cuadros.
- **Destello con una sola esfera:** cada explosión ya no arma su esfera de 64 × 32 caras.
- **Números de daño con letra fija:** el tamaño va en la escala, no en el tamaño de letra (cada tamaño nuevo obligaba a dibujar las letras de nuevo).

Solo es dibujo y tiempos: no cambia las reglas ni el azar de la partida.

## Impacto

`scripts/juego.gd`, `scripts/efectos.gd`, `scripts/mapa.gd`.
