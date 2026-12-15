## Why

Los trofeos le dan al jugador metas chicas además de "ganar": probar cada insecto, cada arma, cada mapa, buscar jugadas raras. En Steam, los jugadores esperan logros. Si el juego tiene sus propios trofeos primero, funcionan en itch.io y sin internet, y después solo hay que copiarlos a Steam (ver `openspec/changes/funciones-steam`).

## What Changes

- **Trofeos propios:** un módulo que escucha lo que pasa en la partida (daño, bajas, estallidos, agua, victoria) y desbloquea trofeos. Se guardan en `user://guardado/trofeos.json`, junto con los contadores acumulados (por ejemplo, bloques excavados en total).
- **Aviso al ganar uno:** una tarjeta chica abajo a la derecha, con ícono, nombre y cómo se ganó, por 4 segundos. No pausa ni tapa la mira.
- **Pantalla "Trofeos"** en el menú principal: todos los trofeos, con los ganados en color y fecha, y los que faltan en gris. Los ocultos se ven como "???" hasta ganarlos. Arriba: "12 de 32".
- **Solo cuentan las personas:** si un bot hace la jugada, nadie gana el trofeo. En una partida local con varias personas, el trofeo es del perfil del PC (un solo perfil por ahora) cuando lo gana cualquier persona.
- **Steam después:** cada trofeo tiene un identificador fijo en inglés sin espacios (por ejemplo `MORDIDA_DE_GRACIA`), el mismo que se usa en Steam. Los contadores ("acumula X") pasan a estadísticas de Steam.
- **Íconos:** uno por trofeo, con el estilo de los íconos del historial.

### Lista propuesta (32 trofeos)

"Oculto" = no se dice cómo se gana hasta tenerlo (sirve para las sorpresas y los chascarros).

#### Multijugador y partidas sueltas (24)

| # | Nombre | Cómo se gana | Oculto |
|---|---|---|---|
| 1 | Primeras patitas | Termina tu primera partida | No |
| 2 | Bandera en alto | Gana una partida y conquista la isla | No |
| 3 | Mordida de gracia | Deja fuera a un rival con la mordida de la hormiga | No |
| 4 | Al agua, pato | Bota a un rival al agua con la patada del saltamontes | No |
| 5 | Francotirador de patio | Deja fuera a un rival con la bazuca a 15 bloques o más | No |
| 6 | Fuegos artificiales | Haz estallar 3 TNT en cadena en un mismo ataque | No |
| 7 | Asado de domingo | Deja fuera a un rival con el lanzallamas o con madera ardiendo | No |
| 8 | Picadura lenta | Un rival queda fuera por el veneno del aguijón de la abeja | No |
| 9 | Pegado como chicle | Atrapa a un rival con la araña y déjalo fuera en tu siguiente turno | No |
| 10 | Apaga y vámonos | Encandila a 3 rivales con un solo destello de la luciérnaga | No |
| 11 | Caparazón de acero | Con el caparazón cerrado, el escarabajo recibe 40 o más en un solo golpe y queda en pie | No |
| 12 | Dos pájaros de un tiro | Deja fuera a 2 rivales con un solo ataque | No |
| 13 | Lluvia de fierro | Dale a 3 insectos rivales con un solo ataque aéreo | No |
| 14 | Pisaste el palito | Un rival pisa tu mina y queda fuera | No |
| 15 | Tiro al platillo | Deja fuera a un rival mientras está en el aire (volando, saltando o cayendo) | No |
| 16 | Último en pie | Gana con un solo insecto vivo y 10 de vida o menos | No |
| 17 | Intocable | Gana con 3 o más insectos por jugador sin perder ninguno | No |
| 18 | Con el agua al cuello | Gana una partida después de que el mar subió 5 bloques | No |
| 19 | Rey de la isla | Gana una partida de 8 jugadores | No |
| 20 | Domador de bots | Gana contra 3 o más bots en nivel Difícil | No |
| 21 | Zoológico completo | Gana al menos una partida con cada uno de los 8 insectos en tu equipo (acumulado) | No |
| 22 | Mochilero | Juega una partida en cada uno de los 6 mapas (acumulado) | No |
| 23 | Autogol | Quedas fuera con tu propio ataque | Sí |
| 24 | Topo con diploma | Excava 100 bloques con la hormiga, en total (acumulado) | Sí |

#### Modo historia (8)

Se ganan en `openspec/changes/modo-historia`.

| # | Nombre | Cómo se gana | Oculto |
|---|---|---|---|
| 25 | Hormiguero en pie | Termina el capítulo 1 (Llanura) | No |
| 26 | Medio camino | Termina el capítulo 3 (Valles) | No |
| 27 | Deshielo | Vence a la Langosta en el capítulo 5 (Nevado) | Sí |
| 28 | La isla es nuestra | Termina el modo historia | No |
| 29 | Tres de tres | Saca las 3 estrellas en una misión | No |
| 30 | Ni un rasguño | Termina una misión de historia sin perder ningún insecto | No |
| 31 | Muda completa | Usa todas las mudas (mejoras) de un mismo insecto | No |
| 32 | Coleccionista de estrellas | Saca las 3 estrellas en todas las misiones | No |

Reglas de cada trofeo, para que no haya dudas al programarlos:

- "Dejar fuera" cuenta al que hizo el ataque, aunque la baja llegue después (por ejemplo, cayó al agua por el empujón o explotó al final del ataque).
- El veneno (8) cuenta para el dueño de la abeja que puso el último aguijón.
- Una TNT encendida por una mina o por fuego cuenta para el que causó la primera explosión.
- En partidas con un solo jugador humano y bots, se ganan igual (salvo que la regla diga otra cosa).

### Lo que se decidió al hacerlo (2026-12-15)

- **Lista aprobada** por el dueño.
- **Perfil:**
  - Hoy los trofeos son del perfil del PC y se guardan en `user://guardado/perfiles/pc/trofeos.json`.
  - El código ya trabaja con un perfil (`Trofeos.perfil`). Con Steam, el perfil pasa a ser la cuenta de Steam y se suma un "servicio" que avisa cada trofeo a Steam.
- **Algunas reglas, más simples:**
  - "Dos pájaros de un tiro" cuenta 2 bajas en el mismo turno.
  - "Asado de domingo" es solo con el lanzallamas: la madera ardiendo no tiene autor.
  - "Pegado como chicle": dejar fuera a un rival que está pegado.
  - "Con el agua al cuello": el mar subió 5 veces.
- **En línea,** cada computador gana solo con los equipos de su persona.

## Capabilities

### New Capabilities

- `logros`: trofeos propios, su guardado local, el aviso y la pantalla de trofeos, y su paso a Steam.

### Modified Capabilities

Ninguna (el menú principal suma un botón "Trofeos"; se detalla en tareas).

## Impact

- Módulo nuevo `trofeos.gd` (escucha señales de `juego.gd`; no cambia reglas del juego).
- Algunas señales nuevas en la partida si faltan: "quedó fuera, por quién y con qué", "TNT en cadena", "insecto en el aire".
- Botón "Trofeos" en el menú y pantalla nueva.
- Archivo `user://guardado/trofeos.json` (la misma carpeta que copia Steam Cloud).
- Pruebas automáticas: una por trofeo, con una partida armada que lo provoca.
- 32 íconos.
