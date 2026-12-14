## Why

Hoy cada persona elige sus insectos en una ventana distinta, una después de otra: con 8 jugadores son 8 ventanas seguidas. Lo que ya elegiste llama menos la atención que las opciones, y nadie ve los equipos de los demás antes de partir. Además, el juego debería poder jugarse en línea más adelante, donde cada jugador elige en su propia pantalla y no todos pueden cambiar las reglas.

## What Changes

- **"Sala": una sola pantalla para elegir equipos**, que reemplaza las ventanas una tras otra.
  - Hay una columna por jugador, todas a la vista, con su color y nombre.
  - Cada persona elige en su columna, en el orden que quiera, y toca **"¡Listo!"**. Los bots ya aparecen con su equipo sorteado y listos.
  - Los elegidos se ven como tarjetas con retrato girando, borde del color y número. Los espacios que faltan se ven punteados.
  - Al hacer clic en una opción se agrega a la columna que tiene el foco (la última que se tocó).
  - Cuando todos están listos, se activa "¡A la batalla!".
- **Pantalla "¡A la batalla!"**, estilo juego de pelea: todos los equipos frente a frente, con una animación corta de entrada, "Atrás" y "¡Jugar!". La partida usa exactamente esos insectos.
- **Pensado para jugar en línea más adelante.** La Sala se arma sobre un modelo de jugadores con dueño (local o remoto) y un anfitrión:
  - cada columna la controla solo su dueño;
  - las reglas base (armas, vida, segundos, agua) las fija el anfitrión y los demás solo las ven;
  - el mapa se puede votar: cada uno marca su favorito, gana el más votado y un empate se sortea. El anfitrión puede apagar la votación.
  En local hay un solo dueño para todos, así que no aparece la votación y todo se ve como hoy.
- Partida rápida sigue saltándose todo esto.

## Capabilities

### New Capabilities

- `sala`: elección de equipos en paralelo, "¡Listo!", confirmación y roles de anfitrión y votación.

### Modified Capabilities

- `menu-inicio`: el paso 3 pasa a ser la Sala.

## Impact

- `menu.gd`: el paso 3 se reemplaza.
- Scripts nuevos: `sala.gd` (el modelo de jugadores, dueños, listos y votos, sin red) y `sala_vista.gd`.
- Cambian `retrato.gd` (retratos chicos), el recorrido del menú y las pruebas.
- Se programa cuando termine `insectos-nuevos`, que toca la misma pantalla.
- La conexión en línea queda para un cambio aparte (`juego-en-linea`).
