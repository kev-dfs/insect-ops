## Why

El dueño siente el juego "plano" de sonido: hay efectos, pero ni música ni ambiente. Mientras se piensa el turno solo hay silencio.

## What Changes

- Música hecha por código, al estilo de las consolas antiguas (sin archivos de audio ni licencias). Cada tema es un ciclo de 8 compases:
  - **Menú:** de aventura, en La menor.
  - **Partida:** más tranquila, para no cansar.
  - **Tensión:** la de la partida, más rápida y con más batería. Suena desde que el agua empieza a subir.
- **Fanfarria de victoria** al conquistar la isla. La música se calla antes para que se escuche.
- **Olas del mar** de fondo, bajito, siempre.
- Al cambiar de tema, uno baja y el otro sube de a poco.
- **Ajustes:** una barra nueva de "Música" (0 a 100, parte en 60), aparte del volumen general. Queda guardada.

## Capabilities

### New Capabilities

- `musica`: temas, cuándo suena cada uno, fanfarria, olas y su volumen.

### Modified Capabilities

Ninguna.

## Impact

- Scripts nuevos: `musica.gd` (compone los temas) y `pruebas/probar_musica.gd`.
- Cambian `sonidos.gd` (reproducción y cambio suave), `ajustes.gd` (barra), `menu.gd` y `juego.gd` (cuándo suena cada tema).
