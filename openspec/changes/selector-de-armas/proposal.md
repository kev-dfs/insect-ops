## Why

La barra de armas de abajo son 9 cajas iguales con texto ("3 / TNT / quedan 3"). Se ve rústica, ocupa todo el ancho y cuesta distinguir las armas. El dueño pidió una ventana para elegirlas o algo más pulido.

## What Changes

- **Indicador compacto abajo al centro**: solo el arma elegida, con su ícono, nombre, usos que quedan y el recordatorio "Tab: armas". Reemplaza la barra de 9 cajas.
- **Selector de armas** que se abre con **Tab** (mientras se mantiene apretado o con un toque, ver `design.md`):
  - Grilla de 3 × 3 con las 8 armas y el ataque sin arma del insecto.
  - Cada casilla tiene un **ícono dibujado por código**, el nombre, su tecla y los usos como puntitos (● ● ○).
  - Las armas agotadas o desactivadas se ven apagadas y no se pueden elegir.
  - Abajo, una línea describe el arma bajo el mouse: daño, alcance y cómo se usa.
  - Se elige con un clic, y también con las teclas 1 a 8 y F.
- **Se mantienen** las teclas 1 a 8, F y la rueda del mouse para cambiar rápido sin abrir nada.
- El tiempo del turno **sigue corriendo** con el selector abierto.

## Capabilities

### New Capabilities
- `selector-armas`: cómo se ve y se elige el arma.

## Impact

- `scripts/juego.gd` (se reemplaza `_barra_armas` y `_dibujar_barra_armas`), nuevo `scripts/selector_armas.gd`, nuevo `scripts/iconos.gd` (lo comparte el historial).
- `LEEME.md` (controles), `pruebas/probar_arsenal.gd`.
