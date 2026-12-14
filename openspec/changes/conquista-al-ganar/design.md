## Decisions

- **Bandera de cubos.** Son 8 × 5 cubos chicos, igual que el resto del mundo. La onda es un seno que avanza por las columnas y crece hacia la punta. El insecto del centro va en blanco, o en negro si el color del equipo es claro.
- **Animación por tiempo:**
  - el mástil crece en 1 segundo;
  - la bandera sube en 1,4 segundos;
  - al llegar arriba salta una lluvia de papelitos (`CPUParticles3D`).
- **Lugar.** Al lado del insecto. Se elige el costado cuyo suelo queda más parejo con sus pies.
- **Salto.** El insecto salta usando la física de siempre: se le da velocidad hacia arriba cada vez que toca el suelo. Así no atraviesa nada.
- **Cámara.** Gira alrededor del mástil a 6 bloques, un poco desde arriba. Los primeros instantes se desliza desde donde estaba.
- **Panel final.** Espera 3 segundos y queda en la mitad derecha. Un clic o una tecla lo adelanta.

## Risks / Trade-offs

- [La cámara puede quedar dentro de un cerro al girar] → va alta (3,5 bloques sobre la bandera) y mira desde arriba.
