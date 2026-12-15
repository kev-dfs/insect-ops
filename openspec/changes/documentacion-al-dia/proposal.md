## Why

Antes de publicar, el dueño pidió que el LEEME y el README tengan el detalle real del juego. Comparados con el código, tenían datos viejos o equivocados: la TNT del terreno decía 40 (son 55), las teclas de armas eran las de antes, faltaban 29 scripts y 5 pruebas en el README, y la lista de pendientes nombraba cosas ya hechas.

## What Changes

- **LEEME:**
  - números corregidos (TNT 55 y 27 balas, cadena +20 % por eslabón hasta el doble);
  - qué rompen la espina, la escopeta y el mordisco;
  - controles con las teclas 1 a 5;
  - nombres reales de los pasos, rangos de las opciones y música por isla;
  - lo que ya está hecho y lo pendiente del juego en línea;
  - detalles que faltaban de insectos, armas y fuego.
- **README:**
  - 13 armas y todos los scripts por grupo, sin conteo de líneas (se desactualizaba solo);
  - las 21 pruebas, el árbol del proyecto completo y los dos workflows;
  - estado y pendientes al día.
- **Misiones:** dos pistas decían "F y clic"; ahora dicen tecla 4.

## Capabilities

### Modified Capabilities

- `menu-inicio`: las pistas del juego nombran las teclas que existen.

## Impact

- `LEEME.md`, `README.md`, `CHANGELOG.md` y `scripts/misiones.gd`.
