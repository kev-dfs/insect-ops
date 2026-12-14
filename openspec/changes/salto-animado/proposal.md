## Why

El dueño notó que el salto se ve tieso: al caminar los insectos mueven las patas, pero al saltar suben y bajan como una figura de cartón.

## What Changes

Solo cambia el dibujo; la física y la red no cambian (la simulación sigue igual, así que no rompe el lockstep).
- **Al despegar:** el cuerpo se estira hacia arriba y las patas quedan atrás, como si acabara de empujar el suelo.
- **Subiendo:** las patas se recogen bajo el cuerpo.
- **Bajando:** las patas se abren y se estiran hacia adelante, buscando el suelo.
- **Al aterrizar:** el cuerpo se aplasta un momento (más mientras más fuerte cae) y las patas se doblan hacia afuera; luego vuelve a su forma.
- Un escalón al caminar no cuenta como salto, para que no rebote a cada paso.

No hay un agachón antes del salto porque el salto sale apenas se aprieta la tecla. Retrasarlo cambiaría cómo se juega.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `insectos`: cómo se ven al saltar.

## Impact

`scripts/insecto_vista.gd` (`_animar_salto` y las patas en `actualizar`). Se nota en la partida, en el mapa de la historia y en los retratos del menú (estos no saltan, así que no cambian).
