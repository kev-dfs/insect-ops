# Insect Ops

Insectos de 2 a 8 jugadores se enfrentan por turnos en una isla de cubos que se puede destruir.

Necesita **Godot 4.7.2** en Windows. Se instala una vez, desde una terminal: `winget install GodotEngine.GodotEngine --version 4.7.2`.

- **Jugar:** doble clic en `JUGAR.bat`.
- **Correr las pruebas automáticas:** doble clic en `PROBAR.bat` (demora unos minutos).
- **Mirar el mapa grande:** doble clic en `VER_MAPA.bat`.
- **Mirar una partida de puros bots:** doble clic en `VER_BOTS.bat`.

## Cómo se juega

El menú principal tiene **Partida rápida** (juega de una con lo último elegido), **Nueva partida**, **Ajustes** (el sonido) y **Salir**. Una partida nueva se arma en pasos:

1. **Jugadores:** agrega de 2 a 8, elige su color, marca cada uno como **Persona** o **Bot**, el nivel de cada bot y los insectos por jugador (1 a 4).
2. **La partida:** armas, TNT escondida, vida base, segundos por turno, mapa y cuándo sube el agua. De fondo se ve una isla del tipo de mapa elegido.
3. **Insectos:** cada Persona elige los suyos; los del Bot salen al azar.

Después:

4. Cada turno dura 30 segundos (configurable). Puedes moverte, usar tu habilidad y hacer **un** ataque.
5. Después de disparar tienes 3 segundos para esconderte.
6. Todos contra todos: gana el último que quede con insectos. Quién parte se sortea.

## El agua sube

Para que las partidas no se alarguen, desde el segundo 600 (minuto 10) el mar sube un bloque cada 60 segundos, al cambiar de turno. Ambos tiempos se cambian en la pantalla de partida ("Nunca" la desactiva). El agua entra solo por donde hay camino: un valle rodeado de cerros sigue seco hasta que el mar pasa su borde más bajo, o hasta que alguien le abre un hueco.

## Mapas

- **Llanura:** casi plano, poco refugio.
- **Colinas:** cerros suaves y rocas.
- **Valles:** zonas bajas rodeadas de cerros.
- **Ruinas:** plano, con refugios de concreto y pilares de metal.
- **Nevado:** cerros con nieve y manchones de hielo.
- **Pueblo:** casas de madera, camas elásticas de goma y cajas de metal.
- **Al azar:** uno de los seis.

Al empezar, nadie parte a menos de 7 bloques del agua.

El mapa crece con la cantidad de insectos: de 48 bloques de lado (hasta 6) a 112 (con 32).

## Controles

Haz un clic dentro de la ventana para que tome el mouse.

| Acción | Control |
|---|---|
| Caminar | W A S D |
| Saltar (1 bloque) | Espacio |
| Mirar y apuntar | Mouse |
| Elegir arma | **Tab** abre la ventana de armas (clic o tecla para elegir; Tab o Esc la cierra; mantener Tab y soltar también sirve). También 1 a 8 o la rueda del mouse |
| Atacar sin arma | F y clic izquierdo |
| Bazuca y granada | Mantener clic izquierdo para cargar y soltar |
| Metralleta | Un clic (30 balas; puedes corregir mientras dispara) |
| Escopeta | Dos clics: son dos tiros por turno |
| Lanzallamas | Un clic: lanza fuego por 3 segundos; mueve el mouse para seguir al blanco |
| Dejar TNT o mina (donde marca el cubo rojo) | Un clic |
| Ataque aéreo | 8; mueve la marca con el mouse o W A S D. La flecha en el suelo muestra hacia dónde pasa el avión y el avión chico, por dónde entra. Rueda: gira 15°. Clic derecho: gira 45°. Clic izquierdo: bombardea |
| Habilidad (una vez por turno, antes de atacar) | Q |
| Ver el mapa completo (rueda para acercar) | M |
| Pasar el turno (o no esperar la retirada) | Enter |
| Ver el historial de la partida | H |
| Mostrar u ocultar la ayuda de controles | F1 (se ve sola los 2 primeros turnos) |
| Pausa / historial / ajustes / volver al menú | Esc |
| Jugar otra vez (al terminar) | R o el botón |

## Insectos

La vida es con vida base 100; si la cambias, sube o baja en la misma proporción.

| Insecto | Vida | Habilidad | Cómo se maneja |
|---|---|---|---|
| Libélula | 80 | Vuela 3 segundos | W va hacia donde miras, Espacio sube. No se daña al caer. |
| Saltamontes | 100 | Gran salto (6 de alto, 8 de largo) | Salta hacia donde miras; S lo frena, A y D lo desvían. |
| Hormiga | 100 | Excava un túnel de hasta 5 bloques | Va derecho hacia donde miras; mirando bien abajo, baja. |
| Escarabajo | 125 | Cierra el caparazón (◆) | Recibe la mitad del daño hasta su próximo turno. |

## Armas

Abajo de la pantalla está la barra de armas con los usos que te quedan. Los usos son por jugador y por partida.

