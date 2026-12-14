## Context

Hasta ahora el agua era un plano fijo bajo el mapa.

## Decisions

- **El agua entra desde el borde**, bloque a bloque, solo por huecos conectados. Un túnel o una explosión que abra un paso la deja entrar.
- **Sube al cambiar de turno**, como en Worms, para que nadie se ahogue a mitad del suyo.
- **Los bloques cubiertos no desaparecen**, quedan sumergidos.
- **Los mapas planos parten más altos** para no inundarse enteros al primer nivel.

## Risks / Trade-offs

- Cada subida recorre el mapa: cerca de 0,1 s en 112. → Ocurre solo al cambiar de turno.
