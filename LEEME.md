# Insect Ops

Insectos de 2 a 8 jugadores se enfrentan por turnos en una isla de cubos que se puede destruir.

Necesita **Godot 4.7.2** en Windows. Se instala una vez, desde una terminal: `winget install GodotEngine.GodotEngine --version 4.7.2`.

- **Jugar:** doble clic en `JUGAR.bat`.
- **Modo historia:** en el menú, **Historia**. "La Gran Colonia": misiones con objetivos y hasta 3 estrellas cada una. Son 6 capítulos (uno por mapa) con 18 misiones y dos jefes; cada 3 estrellas ganas una muda (+10 de vida para un insecto, solo en la historia). El progreso queda guardado.
- **Aprender a jugar:** en el menú, **Tutorial**. Practicas con tus 8 insectos contra muñecos que no atacan; a la izquierda hay una lista de cosas por probar que se marcan solas.
- **Correr las pruebas automáticas:** doble clic en `PROBAR.bat` (demora unos minutos).
- **Mirar el mapa grande:** doble clic en `VER_MAPA.bat`.
- **Mirar una partida de puros bots:** doble clic en `VER_BOTS.bat`.
- **Jugar en línea con un amigo (en prueba):** botón **En línea** del menú.
  - Escribe **Tu nombre** (se guarda).
  - Uno aprieta **Crear partida**; los demás (hasta 7) escriben su dirección en **Unirse** (puerto 24680 si no se escribe otro).
  - Todos entran a la **Sala en línea**:
    - cada uno toca sus insectos en el catálogo y marca **¡Listo!**;
    - todos **votan el mapa** (los bots también); gana el más votado y, si empatan, uno de ellos al azar;
    - el que creó la partida elige insectos por jugador y bots (pueden ser 0), y aprieta **¡Empezar!** cuando todos están listos.
  - **En la misma casa:** la dirección que sale en la pantalla de espera (por ejemplo `192.168.3.5`).
  - **En casas distintas, sin tocar el router:** quien crea la partida instala [playit.gg](https://playit.gg), crea un túnel **UDP** hacia el puerto local **24680** y le pasa a su amigo la dirección que le da playit (algo como `nombre.ply.gg:12345`). El amigo solo necesita el juego.
  - Armas, vida y tiempos son los de la última partida que armó el anfitrión en el menú.
  - **Chat:** en la Sala y en la partida, **T** abre la barra. Escribe y aprieta Enter, o toca un mensaje rápido ("¡Buena!", "Jajaja"…). Para hablar con voz, usen Discord o una llamada.
- **Probar el juego en red en un solo PC:** doble clic en `JUGAR_RED.bat` abre dos ventanas, el anfitrión y un invitado conectado a él; en la del anfitrión, aprieta **¡Empezar!**.

## Cómo se juega

El menú principal tiene **Partida rápida** (juega de una con lo último elegido), **Historia**, **Nueva partida**, **En línea**, **Tutorial**, **Ajustes** (volumen general y de la música, y "Pantalla: completa / limpia") y **Salir**. Una partida nueva se arma en pasos:

Los tres pasos usan el mismo panel, del mismo tamaño y en el mismo lugar.

1. **Jugadores:** agrega de 2 a 8, elige su color (hay 12, así que nunca se repiten), marca cada uno como **Persona** o **Bot** y el nivel de cada bot.
2. **La partida** (tres pestañas: Armas, Reglas, Mapa y agua): armas (al menos una, y "Dejar TNT" sola no basta), insectos por jugador (1 a 4), vida base, segundos por turno, mapa, cómo termina la partida (agua que sube, muerte súbita o nada) y si hay TNT escondida en el mapa. En "Mapa y agua" se ve la isla de ejemplo desde arriba.
3. **Sala:** una columna por jugador, todas a la vista. Toca el nombre de un jugador y después los insectos que quiere (se puede repetir). Un insecto elegido se quita tocándolo. Cada persona marca **¡Listo!** con su equipo completo y la Sala pasa sola a la siguiente; los bots ya vienen listos con su equipo al azar. Con todos listos, **¡A la batalla!** muestra los equipos frente a frente antes de jugar.

Después:

4. Cada turno dura 30 segundos (configurable). Puedes moverte, usar tu habilidad y hacer **un** ataque.
5. Después de disparar tienes 3 segundos para esconderte.
6. Todos contra todos: gana el último que quede con insectos. Quién parte se sortea.
7. Al ganar, junto a tu insecto con más vida se iza una bandera de tu color: conquistaste la isla. Un clic muestra el panel final antes.

El número de daño muestra el golpe completo (una bomba de 35 dice "-35" aunque al insecto le quedara 1). Un insecto que queda fuera espera en pie hasta que termina el ataque y recién ahí explota.

Suena música: una en el menú, otra más tranquila en la partida y una de tensión cuando el agua empieza a subir. De fondo se oye el mar.

## El agua sube

Para que las partidas no se alarguen, desde el segundo 600 (minuto 10) el mar sube un bloque cada 60 segundos, al cambiar de turno. Ambos tiempos se cambian en la pantalla de partida. El agua entra solo por donde hay camino: un valle rodeado de cerros sigue seco hasta que el mar pasa su borde más bajo, o hasta que alguien le abre un hueco.

En "Mapa y agua" se elige **cómo termina la partida**, una sola de tres:

- **Sube el agua** (por defecto): lo de arriba, un final lento que va apretando.
- **Muerte súbita**: a la hora elegida todos los insectos vivos quedan con 1 de vida y el agua no sube. Cualquier golpe, caída o veneno los bota: se acaba en pocos turnos.
- **Nada**: se juega hasta que quede un solo equipo.

En la historia, cada misión trae su propia agua.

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
| Correr (2,5 segundos por turno; la barrita celeste bajo la vida es el aliento) | Mantener Shift izquierdo mientras caminas |
| Saltar (1 bloque) | Espacio. Si saltas corriendo, el salto llega casi al doble de lejos |
| Mirar y apuntar | Mouse |
| Elegir arma | **Tab** abre la ventana de armas (clic o tecla para elegir; Tab o Esc la cierra; mantener Tab y soltar también sirve). También 1 a 9, 0 o la rueda del mouse |
| Atacar sin arma | F y clic izquierdo |
| Bazuca y granada | Mantener clic izquierdo para cargar y soltar |
| Metralleta | Un clic (24 balas; fuerte de cerca, de lejos se abre; puedes corregir mientras dispara) |
| Escopeta | Dos clics: son dos tiros por turno |
| Lanzallamas | Un clic: lanza fuego por 3 segundos; mueve el mouse para seguir al blanco |
| Dejar TNT o mina (donde marca el cubo rojo) | Un clic |
| Ataque aéreo | 8; mueve la marca con el mouse o W A S D. Los círculos rojos son lo que daña cada bomba; las flechitas blancas avanzan hacia donde pasa el avión, y el avión chico marca por dónde entra. Rueda: gira 15°. Clic derecho: gira 45°. Clic izquierdo: bombardea |
| Habilidad (una vez por turno, antes de atacar) | Q |
| Ver el mapa completo (rueda para acercar) | M |
| Pasar el turno (o no esperar la retirada) | Enter |
| Ver las últimas jugadas (sin pausar) | H |
| Ver el historial completo | J |
| Mostrar u ocultar la ayuda de controles | F1 (se ve sola en tu primer turno al abrir el juego) |
| Ver solo la isla, sin textos ni recuadros | Mantener F2 |
| Pausa / historial / ajustes / volver al menú | Esc |
| Chat (en línea) | T abre la barra: escribe y Enter, o toca un mensaje rápido; Esc la cierra |
| Jugar otra vez (al terminar) | R o el botón |

## Insectos

La vida es con vida base 100; si la cambias, sube o baja en la misma proporción.

| Insecto | Vida | Habilidad | Cómo se maneja |
|---|---|---|---|
| Libélula | 80 | Vuela 3 segundos | W va hacia donde miras, Espacio sube y Shift baja. No se daña al caer. |
| Saltamontes | 100 | Gran salto (6 de alto, 8 de largo) | Salta hacia donde miras; S lo frena, A y D lo desvían. |
| Hormiga | 100 | Excava un túnel de 2 de alto y hasta 5 bloques (hasta 10 si el cerro es ancho, para salir al otro lado) | Va derecho hacia donde miras; mirando bien abajo, baja. |
| Escarabajo | 125 | Cierra el caparazón (◆) | Recibe la mitad del daño hasta su próximo turno. |
| Termita | 90 | Roe hasta 6 bloques de madera, pasto, tierra o arena | Come lo que tiene al frente (un paso de 2 de alto) hasta topar con algo duro. Cada bloque de madera le devuelve 3 de vida (hasta 15). Frente a piedra no se gasta. |
| Abeja | 70 | Vuelo rasante de 8 bloques | Vuela recto hacia donde miras, sin bajar: cruza agua y huecos. Si choca, se detiene ahí. |
| Araña | 100 | Tela de hasta 10 bloques | Apunta a un bloque (más arriba también) y la tela la sube hasta pararse encima. Sin daño al llegar. Si no apunta a nada, no se gasta. |
| Luciérnaga | 70 | Destello | Los rivales a 8 bloques que la ven quedan encandilados: su próximo turno dura 10 segundos menos (nunca menos de 5). Además, mientras está en juego, marca con un rombo amarillo y un letrero ("TNT" o "MINA") la TNT, también la escondida, y las minas a 10 bloques. Esas marcas las ve solo su dueño, no el rival. |

Se puede elegir el mismo insecto varias veces. Bajo el número de vida aparecen los efectos que tiene cada uno: envenenado, pegado o encandilado.

## Armas

Abajo a la izquierda está la tarjeta del insecto que juega: su retrato, la vida y la habilidad (Q), que se apaga cuando ya la usaste. Abajo al centro se ve el arma elegida; con **Tab** se abre la ventana de armas con los usos que te quedan. Los usos son por jugador y por partida.

Las armas están ordenadas en 5 columnas por tipo, y las teclas **1 a 5** eligen la columna. Si aprietas la misma tecla otra vez, bajas a la siguiente arma de esa columna (las que no te quedan se saltan):

| Tecla | Columna | Armas (de arriba abajo) |
|---|---|---|
| 1 | Disparos | Bazuca, Escopeta, Metralleta, Espina |
| 2 | Lanzables | Granada, Piña, Gota de rocío |
| 3 | Trampas | TNT, Mina, Hormiga kamikaze |
| 4 | De cerca | Sin arma (el ataque de tu insecto), Ramazo, Lanzallamas |
| 5 | Desde el aire | Ataque aéreo |

En una partida nueva, en "La partida" → Armas, el botón **Munición…** abre una ventana para elegir cuántos usos trae cada arma: 1 a 10 o ∞ (sin límite).
- "Todo ∞" deja todas sin límite. Por ejemplo, si enciendes solo el ataque aéreo y le das ∞, sale una partida de puros bombardeos.
- "Como siempre" vuelve a los usos de la tabla.

| Tecla (×2: apretarla dos veces) | Arma | Usos | Qué hace |
|---|---|---|---|
| 1 | Bazuca | sin límite | Llega a unos 20 bloques. Hasta 50 de daño, menos mientras más lejos explote (nada a 3 bloques). Empuja y también te daña. |
| 1 ×3 | Metralleta | sin límite | Llega a 15 bloques. 24 balas de 2 de daño: 48 si entran todas, que de lejos no pasa porque se abren. |
| 3 | Dejar TNT | 3 | Pone un bloque de TNT a 4 bloques o menos; en el aire, cae. No explota hasta que algo la alcance. Hasta 55 de daño (más que la bazuca, porque hay que acercarse y son pocas). |
| 2 | Granada | 4 | Rebota y explota a los 3 segundos. Hasta 45 de daño. |
| 1 ×2 | Escopeta | 4 | Dos tiros por turno, 25 de daño cada uno, hasta 8 bloques. |
| 3 ×2 | Mina | 2 | Se arma al terminar tu turno. Explota cuando cualquiera pasa cerca (tú también). Hasta 45 de daño. |
| 4 ×3 | Lanzallamas | 2 | Chorro de fuego por 3 segundos, hasta 5 bloques. Quema poco a poco: 35 en total a quien quede dentro todo el rato, y lo empuja suave. Los bloques lo detienen. Prende la madera y enciende TNT y minas. |
| 5 | Ataque aéreo | 1 | Un avión suelta 5 bombas en línea. A un mismo insecto le quita a lo más 60. |
| 1 ×4 | Espina | 3 | Un tiro recto y certero hasta 40 bloques: 35 de daño. No explota ni atraviesa: hay que tener al rival a la vista. Contra un bloque, lo triza. |
| 4 ×2 | Ramazo | 2 | Un palo al rival pegado a ti: quita solo 15, pero lo lanza lejos y alto (sirve para botarlo al agua). |
| 2 ×2 | Piña | 2 | Se lanza como la granada y estalla al tercer segundo: 20 de daño, y suelta 5 semillas que caen alrededor y estallan solas (15 cada una). Sirve para sacar a un grupo de su escondite. |
| 2 ×3 | Gota de rocío | 2 | Vuela como el cohete de la bazuca. No quita vida ni rompe nada: empuja fuerte a los que moja (al agua, ojalá) y apaga el fuego. |
| 3 ×3 | Hormiga kamikaze | 2 | Una hormiguita sale de tus pies y camina derecho hacia donde miras. Sube escalones de un bloque y cae por las orillas. Explota (hasta 45) al tocar a un insecto, al chocar con un muro de dos bloques o a los 7 segundos. Si se sale de la isla, se ahoga. |

### Ataque sin arma (tecla 4)

Siempre disponible, con un rival pegado a ti. Los bots que se quedan sin armas a distancia caminan hasta el rival más cercano y le pegan con este ataque; solo pasan el turno si no hay cómo llegar (por ejemplo, con agua al medio).

| Insecto | Ataque | Daño | Efecto |
|---|---|---|---|
| Libélula | Picada | 30 | Alcanza hasta 4 bloques más abajo. |
| Saltamontes | Patada | 15 | Lo lanza lejos: sirve para botarlo al agua. |
| Hormiga | Mordida | 35 | El que más daña. |
| Escarabajo | Cornada | 25 | Lo levanta y lo tira hacia atrás. |
| Termita | Mordisco | 20 | Triza los bloques que tiene alrededor el rival. |
| Abeja | Aguijón | 10 | Lo envenena: pierde 5 al empezar cada uno de sus próximos 3 turnos (otro aguijón vuelve a contar 3, no suma). El veneno puede dejarlo fuera. |
| Araña | Atrapar | 15 | Lo deja pegado en su próximo turno: no camina ni salta, pero puede disparar y usar su habilidad. |
| Luciérnaga | Chispazo | 20 | Prende la madera a 2 bloques del rival. |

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

## Trofeos

En el menú, el botón **Trofeos** muestra cuántos llevas de 32 y abre la lista:
- 24 de partidas (por ejemplo "Mordida de gracia": deja fuera a un rival con la mordida de la hormiga) y 8 de la historia.
- Los ganados salen con su fecha. Los que se juntan de a poco (mapas jugados, insectos con que ganaste, bloques excavados) muestran su avance.
- Los ocultos dicen "???" hasta que los ganas.
- Al ganar uno, sale un aviso a la derecha sin pausar la partida.
- Solo ganan las personas: lo que hace un bot no cuenta. En línea, cada uno gana en su computador.
- Se guardan en este PC. Cuando el juego esté en Steam, serán de tu cuenta de Steam.

## Presentación

Al empezar una partida, la cámara pasa volando sobre la isla y termina detrás del insecto que parte. Mientras, un panel muestra el mapa y los jugadores en el orden de los turnos:
- **J1** es el que parte; después juegan J2, J3… y se vuelve a J1.
- Dice si cada uno es **Persona** o **Bot** (con su nivel) y con qué insectos juega.
- Dura unos 6 segundos. En una partida en este computador, cualquier tecla o clic la salta. En línea no se salta, para que todos partan a la vez.
- No sale en el tutorial ni en la historia.

## Marcador

Arriba a la derecha: cada jugador con un tramo por insecto (lo lleno es su vida, la cruz es que quedó fuera) y su vida total, además del tiempo de partida y lo que falta para que suba el agua.
- Los jugadores van en el **orden de los turnos**, con **J1, J2, J3…**; la fila del que juega está marcada.
- Los bots dicen **bot** al lado del nombre.

## Historial

Arriba a la izquierda aparecen avisos cortos con íconos, solo de lo importante: daño (quién, con qué, a quién y cuánto), insectos fuera (en rojo), estallidos de TNT y minas, y subidas del agua. Se ven a lo más 4 y se borran solos a los 6 segundos.

Con **H** quedan fijas ahí mismo las últimas 5 jugadas, medio transparentes, sin pausar el juego (H otra vez las oculta). Con **J** se abre el historial completo (la partida queda en pausa); también está en la pausa y al terminar. Ahí:
- Todo va agrupado por turno, con una barra del color del jugador.
- Arriba hay un resumen por jugador: daño hecho, daño recibido y bajas.
- Los botones filtran: Todo, Daño, Bajas o lo de un jugador.
- La pestaña **Estadísticas** tiene una tabla por jugador (daño hecho y recibido, bajas, mejor golpe, insectos en pie) y gráficos: daño a rivales por jugador, daño por arma y la vida de cada jugador turno a turno (pasa el mouse para ver los números de un turno). Al terminar la partida, el botón **Estadísticas** abre directo esa pestaña.

## Radar

Muestra solo a los que están cerca, más o menos a distancia de tiro. Un círculo es un insecto a tu altura; un triángulo indica que está más arriba o más abajo. El que juega tiene un anillo blanco, y "arriba" en el radar es hacia donde miras. Para ver a todos, usa M.

## Para cambiar números

Vida, daños, alcances y tiempos están en `scripts/config.gd`.

## Pendiente para otra versión

- **Juego en línea** (borrador en `openspec/changes/juego-en-linea`):
  - **Configuración:** el anfitrión fija las reglas, se vota el mapa y un bot reemplaza a quien se desconecta.
  - **Portabilidad:** exportar a `.exe` para que no haga falta Godot; Mac, navegador o celular piden cambios propios (firma, modo de dibujo, controles táctiles).
  - **Salas en línea con nombre o código y clave** para invitar gente. Hace falta un servicio en internet (Steam, Epic, Nakama u otro) que el dueño debe elegir.
- Velocidad del mouse, viento y dibujos definitivos.
