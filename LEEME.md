# Insect Ops

Insectos de 2 a 8 jugadores se enfrentan por turnos en una isla de cubos que se puede destruir.

Para jugar sin instalar nada, baja `InsectOps-X.Y.Z-windows.zip` de la página de **Releases** del repositorio (o desde itch.io) y abre `InsectOps.exe`.

Para usar los atajos `.bat` de abajo hace falta **Godot 4.7.2** en Windows. Se instala una vez, desde una terminal: `winget install GodotEngine.GodotEngine --version 4.7.2`.

- **Jugar:** doble clic en `JUGAR.bat`.
- **Modo historia:** en el menú, **Historia**. "La Gran Colonia": misiones con objetivos y hasta 3 estrellas cada una. Son 6 capítulos (uno por mapa) con 18 misiones y dos jefes; cada 3 estrellas ganas una muda (+10 de vida para un insecto, solo en la historia; hasta 3 por insecto). Toca una misión para ver su detalle (objetivo, con qué insectos y armas se juega, y qué pide cada estrella) y empiézala con el botón amarillo **Iniciar misión**. Cada misión dice con qué insectos se juega; los 8 se van sumando a tu equipo a lo largo de la historia. El botón **Mudas: +vida** explica qué son las mudas y deja darlas. El progreso queda guardado.
- **Aprender a jugar:** en el menú, **Tutorial**. Practicas con tus 8 insectos contra muñecos que no atacan; a la izquierda hay una lista de cosas por probar que se marcan solas, en el orden que las hagas (la flecha sugiere la siguiente). Pasar el turno cuenta solo si aprietas Enter. Al completar todo, la partida queda en pausa hasta que eliges Seguir practicando o Volver al menú.
- **Correr las pruebas automáticas:** doble clic en `PROBAR.bat` (demora unos minutos).
- **Mirar el mapa grande:** doble clic en `VER_MAPA.bat`.
- **Mirar una partida de puros bots:** doble clic en `VER_BOTS.bat`.
- **Jugar en línea con un amigo (en prueba):** botón **En línea** del menú.
  - Escribe **Tu nombre** (se guarda).
  - Uno aprieta **Crear partida**; los demás (hasta 5, 6 en total) escriben su dirección en **Unirse** (puerto 24680 si no se escribe otro).
  - Todos ven **las mismas pantallas de Nueva partida**. El anfitrión pasa de un paso al siguiente; los demás miran y tocan solo lo suyo (y pueden **Salir**):
    1. **¿Quiénes juegan?** Cada persona que se conecta aparece sola con su nombre. El anfitrión agrega o quita bots y elige su nivel; cada uno elige su color.
    2. **Reglas de la partida:** armas y munición, insectos, vida, segundos, cómo termina y TNT escondida. Las pone el anfitrión; los demás las ven.
    3. **Voten el mapa:** todos votan (los bots también); gana el más votado y, si empatan, uno de ellos al azar. Se ve un punto del color de cada uno que votó.
    4. **Elijan sus insectos:** cada uno arma su columna y marca **¡Listo!**.
    5. **¡A la batalla!:** todos ven los equipos y el anfitrión aprieta **¡Jugar!**.
  - **En la misma casa:** la dirección que sale arriba en "¿Quiénes juegan?" del que creó la partida (por ejemplo `192.168.3.5`).
  - **En casas distintas, sin tocar el router:** quien crea la partida instala [playit.gg](https://playit.gg), crea un túnel **UDP** hacia el puerto local **24680** y le pasa a su amigo la dirección que le da playit (algo como `nombre.ply.gg:12345`). El amigo solo necesita el juego.
  - Las reglas parten como las de la última partida que armó el anfitrión **desde que abrió el juego**; si no armó ninguna, las de siempre.
  - Si alguien se desconecta en plena partida, un bot sigue con su equipo. Todavía no se puede volver a entrar.
  - **Chat:** en la Sala y en la partida, **T** abre la barra. Escribe y aprieta Enter (o Enviar), o toca uno de los 6 mensajes rápidos ("¡Buena!", "Jajaja"…). Los mensajes se borran solos a los 10 segundos. Para hablar con voz, usen Discord o una llamada.
- **Probar el juego en red en un solo PC:** doble clic en `JUGAR_RED.bat` abre dos ventanas, el anfitrión y un invitado conectado a él; en la del anfitrión, sigue los pasos hasta **¡Jugar!**. `JUGAR_RED.bat anfitrion` abre solo el anfitrión, y `JUGAR_RED.bat <dirección>` se une a esa dirección.

## Cómo se juega

El menú principal tiene **Partida rápida** (juega de una con lo último elegido desde que abriste el juego; al abrirlo, 1 persona contra 1 bot con 3 insectos en Colinas), **Historia**, **Nueva partida**, **En línea** y **Tutorial**. Abajo están **Trofeos**, **Ajustes** (volumen de Sonido y de Música, "Pantalla: completa / limpia", "Temblor de cámara: sí / no", "Estilo: jardín / clásico" y "Abrir carpeta de registros"), **Salir** y la versión del juego. Una partida nueva se arma en tres pasos:

Los tres pasos usan el mismo panel, con la isla de fondo. Si lo de adentro no cabe, el panel sube para que siempre se vean los botones de abajo.

1. **¿Quiénes juegan?:** agrega de 2 a 8 (el que agregas parte como Bot Normal), elige su color (hay 12, así que nunca se repiten), marca cada uno como **Persona** o **Bot** y el nivel de cada bot (Fácil, Normal o Difícil).
2. **Reglas de la partida** (tres pestañas):
   - **Armas:** cuáles se usan (al menos una) y, con **Munición…**, cuántos usos trae cada una.
   - **Reglas:** insectos por jugador (1 a 4), vida base (50 a 200, de a 25) y segundos por turno (15 a 60, de a 5). Abajo dice cuántos insectos hay y el tamaño del mapa.
   - **Mapa y agua:** mapa (con la isla de ejemplo vista desde arriba), cómo termina la partida (agua que sube, muerte súbita o nada) y si hay TNT escondida en el mapa.
3. **Elijan sus insectos:** una columna por jugador, todas a la vista. Toca el nombre de un jugador y después los insectos que quiere (se puede repetir). Un insecto elegido se quita tocándolo. Cada persona marca **¡Listo!** con su equipo completo y la Sala pasa sola a la siguiente; los bots ya vienen listos con su equipo al azar. Con todos listos, **¡A la batalla!** muestra los equipos frente a frente, y **¡Jugar!** empieza. Si todos son bots, este paso se salta: el botón del paso 2 dice **Ver equipos** y va directo a "¡A la batalla!".

Después:

4. Cada turno dura 30 segundos (configurable). Puedes moverte, usar tu habilidad y hacer **un** ataque.
5. Después de disparar tienes 3 segundos para esconderte.
6. Todos contra todos: gana el último que quede con insectos (si los últimos caen a la vez, es empate). Quién parte se sortea.
7. Al ganar, junto a tu insecto con más vida se iza una bandera de tu color: conquistaste la isla. Un clic muestra el panel final antes.

El número de daño muestra el golpe completo (una explosión de 35 dice "-35" aunque al insecto le quedara 1). Un insecto que queda fuera espera en pie hasta que termina el ataque y recién ahí explota.

Suena música hecha por el juego: una en el menú y en la partida una según la isla (Llanura y Colinas comparten la suya; Valles tiene una alegre; Ruinas y Pueblo, una de misterio; Nevado, una de campanitas). Cuando empieza a subir el agua o llega la muerte súbita, cambia a una de tensión, y al ganar suena una fanfarria. De fondo se oye el mar.

## El agua sube

Para que las partidas no se alarguen, el mar empieza a subir un bloque cada 60 segundos. Cuándo empieza es **automático** por defecto: a un 40 % de lo que suele durar una partida así (se calcula con los jugadores, los insectos y la vida; con 3 insectos de 100: 1 contra 1 a los 1:30, 4 jugadores a los 3:00, 6 a los 5:00). Sube siempre al cambiar de turno (nunca a mitad del tuyo) y como mucho un bloque por cambio: si el turno dura más que "cada cuánto", sube un bloque por turno y la cuenta vuelve a partir desde que subió. Ambos tiempos se cambian en "Mapa y agua": desde cuándo (automático, o de 30 segundos a 15 minutos) y cada cuánto (10 a 90 segundos). El agua entra solo por donde hay camino: un valle rodeado de cerros sigue seco hasta que el mar pasa su borde más bajo, o hasta que alguien le abre un hueco.

**Se ve venir**, como la zona de un battle royale:
- Encima del mapa chico hay un **medidor del agua**: en qué nivel va, una barra que se llena hasta la próxima subida y cuánto falta («sube en 0:42»).
- En el mapa chico, la tierra que se va a inundar en la próxima subida sale **a rayas celestes**, tenue siempre y más fuerte cuando se acerca.
- Cuando el agua va a subir al terminar el turno que se juega, la barra se pone naranja y late, sale el aviso «¡El agua sube al terminar este turno! Sal de lo celeste» y sobre la isla aparece una **lámina celeste que late** justo donde va a llegar el agua (desde 30 segundos antes ya se ve suave). En el mapa completo (M) esa lámina se ve siempre.
- El agua sube despacio (un bloque en unos 2,5 segundos), no de golpe.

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

Al empezar, nadie parte a menos de 7 bloques del agua (en una isla muy llena ese margen se achica, para que quepan todos). Los insectos se reparten lo más separados posible, pero no todos: uno de cada 4 parte cerca de otro (a 2,5–4,5 bloques), así a veces un ataque aéreo o una granada alcanza a dos desde el primer turno (con 6 insectos, una pareja; con 12, tres).

El mapa crece con la cantidad de insectos: de 48 bloques de lado (hasta 6) a 112 (con 32).

## Controles

Haz un clic dentro de la ventana para que tome el mouse.

| Acción | Control |
|---|---|
| Caminar | W A S D |
| Correr (2,5 segundos por turno; la barrita celeste bajo la vida es el aliento, y también sale en la ficha de abajo a la izquierda) | Mantener Shift izquierdo mientras caminas |
| Saltar (1 bloque) | Espacio. Si saltas corriendo, el salto llega casi al doble de lejos. Un escalón de 1 bloque se sube caminando, sin saltar |
| Mirar y apuntar | Mouse |
| Elegir arma | **1 a 5** eligen una columna de armas; la misma tecla otra vez baja a la siguiente (ver "Armas"). **Tab** abre la ventana de armas: clic o tecla para elegir, Tab o Esc la cierra; mantener Tab y soltar sobre un arma también sirve |
| Atacar sin arma | 4 y clic izquierdo |
| Bazuca y granada | Mantener clic izquierdo para cargar y soltar |
| Metralleta | Un clic (24 balas; fuerte de cerca, de lejos se abre; puedes corregir mientras dispara) |
| Lanzallamas | Un clic: lanza fuego por 3 segundos; mueve el mouse para seguir al blanco y camina para acercarte |
| Dejar una mina (donde marca el cubo rojo) | Un clic |
| Ataque aéreo | 5; mueve la marca con el mouse o W A S D. Los círculos rojos son lo que daña cada bomba; las flechitas blancas avanzan hacia donde pasa el abejorro, y el abejorro chico marca por dónde entra. Rueda: gira 15°. Clic derecho: gira 45°. Clic izquierdo: bombardea |
| Habilidad (una vez por turno: antes de atacar o en los segundos para esconderse) | Q |
| Ver el mapa completo (rueda para acercar; mouse o W A S D giran la vista). Sobre el insecto que manejas rebota un triángulo verde | M |
| Pasar el turno (o no esperar la retirada) | Enter |
| Ver las últimas jugadas (sin pausar) | H |
| Ver el historial completo | J |
| Mostrar u ocultar la ayuda de controles | F1 (se ve sola en tu primer turno al abrir el juego, menos en el tutorial y la historia) |
| Ver solo la isla, sin textos ni recuadros | Mantener F2 |
| Pausa / historial / ajustes / volver al menú | Esc |
| Chat (en línea) | T abre la barra: escribe y Enter, o toca un mensaje rápido; Esc la cierra |
| Jugar otra vez (al terminar) | R o el botón. En la historia repite la misión; en línea todavía no se puede |

## Insectos

La vida es con vida base 100; si la cambias, sube o baja en la misma proporción.

| Insecto | Vida | Habilidad | Cómo se maneja |
|---|---|---|---|
| Libélula | 80 | Vuela 3 segundos | W va hacia donde miras, Espacio sube y Shift baja. No se daña al caer. Si pica (su ataque sin arma) mientras vuela, deja de volar. |
| Saltamontes | 100 | Gran salto (6 de alto, 8 de largo) | Salta hacia donde miras; S lo frena, A y D lo desvían. Al aterrizar del gran salto no se daña. |
| Hormiga | 100 | Fuerza de hormiga: todo el daño que hace en ese turno pega el doble | Úsala antes de atacar. El caparazón del Escarabajo igual lo baja a la mitad. |
| Escarabajo | 125 | Cierra el caparazón (◆) | Recibe la mitad del daño hasta su próximo turno. |
| Termita | 90 | Roe hasta 6 bloques de madera, pasto, tierra o arena | Come lo que tiene al frente (un paso de 2 de alto) hasta topar con algo duro. Cada bloque de madera le devuelve 3 de vida (hasta 15). Solo roe parada en el suelo. Frente a algo duro (piedra, hielo, metal…) no se gasta. |
| Abeja | 70 | Vuelo rasante de 8 bloques | Vuela recto hacia donde miras, sin bajar: cruza agua y huecos. Si choca, se detiene ahí. |
| Araña | 100 | Tela de hasta 10 bloques | Apunta a un bloque (más arriba también) y la tela la sube hasta pararse encima; trepa a lo más 4 bloques sobre el que tocó, y si arriba no cabe queda al lado (y puede caer). Sin daño al llegar. Si no apunta a nada, no se gasta. |
| Luciérnaga | 70 | Destello | Los rivales a 8 bloques que la ven quedan encandilados: su próximo turno dura 10 segundos menos (nunca menos de 5). Se gasta aunque no encandile a nadie. Además, mientras está en juego, marca con un rombo amarillo y un letrero ("TNT" o "MINA") la TNT, también la escondida, y las minas a 10 bloques. Esas marcas las ve solo su dueño, no el rival. |

La habilidad se usa una vez por turno: antes de atacar o en los segundos para esconderse después del ataque (sirve para escapar más lejos o protegerse). La fuerza de hormiga solo antes de atacar, porque es para el ataque. Se puede elegir el mismo insecto varias veces. Bajo el número de vida aparecen los efectos que tiene cada uno: envenenado, pegado o encandilado.

## Armas

Son 10 para elegir. La Escopeta, la Espina y Dejar TNT ya no se eligen (se pisaban con otras); la TNT sigue escondida en el mapa y estalla igual.

Abajo a la izquierda está la tarjeta del insecto que juega: su retrato, la vida y la habilidad (Q), que se apaga cuando ya la usaste. Abajo al centro se ve el arma elegida; con **Tab** se abre la ventana de armas con los usos que te quedan. Los usos son por jugador y por partida.

Las armas están ordenadas en 5 columnas por tipo, y las teclas **1 a 5** eligen la columna. Si aprietas la misma tecla otra vez, bajas a la siguiente arma de esa columna (las que no te quedan se saltan):

| Tecla | Columna | Armas (de arriba abajo) |
|---|---|---|
| 1 | Disparos | Bazuca, Metralleta |
| 2 | Lanzables | Granada, Piña, Gota de rocío |
| 3 | Trampas | Mina, Hormiga kamikaze |
| 4 | De cerca | Sin arma (el ataque de tu insecto), Ramazo, Lanzallamas |
| 5 | Desde el aire | Ataque aéreo |

En una partida nueva, en "Reglas de la partida" → Armas, el botón **Munición…** abre una ventana para elegir cuántos usos trae cada arma: 1, 2, 3, 4, 5, 6, 8, 10 o ∞ (sin límite).
- "Todo ∞" deja todas sin límite. Por ejemplo, si enciendes solo el ataque aéreo y le das ∞, sale una partida de puros bombardeos.
- "Como siempre" vuelve a los usos de la tabla.

| Tecla (×2: apretarla dos veces) | Arma | Usos | Qué hace |
|---|---|---|---|
| 1 | Bazuca | sin límite | Llega a unos 20 bloques. Hasta 50 de daño, menos mientras más lejos explote (nada a 3 bloques). Empuja y también te daña. |
| 1 ×2 | Metralleta | sin límite | Llega a 15 bloques. 24 balas de 2 de daño: 48 si entran todas, que de lejos no pasa porque se abren. |
| 2 | Granada | 4 | Rebota y explota a los 3 segundos. Hasta 45 de daño. En la goma rebota casi el doble. |
| 3 | Mina | 2 | Se arma 2 segundos después de dejarla, mientras la cámara la mira (ya te puedes ir alejando); si hay alguien encima salta ahí mismo, y recién después vienen tus 3 segundos para escapar. Armada, explota cuando cualquiera pasa a 1,4 bloques o menos (tú también, una vez que te alejaste). Hasta 45 de daño. Una explosión o el fuego la hacen estallar aunque no esté armada; si le quitan el suelo cae, y en el agua se pierde. |
| 4 ×3 | Lanzallamas | 2 | Chorro de fuego por 3 segundos, hasta 5 bloques. Quema poco a poco: 35 en total a quien quede dentro todo el rato, y lo empuja suave. Los bloques lo detienen. Prende la madera y enciende TNT y minas. |
| 5 | Ataque aéreo | 1 | Un abejorro grande pasa volando y lanza 5 abejas kamikaze en línea, de hasta 35 cada una. A un mismo insecto le quita a lo más 60. |
| 4 ×2 | Ramazo | ∞ | Un palo al rival pegado a ti: quita solo 15, pero lo lanza un poco más que la bazuca (sirve para botarlo al agua si está cerca de la orilla). |
| 2 ×2 | Piña | 2 | Se lanza como la granada y estalla al tercer segundo: 20 de daño, y suelta 5 semillas que caen alrededor y estallan solas (15 cada una). Sirve para sacar a un grupo de su escondite. |
| 2 ×3 | Gota de rocío | 2 | Vuela como el cohete de la bazuca. No quita vida ni rompe nada: empuja fuerte a los que moja (al agua, ojalá), apaga el fuego y deja **mojados** a los que alcanza: en su próximo turno no tienen Q ni estamina para correr. |
| 3 ×2 | Hormiga kamikaze | 2 | Una hormiguita sale de tus pies y camina derecho hacia donde miras. Sube escalones de un bloque y cae por las orillas. Explota (hasta 45) al tocar a un insecto (tú también, si se te devuelve), al chocar con un muro de dos bloques o a los 7 segundos. Si se sale de la isla, se ahoga. |

### Ataque sin arma (tecla 4)

Siempre disponible, con un rival pegado a ti. Los bots que se quedan sin armas a distancia, si pueden, dejan una mina junto a un rival; si no, caminan hasta un rival (eligen por cercanía y por la vida que le queda) y le pegan con este ataque; solo pasan el turno si no hay cómo llegar (por ejemplo, con agua al medio).

| Insecto | Ataque | Daño | Efecto |
|---|---|---|---|
| Libélula | Picada | 30 | Alcanza hasta 4 bloques más abajo. |
| Saltamontes | Patada | 15 | Lo lanza lejos: sirve para botarlo al agua. |
| Hormiga | Mordida | 35 | El que más daña. |
| Escarabajo | Cornada | 25 | Lo levanta y lo tira hacia atrás. |
| Termita | Mordisco | 20 | Golpea los bloques alrededor del rival (como 3 balas): rompe arena, hielo, tierra y pasto, y triza lo demás. |
| Abeja | Aguijón | 10 | Lo envenena: pierde 5 al empezar cada uno de sus próximos 3 turnos (otro aguijón vuelve a contar 3, no suma). El veneno puede dejarlo fuera. |
| Araña | Atrapar | 15 | Lo deja pegado en su próximo turno: no camina ni salta, pero puede disparar y usar su habilidad. |
| Luciérnaga | Chispazo | 20 | Prende la madera a 2 bloques del rival. |

## Terreno

- **Al quedar fuera en tierra,** el insecto termina de volar y caer, explota y quita hasta 25 a los de al lado. El que se ahoga no explota.
- **TNT:** escondida en el terreno (si está encendida "TNT escondida"); ya no es un arma para elegir. Si la alcanza una bala, una explosión o el fuego, estalla (hasta 55 de daño) y puede hacer estallar otras. En cadena explotan de a una y cada una pega más que la anterior: la segunda 20 % más, la tercera 40 % más, y así hasta el doble; también alcanzan más lejos y abren más hoyo. Lanza a los insectos por el aire, y en cadena los empujones se suman.
- **Caídas:** más de 3 bloques quitan 10 por cada bloque extra.
- **Agua:** el que cae, o al que alcanza, queda fuera.

La bala es la unidad de daño a los bloques. Un bazucazo vale 25 balas en el centro (una TNT, 27, y más en cadena), menos mientras más lejos; los golpes se suman de un ataque a otro hasta romper el bloque; lo que no se rompe queda trizado. No hay bloques indestructibles.

| Material | Balas para romperlo | Bloques que rompe un bazucazo en suelo plano (más o menos, según dónde pegue) | Daño que deja pasar |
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
- **Metal:** hacen falta 20 balas en total: lo rompe un bazucazo directo, una TNT de cadena muy cerca o varios golpes sumados (por ejemplo, dos bazucazos que no le dan de lleno).

### Fuego

- Solo se quema la **madera**.
- Se prende cuando una explosión la alcanza **sin llegar a romperla**, con el lanzallamas o con el Chispazo de la luciérnaga. La escopeta y la espina también, porque al pegar en un bloque estallan un poco. La metralleta no.
- La madera que toca el agua no se prende.
- En cada cambio de turno el fuego pasa a la madera pegada y lo que ardía desaparece.
- Quita 10 de vida a quien esté pegado a un bloque que arde, y enciende la TNT que toque.

## Trofeos

En el menú, el botón **Trofeos** muestra cuántos llevas de 32 y abre la lista:
- 24 de partidas (por ejemplo "Mordida de gracia": deja fuera a un rival con la mordida de la hormiga) y 8 de la historia.
- Los ganados salen con su fecha. Los que se juntan de a poco (mapas jugados, insectos con que ganaste, daño con la fuerza de hormiga) muestran su avance.
- Los ocultos dicen "???" hasta que los ganas.
- Al ganar uno, sale un aviso a la derecha sin pausar la partida.
- Solo ganan las personas: lo que hace un bot no cuenta. En el tutorial no se ganan trofeos de partida. En línea, cada uno gana en su computador.
- Se guardan en este PC. Cuando el juego esté en Steam, serán de tu cuenta de Steam.

## Estilo de dibujo

En **Ajustes → Estilo** se elige cómo se ve el juego. Solo cambia el dibujo: las reglas, los choques y lo que rompe cada arma son los mismos, y en línea cada uno puede usar el suyo.
- **Jardín** (el que viene): el patio visto por un insecto. La tierra, el pasto y la arena son lomas suaves con pasto que se mece y se agacha donde hay un insecto; hay tréboles, piedritas, hojas, hongos y dientes de león de adorno (no tapan tiros). Lo que no es tierra (tablas, metal, TNT, goma, concreto y la tierra que queda colgando sobre una cueva) se ve bloque a bloque; el hielo del Nevado es parte de la loma, redondeado: **lo que ves es lo que te tapa**. Los insectos son redondeados, con un borde oscuro, y se apoyan en la loma. La TNT es un racimo de bayas rojas. El cielo es azul con nubes que avanzan despacio y un sol tibio, y en el agua de afuera aparece algo de vez en cuando: un pez que salta, una hoja que pasa flotando, un zapatero de agua, unas gotas o un pato enorme a lo lejos (solo es dibujo). Al ganar, el mástil es un tallo, la bandera es de tela con la cara de un insecto y caen pétalos. Los íconos de armas, avisos, menús y trofeos son dibujos suaves en el mismo estilo; el mapa chico de la esquina también se ve suave.
- **Clásico**: todo de bloques pixelados, como antes.

El cambio se ve en el menú al cerrar Ajustes y desde la próxima partida.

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
- La primera pestaña es **Lo que pasó**. La pestaña **Estadísticas** tiene una tabla por jugador (daño hecho y recibido, bajas, mejor golpe, insectos en pie) y gráficos: daño a rivales por jugador, daño por arma y la vida de cada jugador turno a turno (pasa el mouse para ver los números de un turno). Al terminar la partida, el botón **Estadísticas** abre directo esa pestaña.

## Radar

Muestra solo a los que están cerca, más o menos a distancia de tiro. Un círculo es un insecto a tu altura; un triángulo indica que está más arriba o más abajo. El que juega tiene un anillo blanco, y "arriba" en el radar es hacia donde miras. Para ver a todos, usa M.

## Para cambiar números

Vida, daños, alcances y tiempos están en `scripts/config.gd`.

## Pendiente para otra versión

- **Juego en línea:**
  - volver a entrar a una partida después de desconectarse;
  - jugar otra vez sin volver a la Sala;
  - salas en línea con nombre o código y clave, para invitar gente. Hace falta un servicio en internet (Steam, Epic, Nakama u otro) que el dueño debe elegir.
- **Bots:** que usen la Gota de rocío.
- **Otros:** velocidad del mouse configurable, viento, y dibujos y sonidos definitivos. Mac, navegador o celular piden cambios propios (firma, modo de dibujo, controles táctiles).
