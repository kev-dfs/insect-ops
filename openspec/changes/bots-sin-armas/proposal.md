## Why

El dueño dejó una partida de 8 bots con solo el ataque aéreo activo, que trae 1 uso. Cuando cada bot gastó el suyo, todos se pusieron a pasar el turno y la partida quedó trabada.

El juego ya tiene un ataque sin arma para todos los insectos (tecla F): mordisco, patada, picada, etc. El bot sí lo usa, pero solo cuando por casualidad queda pegado a un rival. Sin armas a distancia, camina hasta ver al rival y ahí pasa, en vez de acercarse y pegarle.

## What Changes

- **Sin armas a distancia, el bot va a pegar:** camina hasta quedar al lado del rival que le queda más cerca por el terreno y lo ataca sin arma.
  - No se detiene al verlo de lejos; sigue hasta alcanzarlo.
  - Si en el turno no alcanza a llegar, avanza lo que pueda y sigue en el próximo turno.
  - Si tiene TNT o mina y el rival está cerca, primero le deja eso al lado (hace más daño que el golpe).
- **Pegado a un rival y sin otra arma, siempre pega.** Hoy lo hace solo la mitad de las veces si el golpe no lo bota ni lo remata.
- **Pasar el turno queda como último recurso:** cuando no hay camino al rival (otra isla, agua al medio) y no tiene nada más.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `rival-bot`: qué hace el bot cuando no le quedan armas a distancia.

## Impact

`bot.gd` (decidir, caminar, ruta hasta pegarse) y `pruebas/probar_bot.gd`. No cambia nada para las personas.
