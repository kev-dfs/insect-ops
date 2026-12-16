## Why

En tu turno la cámara se quedaba siempre detrás de tu insecto: la hormiga kamikaze, una granada o un cohete lejano explotaban fuera de la vista y no se sabía qué habían hecho. El lanzallamas sonaba mientras quemaba pero no mostraba daño hasta el final.

## What Changes

- En tu turno, cuando termina la retirada (o la saltas con Enter), la cámara sigue lo que todavía anda suelto (granada, kamikaze, cohete) y se queda mirando dónde explotó o cayó al agua, igual que en el turno del bot.
- El lanzallamas quema en 5 pulsos (`LLAMA_PULSOS`, reemplaza a `LLAMA_TRAMO`): en cada pulso van juntos el daño, el empujón (más fuerte, 3.0), el sonido y el número chico. Al final, el total grande.
- La meta de llegar va tierra adentro cuando se puede, y siempre se ve su poste y anillo (antes, con un plano de 3 × 3, solo salía en el mapa).
- Si quedan menos insectos vivos de los que hay que llevar a la meta, la misión se pierde al tiro.

## Impact

- `scripts/juego.gd`, `scripts/mision.gd`, `pruebas/probar_arsenal.gd`.
