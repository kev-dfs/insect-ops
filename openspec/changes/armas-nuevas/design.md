## Context

Las reglas viven en `scripts/armas.gd` y `scripts/mapa.gd`, sin dibujo, para poder probarlas solas. `juego.gd` las conecta con la cámara, los sonidos y el registro.

## Decisions

- **Tope de 60 por ataque aéreo.** La lista aprobada no lo decía. Sin él, un ataque bien puesto elimina a un insecto sano desde cualquier parte del mapa. Es un número en `config.gd` (`AEREO_TOPE`).
- **Las bombas miden la protección desde su último punto en el aire**, igual que el cohete; medir desde dentro del suelo les quitaba casi todo el daño.
- **La escopeta gasta un uso por turno**, no por tiro.
- **La mina no es un bloque:** se guarda aparte en el mapa, cae si se rompe lo que la sostiene y cualquier explosión la hace estallar.
- **El bot** usa las armas que le quedan; elige el ataque aéreo cuando rinde al menos 40 puntos.
- **El agua se redibuja leyendo los bloques directo.** Cada explosión al nivel del mar la rehace entera; en el mapa de 112 eso costaba unos 340 ms y ahora menos de 30.

## Risks / Trade-offs

- Los bots casi nunca usan TNT, mina ni el golpe sin arma.
- Los números de daño y de usos no se han equilibrado jugando.
- En partidas de muchos bots, el cálculo al empezar el turno de un bot puede tomar cerca de 0,1 s.
