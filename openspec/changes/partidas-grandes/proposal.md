## Why

Hoy solo se puede jugar 1 contra 1 en un mapa chico, donde desde cualquier parte se ataca a cualquiera. Se quiere poder armar partidas de hasta 8 jugadores, mezclando personas y bots, en mapas que crezcan según la cantidad de insectos, con una pantalla de configuración como la de otros juegos y con sonido.

## What Changes

- **BREAKING** El menú "contra el bot / 2 jugadores" se reemplaza por una pantalla de configuración de partida.
- De 2 a 8 jugadores, todos contra todos; cada uno es Persona o Bot (con su nivel) y tiene su color.
- Se configura: armas activas (casillas), insectos por jugador (1 a 4), vida base y segundos por turno.
- El turno pasa de 45 a 30 segundos (configurable).
- El mapa crece según el total de insectos (48 a 112 de lado).
- La bazuca baja su alcance a unos 20 bloques y la metralleta a 15.
- Se agrega sonido, con control de volumen.
- No se limita cuántos bloques se camina por turno.

## Capabilities

### New Capabilities
- `configuracion-partida`: pantalla para definir jugadores, armas, insectos, vida y tiempo antes de jugar.
- `sonido`: efectos de sonido del juego y su volumen.

### Modified Capabilities
- `menu-inicio`: se quita la pregunta de modo y de dificultad; cambia la elección de insectos.
- `partida-turnos`: turnos entre varios jugadores, tiempo configurable y ganador.
- `mapa-destructible`: tamaño según la cantidad de insectos.
- `armas`: alcances nuevos y armas que se pueden desactivar.
- `insectos`: la vida depende de la vida base elegida.
- `camara-radar`: distinguir hasta 8 jugadores y mapas grandes.
- `rival-bot`: varios rivales, nivel por bot y armas desactivadas.

## Impact

- Casi todo el juego se toca: menú, partida, bot, radar, cámara y generación del mapa.
- La versión inicial (`version-inicial`) debe archivarse antes que este cambio, porque aquí se modifican sus requisitos.
- Ya existe un visor (`VER_MAPA.bat`) para decidir el tamaño del mapa; no es parte del juego.
