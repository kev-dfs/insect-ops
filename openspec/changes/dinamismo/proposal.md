## Why

El juego se siente "plano": falta dinamismo. Del brainstorming del dueño:
- un sonido o música distinta en los últimos 5 segundos del turno;
- gritos propios de ciertas armas (como el "aleluya" de una granada en otros juegos);
- una nube de "pensando" cuando el insecto se queda quieto;
- caras de enojo en el que recibe daño y de risa en los compañeros del que atacó.

## What Changes

- **Últimos 5 segundos del turno:**
  - un tic por segundo (a los 5 y 4) y un tac más agudo (a los 3, 2 y 1);
  - el número del reloj se pone rojo y late;
  - la música sube un poco de tono y ritmo hasta que termina el turno.
- **Gritos al atacar:** un globo con texto sobre el insecto, según el arma:
  - "¡Fuego!" (bazuca), "¡Ratatatá!" (metralleta), "¡Ojo, que explota!" (TNT);
  - "¡Aleluya!" con un coro (granada);
  - "¡Pum!" (escopeta), "Mira dónde pisas…" (mina), "¡A la parrilla!" (lanzallamas);
  - "¡Cúbranse!" con sirena (ataque aéreo);
  - "Ni lo vio venir" (espina), "¡Jonrón!" (ramazo);
  - sin arma, el nombre de su ataque ("¡Mordida!").
- **Caras:**
  - el que recibe daño pone cara de enojo, con un gruñido;
  - los compañeros del que atacó se ríen ("jiji").
  - Si te dañas solo, nadie se ríe.
- **Nube de pensar:**
  - si la persona se queda 5 segundos quieta en su turno (sin moverse ni mover la mira), sale una nube con "mmm…";
  - los bots la muestran mientras calculan su tiro.
- Todo es solo visual y sonoro: lee la partida y no la cambia (en línea no desfasa).

## Capabilities

### New Capabilities

### Modified Capabilities

- `partida-turnos`: aviso de los últimos segundos y reacciones de los insectos.

## Impact

- `scripts/reacciones.gd` (nuevo): globos, gritos, caras y nube de pensar.
- `juego.gd`: `_apuro` (tic, número rojo que late).
- `sonidos.gd`: sonidos nuevos (tic, tac, coro, sirena, enojo, risa, mmm) y `apurar` para la música.
- `iconos.gd`: cara enojada, cara de risa y nube.
- `principal.gd`: agrega Reacciones a cada partida.
- Prueba nueva `probar_reacciones`.
