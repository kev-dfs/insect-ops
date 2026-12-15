## Why

Los insectos ya movían las patas, aleteaban y se aplastaban al aterrizar, pero el cuerpo iba rígido: caminar, correr o recibir un golpe se veía igual. Falta peso y expresión.

## What Changes

- Caminando, el cuerpo rebota con cada paso y se mece un poco.
- Corriendo (Shift), las patas van más rápido, el cuerpo se inclina hacia adelante y levanta polvito.
- Quieto, respira (casi nada, para que no parezca estatua).
- Al recibir daño, se sacude y se pone rojo un momento.

## Impact

- `scripts/insecto_vista.gd` (`_animar_cuerpo`, `_colorear_golpe`), `scripts/efectos.gd` (`polvo`, tamaño de las piezas), `scripts/juego.gd` (polvo al correr).
- `pruebas/probar_reacciones.gd` (`_animaciones`).
