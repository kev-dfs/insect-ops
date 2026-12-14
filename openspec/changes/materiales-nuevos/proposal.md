## Why

El dueño aprobó una lista de 8 materiales. Hoy hay 4 (arena, tierra, piedra y concreto); faltan 4 con comportamientos propios.

## What Changes

- Hielo: se rompe con 2 balas, deja pasar 75 % del daño y resbala.
- Madera: 4 balas, 50 %, se quema y el fuego se propaga.
- Goma: 6 balas, 50 %, los insectos rebotan y no sufren daño al caer en ella.
- Metal: 20 balas, 0 %. Un bazucazo directo todavía lo rompe.
- Los insectos parten a 7 bloques o más del agua (pedido del dueño: muchos morían al primer bazucazo).
- Dos tipos de mapa nuevos para que se vean: Nevado (hielo) y Pueblo (casas de madera, camas elásticas de goma y cajas de metal). Los búnkeres de Ruinas pasan a tener pilares de metal.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `materiales`: se suman hielo, madera, goma y metal.
- `mapa-destructible`: se suman los tipos de mapa Nevado y Pueblo.

## Impact

Reglas del mapa y de los insectos, dibujo de bloques, radar, menú de partida, bot y pruebas.

Las granadas todavía no existen: su rebote en la goma queda para el cambio de armas.
