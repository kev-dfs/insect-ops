# Propuesta: versión inicial de Bichos (nombre provisorio)

## Why

Queremos un juego de artillería por turnos, en 3D, donde dos equipos de insectos pelean en un mapa de cubos que se destruye. Esta primera versión sirve para jugarla y comprobar si es entretenida antes de agregar más.

## What Changes

- Menú de inicio que pregunta: contra el bot o 2 jugadores en el mismo computador.
- Partidas 3 contra 3 por turnos.
- Mapa pequeño de cubos, destructible, rodeado de agua.
- 4 insectos, cada uno con vida y habilidad propias.
- 2 armas: bazuca y metralleta.
- Cámara detrás del insecto, vista del mapa completo y radar.

Queda para versiones siguientes: viento, juego online, menú de ajustes (vida, cantidad de insectos y velocidad del mouse), más armas, más mapas y dibujos propios del dueño.

## Capabilities

### New Capabilities

- `menu-inicio`: elegir modo de juego e insectos, y ver el final de la partida.
- `partida-turnos`: orden de turnos, tiempo, victoria y derrota.
- `mapa-destructible`: terreno de cubos, destrucción, caídas y agua.
- `insectos`: tipos, vida, movimiento y habilidades.
- `armas`: bazuca y metralleta, apuntar y daño.
- `camara-radar`: cámara de juego, mapa completo, radar e información en pantalla.
- `rival-bot`: el rival controlado por el computador.

### Modified Capabilities

Ninguna: es un proyecto nuevo.

## Impact

- Proyecto nuevo en su propia carpeta, separado de RIELES.
- Usa Godot 4.7.2, ya instalado.
