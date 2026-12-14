## Why

Los menús se ven armados a mano: muchas flechas ◀ ▶, casillas sueltas y cada pantalla con su propio estilo. La ficha del insecto abajo a la izquierda es texto plano y no se parece al resto del juego. El dueño eligió el estilo "panel táctico" (opción A) para que todo se vea más profesional y vaya con el nombre Insect Ops.

## What Changes

- Un solo estilo para menús, pausa, final y ajustes: paneles oscuros de esquinas rectas, una franja amarilla arriba, títulos con "PASO n DE 3", un botón principal amarillo y los demás con borde.
- La pantalla "La partida" se ordena en tres pestañas: **Armas**, **Reglas** y **Mapa y agua**.
- Las armas pasan a ser fichas con su ícono que se encienden y se apagan.
- Los números (insectos, vida, segundos, agua) se eligen con una **barra por tramos** que se puede tocar directo; las flechas quedan chicas a los lados.
- Las tarjetas de jugador y la elección de insectos usan el mismo estilo.
- La ficha del turno pasa a ser una **tarjeta con retrato**: una imagen fija y chica del insecto, su nombre con el color del jugador, barra de vida y la habilidad con su tecla (Q) y si ya se usó.

## Capabilities

### New Capabilities

- `interfaz-tactica`: el estilo común de menús y paneles, y la ficha del turno.

### Modified Capabilities

Ninguna: las opciones y reglas no cambian, solo cómo se ven.

## Impact

`estilo.gd` (piezas comunes), `menu.gd`, `juego.gd` (paneles y ficha), `ajustes.gd`, `principal.gd` (recorrido con capturas), LEEME y README.
