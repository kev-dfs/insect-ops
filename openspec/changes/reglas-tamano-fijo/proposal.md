## Por qué

En "Mapa y agua", al cambiar "Cómo termina" aparecían o desaparecían filas y toda la página cambiaba de tamaño y de lugar.

## Qué cambia

- La columna de la derecha tiene un tamaño fijo, pensado para el caso con más filas (sube el agua), y se arma desde arriba: "Mapa" y "Cómo termina" no se mueven; solo cambian las filas de abajo.
- Los rótulos tienen siempre el mismo ancho.
- El recorrido de fotos del menú saca una foto con cada final.

## Impacto

`scripts/menu.gd`, `scripts/principal.gd`.
