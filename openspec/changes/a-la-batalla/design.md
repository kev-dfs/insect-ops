## Context

El paso 3 de "Nueva partida" hoy es una ventana por persona, en secuencia. Se quiere elegir en paralelo, ver a todos y dejar listo el camino al juego en línea.

## Decisions

- **Modelo aparte de la vista.** `sala.gd` guarda:
  - por jugador: dueño (`"local"` o el id de un remoto), bot o persona, insectos elegidos, listo y voto de mapa;
  - el anfitrión.
  Todas las acciones pasan por funciones del modelo (`elegir(jugador, tipo)`, `quitar`, `marcar_listo`, `votar`), que revisan si quien las pide puede hacerlas. En línea, esas mismas funciones serán los mensajes que viajan por la red.
- **Foco en local.** Con un solo mouse, la columna activa es la última que se tocó y se ve con el borde brillante. Las opciones de arriba agregan a esa columna. Con teclado, Tab pasa de una columna a otra.
- **Retratos.** Son los de `retrato.gd`, en vistas chicas (96 × 72). Solo gira el de la columna con foco, para que 32 retratos no carguen la máquina.
- **Distribución.** Hasta 4 columnas por fila; de 5 a 8 jugadores, dos filas dentro del panel fijo de los pasos.
- **"¡A la batalla!"** Columnas que entran con un tween corrido 0,08 s entre una y otra, y un golpe de sonido.
- **Votación de mapa.** Solo se muestra si hay más de un dueño. Gana el más votado y un empate se sortea con la semilla de la partida, para que todos vean el mismo resultado.

## Non-Goals

- La conexión en línea (salas, invitaciones, sincronizar turnos): va en el cambio `juego-en-linea`.
- Mandos con cursores propios: más adelante, sobre el mismo modelo.

## Risks / Trade-offs

- [En local, alguien podría elegir en la columna de otro] → es igual que hoy en un mismo computador; en línea lo impide el dueño.
