## Why

El dueño probó el menú y encontró tres cosas:
- La pantalla de inicio quedó muy alargada hacia abajo: siete botones en columna, con la frase encima del nombre y todo junto.
- En la Sala, la vida y la habilidad de cada insecto solo salían al pasar el mouse. Para comparar había que memorizarlas.
- El botón "¡Listo!" con el equipo completo no parecía botón: parecía que había un error y no dejaba ir a la batalla.

## What Changes

- **Inicio:**
  - el nombre arriba y la frase debajo, con aire antes de los botones;
  - "Partida rápida" grande;
  - las tres formas de jugar (Historia, Nueva partida, Tutorial) en una fila, con ícono;
  - abajo, la versión y dos íconos: engranaje (Ajustes) y apagar (Salir), con su nombre al pasar el mouse.
  - El panel queda más ancho que alto.
- **Sala:**
  - cada ficha del catálogo muestra, bajo el nombre, la vida (número y barrita: llena es el que más tiene) y el nombre de la habilidad;
  - todo cabe en una fila de 8.
- **"¡Listo!"** tiene tres caras:
  - gris "Elige N más" mientras falta;
  - amarillo "¡Listo!", como los botones principales, cuando ya se puede;
  - "✓ ¡Listo!" encendido después de apretarlo.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `menu-inicio`: orden de la pantalla de inicio y lo que muestra la Sala.

## Impact

`scripts/menu.gd`, `estilo.gd` (`principal`), `iconos.gd` (íconos engranaje, apagar, bandera y diana; `grande`). Los nombres de los botones no cambian (`ajustes`, `salir`, `historia`, `listo0`…), así que el recorrido automático y las pruebas siguen igual.
