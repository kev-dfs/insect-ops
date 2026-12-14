## Why

El dueño notó tres cosas que confunden:
- La flecha del ataque aéreo es tan grande que no se sabe si es la dirección o la zona de daño.
- Si un golpe de 40 le pega a un insecto con 1 de vida, dice "-1", como si el arma fuera débil.
- Un insecto que queda fuera a mitad de una ráfaga explota en medio del ataque, que se ve desordenado.

## What Changes

- **Ataque aéreo:**
  - cada bomba muestra su zona de daño real: un círculo rojo transparente del tamaño de su alcance, con borde y un punto donde cae;
  - el sentido se muestra con flechitas blancas chicas que avanzan por la línea;
  - el avión chico sigue marcando por dónde entra.
- **Daño completo:** el número que aparece y el historial dicen el daño del golpe ("-40"), aunque la vida no baje de 0. Al que ya quedó fuera no se le suma más daño.
- **Muertes al final, como en los juegos de gusanos:** el que queda en 0 espera en pie hasta que termina todo el ataque (cohete, ráfaga, llamas, granada, bombas del avión) y recién ahí explota.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `armas`: marca del ataque aéreo, número de daño y momento de la explosión al quedar fuera.

## Impact

`juego.gd` (marcas y espera de las muertes), `insecto.gd` (`herir` devuelve el daño completo), pruebas de arsenal y registro.
