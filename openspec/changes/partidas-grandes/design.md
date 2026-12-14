## Context

La versión inicial asume 2 equipos, 3 insectos, turnos de 45 segundos y un mapa fijo de 32. El tamaño del mapa y la lista de colores ya se dejaron variables para hacer el visor (`VER_MAPA.bat`). No hay ningún sonido programado.

## Goals / Non-Goals

**Goals:**
- Partidas de 2 a 8 jugadores, personas o bots.
- Que desde un lado del mapa no se alcance cómodamente al otro en las partidas grandes.
- Sonido propio.

**Non-Goals:**
- Armas nuevas (quedan para más adelante).
- Equipos aliados, juego en línea, viento.
- Límite de bloques por turno (decisión del dueño).
- Sensibilidad del mouse (queda para los ajustes generales).

## Decisions

**Todos contra todos.** Cada jugador es su propio equipo. La partida deja de asumir 2 y recorre una lista de jugadores.

**Tamaño del mapa.** Lado = raíz de (insectos × 392), redondeado a múltiplos de 8, entre 48 y 112. Con 32 insectos da 112, o unos 290 bloques de tierra por insecto. El dueño confirmó 112.

**Alcance medido.** Porcentaje de rivales que se pueden atacar en un turno, con 32 insectos, caminando por el terreno y disparando hasta 23 bloques (promedio de 3 mapas; no cuenta habilidades ni el tiempo de apuntar, así que en la práctica es menos):

| Lado | Turno de 30 s | Turno de 15 s | Sin moverse |
|---|---|---|---|
| 80 | 94 % | 74 % | 21 % |
| 96 | 86 % | 56 % | 14 % |
| 112 | 75 % | 43 % | 12 % |
| 128 | 65 % | 34 % | 7 % |

Con turnos de 30 segundos y sin límite de bloques, el objetivo de "solo atacar a los cercanos" se cumple solo en parte. Se acepta probarlo así; si molesta, las palancas son menos segundos, caminar más lento o un límite de bloques. En partidas chicas (mapa de 48) se alcanza a cualquiera.

**Alcances.** Bazuca: bajar su potencia máxima de 26 a cerca de 20. Metralleta: las balas se detienen a 15 bloques.

**Aparición.** Solo en la isla principal (el trozo de tierra conectado más grande), con la mayor separación que permita el total de insectos.

**Bot con muchos rivales.** Primero ordena a los rivales por distancia caminando y solo calcula tiros contra los más cercanos, para no demorarse. Camina siguiendo una ruta por el terreno en vez de ir en línea recta.

**Sonido.** Generado por código, sin archivos de otros juegos. El volumen se guarda en un archivo de ajustes del juego.

## Risks / Trade-offs

- **Partidas muy largas.** 8 jugadores con 4 insectos son 32 insectos; con unos 2 bazucazos por insecto, más de 60 ataques. → Se prueba; la vida base permite acortarlas.
- **Persona eliminada.** Si solo quedan bots, habrá que mirar o salir por la pausa. → Se decide después de probar.
- **Demora al armar el mapa.** El visor tardó unos 2,5 segundos en 112. → Mostrar "Armando el mapa…".
- **Tirones tras una explosión.** El radar hoy redibuja el mapa entero. → Redibujar solo lo que cambió.
- **Colores parecidos** (rojo, naranjo, rosado). → Se revisan en pantalla con 8 jugadores.
- **El bot y los cerros.** En mapas grandes puede quedarse pegado. → Pruebas de partidas completas solo con bots.
