## Context

El mapa usaba un solo tipo de relieve y la explosión atravesaba los bloques.

## Decisions

- **La protección se mide desde el último punto en el aire del cohete**, para que el bloque golpeado también cuente.
- **Ningún escalón natural mide más de 1 bloque**, para poder caminar por todo el terreno.
- **La TNT es un bloque más**: queda escondida sola, hasta que se descubre.

## Risks / Trade-offs

- Los bots no toman en cuenta la TNT al apuntar. → Se evalúa después de probar.
