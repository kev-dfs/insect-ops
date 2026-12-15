## Why

En la Sala en línea el mapa lo elegía solo el anfitrión. El dueño quiere que lo voten todos, bots incluidos.

## What Changes

- En la Sala, debajo de las reglas, va una fila con los 7 mapas (también "Al azar"). Cada botón muestra sus votos.
  - Tocar uno es tu voto: queda marcado y puedes cambiarlo.
  - El que va ganando sale en amarillo y arriba dice "va ganando Nevado".
  - Al pasar el mouse se ve quién votó ese mapa.
- **Los bots votan:**
  - Cada bot posible trae su voto, al azar entre los mapas, sin "Al azar". Lo sortea el anfitrión al crear la Sala.
  - Cuentan solo los bots que juegan.
- **Resultado:**
  - Gana el más votado.
  - Si empatan, sale uno de los empatados según la semilla de la partida (igual en todos).
  - Sin votos, queda el mapa del menú del anfitrión.
- El anfitrión ya no elige el mapa con flechas. Los votos de quien se va se borran.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `menu-inicio`: votación de mapa en la Sala en línea.

## Impact

`scripts/sala_red.gd` (`votar`, `conteo`, `ganador`), `scripts/sala_red_vista.gd`, `pruebas/probar_red.gd`.
