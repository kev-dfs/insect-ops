## Why

Probando la 0.10.0 con amigos, al final de la partida el título "¡Felipe (Amarillo) conquistó la isla!" quedó cortado: el panel va en la mitad derecha (para no tapar la bandera) y el título, en letra grande, no cabía en una línea.

## What Changes

- **Panel final:** el título se parte en dos líneas: "¡Felipe (Amarillo)" y "conquistó la isla!". Con nombres largos la letra se achica (36 en vez de 48) y, si aún no cabe, sigue partiendo por palabras.
- **Turno arriba:** si el texto pasa de 40 letras, la letra baja de 24 a 19, para no chocar con el marcador.
- **Sala en línea:** el nombre va en una línea y el color abajo ("Rojo · tú"); con 8 personas las columnas son angostas. Al pasar el mouse se ve el nombre completo.
- **El largo del nombre se mantiene en 12 letras:** con "(Turquesa)", el color más largo, ya suma 23. Probado con "Maximiliano1 (Turquesa)" a 1280×720 y 1920×1080.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `menu-inicio`: nombres largos en línea.

## Impact

`scripts/juego.gd` (título final y turno), `scripts/sala_red_vista.gd`.
