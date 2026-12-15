## Why

Con 13 armas y el ataque sin arma, las teclas eran 1 a 0, Z, X, C y F: un listado largo, sin orden, que mezcla números y letras. Cuesta recordar cuál es cuál.

## What Changes

- El selector (Tab) ordena las armas en 5 columnas por tipo:
  1. **Disparos:** Bazuca, Escopeta, Metralleta, Espina
  2. **Lanzables:** Granada, Piña, Gota de rocío
  3. **Trampas:** TNT, Mina, Hormiga kamikaze
  4. **De cerca:** Sin arma (el ataque del insecto), Ramazo, Lanzallamas
  5. **Desde el aire:** Ataque aéreo
- Las teclas **1 a 5** eligen la columna (la primera arma que quede). Apretar la misma tecla otra vez baja a la siguiente de esa columna y, después de la última, vuelve arriba. Se salta las que no quedan o están apagadas.
- Cada casilla muestra su tecla ("1", "1 ×2", …). Se quitan las teclas 6 a 0, Z, X, C y F.
- Cambian los textos que nombraban teclas: la ayuda en pantalla, el tutorial, una misión y el LEEME.

## Capabilities

### Modified Capabilities

- `armas`: cómo se eligen las armas con el teclado.

## Impact

- `selector_armas.gd` (GRUPOS, del_grupo, tecla_de, columnas), `juego.gd` (TECLAS_GRUPO), `tutorial.gd`, `misiones.gd`, `LEEME.md`.
- Pruebas en `probar_arsenal`.