| Tecla | Arma | Usos | Qué hace |
|---|---|---|---|
| 1 | Bazuca | sin límite | Llega a unos 20 bloques. Hasta 50 de daño, menos mientras más lejos explote (nada a 3 bloques). Empuja y también te daña. |
| 2 | Metralleta | sin límite | Llega a 15 bloques. 2 de daño por bala, 60 si entran todas. |
| 3 | Dejar TNT | 3 | Pone un bloque de TNT a 4 bloques o menos; en el aire, cae. No explota hasta que algo la alcance. |
| 4 | Granada | 4 | Rebota y explota a los 3 segundos. Hasta 45 de daño. |
| 5 | Escopeta | 4 | Dos tiros por turno, 25 de daño cada uno, hasta 8 bloques. |
| 6 | Mina | 2 | Se arma al terminar tu turno. Explota cuando cualquiera pasa cerca (tú también). Hasta 45 de daño. |
| 7 | Lanzallamas | 2 | Chorro de fuego por 3 segundos, hasta 5 bloques. Quema poco a poco: 35 en total a quien quede dentro todo el rato, y lo empuja suave. Los bloques lo detienen. Prende la madera y enciende TNT y minas. |
| 8 | Ataque aéreo | 1 | Un avión suelta 5 bombas en línea. A un mismo insecto le quita a lo más 60. |

### Ataque sin arma (F)

Siempre disponible, con un rival pegado a ti.

| Insecto | Ataque | Daño | Efecto |
|---|---|---|---|
| Libélula | Picada | 30 | Alcanza hasta 4 bloques más abajo. |
| Saltamontes | Patada | 15 | Lo lanza lejos: sirve para botarlo al agua. |
| Hormiga | Mordida | 35 | El que más daña. |
| Escarabajo | Cornada | 25 | Lo levanta y lo tira hacia atrás. |

## Terreno

- **Al quedar fuera en tierra,** el insecto termina de volar y caer, explota y quita hasta 25 a los de al lado. El que se ahoga no explota.
- **TNT:** escondida en el terreno. Si la alcanza una bala o una explosión, o la hormiga la pica al excavar, estalla (hasta 40 de daño) y puede hacer estallar otras: explotan de a una, y cada una pega 20 % más que la primera (hasta el doble). Lanza a los insectos por el aire, y en cadena los empujones se suman.
- **Caídas:** más de 3 bloques quitan 10 por cada bloque extra.
- **Agua:** el que cae, o al que alcanza, queda fuera.

La bala es la unidad de daño a los bloques. Un bazucazo vale 25 balas en el centro (una TNT, 20), menos mientras más lejos; lo que no se rompe queda trizado. No hay bloques indestructibles.

| Material | Balas para romperlo | Bloques que rompe un bazucazo en suelo plano | Daño que deja pasar |
|---|---|---|---|
| Arena | 2 | 22 | 75 % |
| Tierra y pasto | 3 | 18 | 50 % |
| Piedra | 5 | 14 | 25 % |
| Concreto | 10 | 5 | nada |
| Hielo | 2 | 22 | 75 % |
| Madera | 4 | 14 | 50 % |
| Goma | 6 | 14 | 50 % |
| Metal | 20 | 1 (solo el golpeado) | nada |

- **Hielo:** cuesta partir y cuesta frenar; el que aterriza lanzado sigue resbalando.
- **Goma:** el que cae encima rebota y no pierde vida; el que choca de lado volando rebota hacia atrás.
- **Metal:** solo lo rompe un bazucazo directo o 20 balas.

### Fuego

- Solo se quema la **madera**.
- Se prende cuando una explosión la alcanza **sin llegar a romperla**, o con el lanzallamas. Las balas no la prenden.
- En cada cambio de turno el fuego pasa a la madera pegada y lo que ardía desaparece.
- Quita 10 de vida a quien esté pegado a un bloque que arde, y enciende la TNT que toque.

## Marcador

Arriba a la derecha: cada jugador con un tramo por insecto (lo lleno es su vida, la cruz es que quedó fuera) y su vida total, además del tiempo de partida y lo que falta para que suba el agua.

## Historial

Arriba a la izquierda aparecen avisos cortos con íconos, solo de lo importante: daño (quién, con qué, a quién y cuánto), insectos fuera (en rojo), estallidos de TNT y minas, y subidas del agua. Se ven a lo más 4 y se borran solos a los 6 segundos.

Con **H** se abre el historial completo (la partida queda en pausa); también está en la pausa y al terminar. Ahí:
- Todo va agrupado por turno, con una barra del color del jugador.
- Arriba hay un resumen por jugador: daño hecho, daño recibido y bajas.
- Los botones filtran: Todo, Daño, Bajas o lo de un jugador.

## Radar

Muestra solo a los que están cerca, más o menos a distancia de tiro. Un círculo es un insecto a tu altura; un triángulo indica que está más arriba o más abajo. El que juega tiene un anillo blanco, y "arriba" en el radar es hacia donde miras. Para ver a todos, usa M.

## Para cambiar números

Vida, daños, alcances y tiempos están en `scripts/config.gd`.

## Pendiente para otra versión

- Cuatro insectos más (Termita, Abeja, Araña, Luciérnaga) con sus ataques, velocidad del mouse, viento, juego online, dibujos y sonidos definitivos.

Las reglas vigentes están en `openspec/specs/` y los cambios en curso en `openspec/changes/`.
