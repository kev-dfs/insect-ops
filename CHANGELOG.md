# Cambios

Todo lo que cambia entre versiones de Insect Ops. Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y numeración `MAYOR.MENOR.PARCHE` (ver la sección "Versiones" del [README](README.md#12-versiones)).

## [Sin publicar]

## [0.16.0] - 2026-12-17

### Agregado
- **Triángulo sobre el que manejas:** en el mapa completo (M), un triángulo verde invertido rebota sobre tu insecto, como en los juegos de fútbol, para encontrarlo de una mirada (antes solo había un ▼ chico junto a su vida).

### Cambiado
- **El agua sube según la partida:** la opción por defecto ahora es «Automático»: el agua empieza a un 40 % de lo que suele durar una partida con esos jugadores, insectos y vida (1 contra 1: 1:30; 4 jugadores: 3:00; 6: 5:00). Antes empezaba a los 10 minutos y en partidas chicas nunca llegaba. Con muerte súbita, el automático la pone cerca del final. Medido con 24 partidas enteras de bots.
- **No tan repartidos:** al empezar, uno de cada 4 insectos parte cerca de otro (a 2,5–4,5 bloques), así a veces un ataque aéreo o una granada alcanza a dos desde el primer turno. Los demás se siguen repartiendo lo más separados posible.
- **Retratos suaves:** las fotos de los insectos al elegirlos y en la ficha del turno ya no tienen bordes en escalera.

## [0.15.1] - 2026-12-16

### Cambiado
- **Logo en el menú:** la cara del insecto (la de la bandera) junto al nombre, y los íconos de Historia, Nueva partida, En línea y Tutorial más grandes.
- **Efectos del jardín sin cubos:** la llama del lanzallamas, la tierra que salta, el polvo y el humo son bolitas suaves en el estilo jardín (en el de cubos siguen siendo cubos).
- **Pétalos del final:** más chicos y planos, y caen alrededor de la bandera en vez de volar por todo el cielo.
- **Trofeos al día:** «Fuegos artificiales» ahora se gana al dejar fuera a un rival con una TNT escondida (ya no se puede dejar TNT, así que 3 en cadena casi nunca pasaba); «Caparazón de acero» mide el golpe entero, antes de que el caparazón lo rebaje a la mitad; «Lluvia de fierro» pasa a llamarse «Lluvia de abejas», por el abejorro.

### Arreglado
- **Golpes sin tirones:** cada golpe que quitaba vida (con cualquier arma) frenaba la imagen un instante, porque el rojo del insecto herido obligaba a rearmar sus materiales. Ahora ningún arma ni habilidad da tirones; el primer número de daño también se prepara al empezar.
- **Ataque aéreo sin lag:** congela el juego una sola vez y no en cada golpe de sus 5 bombas (eso era lo que se sentía como lag). Además, el abejorro se prepara al empezar la partida (antes daba un tirón la primera vez), la zona celeste del agua se calcula 5 veces más rápido después de cada explosión, las lomas rotas se dibujan de a poco y los destellos y números de daño ya no se arman de cero cada vez.
- **Reglas de la partida, «Mapa y agua»:** al cambiar «Cómo termina» la página ya no cambia de tamaño ni se mueve; solo aparecen o se van las filas del agua o de la muerte súbita.
- Apretar Esc durante la presentación de la partida la salta y abre la pausa de una vez (antes solo la saltaba y había que apretar otra vez).

## [0.15.0] - 2026-12-16

### Agregado
- **El agua se ve venir:** medidor sobre el mapa chico (nivel, barra hasta la próxima subida y cuánto falta), la tierra que se inundará marcada a rayas celestes en el mapa chico y, cuando sube al terminar este turno, una lámina celeste que late sobre la isla justo donde llegará el agua, más un aviso. En el mapa completo (M) la zona se ve siempre. El agua sube más despacio, sin golpe.

### Cambiado
- **Habilidad al esconderse:** la Q también se puede usar en los segundos para esconderse después de atacar (si no la usaste antes): volar, gran salto, vuelo rasante, roer, tela, caparazón o destello para escapar o protegerte. Sigue siendo una por turno. La fuerza de hormiga no, porque solo sirve para el ataque.

### Arreglado
- **Tutorial:** las tareas se marcan en el orden que las hagas (antes, si pegabas un bazucazo antes de caminar, no contaba). Mirar el mapa con M ya no marca «Termina tu turno» ni «Prueba 4 insectos»: pasar el turno cuenta solo con Enter. Al terminar, la partida queda en pausa y el reloj no sigue; el aviso del mouse ya no se pone encima del panel final.

### Agregado
- **Cielo del jardín:** azul con nubes esponjosas que avanzan despacio, un sol tibio con su halo y el horizonte entibiado de su lado. Antes era un fondo beige plano.
- **Vida en el mar (jardín):** de vez en cuando, alrededor de la isla, salta un pez (con su chapoteo), pasa flotando una hoja, patina un zapatero de agua dejando anillos, caen unas gotas o cruza un pato enorme a lo lejos. Solo es dibujo: no cambia nada del juego.

### Cambiado
- **10 armas para elegir:** la Escopeta, la Espina y Dejar TNT ya no se eligen (se pisaban con otras). La TNT sigue escondida en el mapa y estalla igual. En la historia, la Metralleta llega en la misión 2-3 en vez de la Escopeta, y las misiones que traían TNT o escopeta usan las demás.
- **Un solo estilo:** los íconos (armas, avisos, menús, trofeos, caras sobre los insectos) son dibujos suaves con borde oscuro y colores del jardín, en vez de pixelados. En el jardín la TNT es un racimo de bayas rojas, la bandera del ganador es de tela con la cara de un insecto sobre un tallo y caen pétalos en vez de papelitos de cubo, y el mapa chico se ve suave.
- El retrato de la ficha del insecto se saca al triple de tamaño y se achica: ya no se ve pixelado.
- **Mina en orden:** se arma 2 segundos después de dejarla, con la cámara mirándola y una cuenta ("La mina se arma en 2…"). Si hay un rival encima, salta ahí mismo y lo ves; recién después parten tus 3 segundos para escapar. Antes se armaba al cambiar de turno y explotaba cuando la cámara ya estaba en el siguiente. Mientras se arma te puedes ir alejando; no salta contigo encima hasta que te alejas, pero su explosión sí te alcanza si estás cerca.
- **Agua más pareja:** sigue subiendo solo al cambiar de turno, pero como mucho un bloque por cambio; la cuenta ("cada X segundos") parte desde que subió. Antes, con turnos más largos que X, se ponía al día y subía varios bloques de golpe.
- **Escopeta:** si el primer tiro deja fuera al último rival, la partida termina ahí; ya no hay que disparar el segundo.
- **Zumbido del abejorro:** el ataque aéreo suena a abejorro (un zumbido grave que tiembla, se acerca y se aleja) y cada abeja kamikaze, a un zumbido chico y agudo al bajar.

## [0.14.1] - 2026-12-16

### Cambiado
- **Ataque aéreo con un abejorro:** ya no pasa un avión. Un abejorro grande, a rayas y con una franja del color de tu equipo, cruza aleteando con su zumbido y lanza 5 abejas kamikaze que bajan en picada y revientan al llegar. Es redondo en el estilo jardín y de bloques en el de cubos, y el ícono también es un abejorro. Daño y alcance, iguales.
- **En línea = Nueva partida:** el juego en línea usa las mismas pantallas que el local, con los mismos pasos: ¿Quiénes juegan? (cada persona que se conecta aparece sola como una tarjeta, con su nombre; el anfitrión agrega bots con su nivel y cada uno elige su color), Reglas de la partida (las del local completas: armas, munición, vida, segundos, cómo termina, TNT), **Voten el mapa** (paso nuevo, solo en línea), Elijan sus insectos (cada uno su columna) y ¡A la batalla!. El anfitrión lleva los pasos; los demás ven todo y tocan solo lo suyo. Reemplaza a la Sala en línea.
- **Hormiga:** su Q ya no excava túneles (traían insectos enterrados y la loma rota). Ahora es **Fuerza de hormiga**: todo el daño que hace en ese turno pega el doble. El trofeo "Topo con diploma" pasa a ser "Hormiga forzuda": 300 de daño con la fuerza.
- **Mapas sin rocas sueltas:** Llanura, Colinas, Valles y Nevado ya no tienen las piedras cuadradas (se veían como cubos en el jardín y dejaban insectos flotando). Ruinas y Pueblo siguen con sus búnkeres y casas.
- **Nevado en el jardín:** los manchones de hielo son parte de la loma (celestes), ya no cubos.
- **Ramazo** más suave: lanza un poco más que la bazuca (antes botaba a todos al agua de un golpe) y ya no se gasta: se puede usar siempre (antes 2 por partida).
- **Al abrir el juego** la música del menú parte antes (se arma primero, antes que las olas y la fanfarria) y ya no hay tirones: las islas de ejemplo de los otros mapas se arman de a poco después de unos segundos, o al entrar a Nueva partida.
- **Modo ventana:** al salir de la ventana del juego (Alt+Tab o clic en otra) se suelta el mouse y se cancela el disparo que se estaba cargando. Al volver sale un aviso amarillo, y el primer clic solo toma el mouse: no dispara la bazuca sin querer.
- Estilo jardín: las armas ya no son cajas. Cada una es algo del jardín: la bazuca es una caña de bambú que dispara bellotas, la granada una bellota, la metralleta una vaina de arvejas, la TNT un racimo de bayas, la escopeta dos cañas, la mina un hongo rojo (sus pintas parpadean cuando está armada), el lanzallamas un ají, el ataque aéreo se pide con una campanilla, y la piña, la gota y la hormiga kamikaze son redondeadas. El fuego y los destellos también son redondos.
- La barra de potencia es redondeada, con borde, dice "POTENCIA" y cambia de verde a amarillo y a rojo mientras cargas.
- La bitácora (`insect-ops.log`) ahora es un solo archivo: cada vez que abres el juego se agrega la sesión al final, con su fecha, y se borran las más viejas (quedan las últimas 10). Antes cada sesión era un archivo aparte y había que buscar el correcto. Los archivos con fecha que ya existían se juntan en este la primera vez.
- Gota de rocío: además de empujar y apagar el fuego, deja **mojado** al que alcanza. En su próximo turno no tiene Q ni estamina para correr (sale "Mojado" en su tarjeta y un aviso al empezar).

## [0.14.0] - 2026-12-16

### Agregado
- Los golpes se sienten: la cámara tiembla con cada explosión (según su tamaño y lo cerca que está) y con cada daño; con 10 o más de daño la partida queda quieta un instante; los números de daño crecen con el golpe y uno de 40 o más suena grave. Cuando un insecto queda fuera suena distinto y hay un momento de cámara lenta. En línea no se congela ni va lento (todos tienen que avanzar igual), pero sí tiembla. Nada de esto cambia la partida.
- Ajustes: "Temblor de cámara: sí / no", por si marea.
- **Estilo jardín** (Ajustes → "Estilo: jardín / clásico", viene en jardín): el patio visto por un insecto. Lomas suaves con pasto que se mece y se agacha donde hay un insecto, cosas del jardín de adorno, luz de tarde, e insectos redondeados con contorno que se apoyan e inclinan en la loma. Rocas, tablas, metal, TNT, hielo y goma se ven bloque a bloque redondeados, así lo que se ve es lo que tapa. Solo cambia el dibujo: las reglas y la partida en línea son las mismas. Se arma más rápido que el clásico.
- La barra de aliento se ve siempre (antes solo después de correr) y también sale en la ficha de abajo a la izquierda, con los segundos que quedan.
- Pruebas nuevas `probar_jardin.gd` y de aliento y Autogol.
- Prueba nueva `probar_pantallas.gd`: revisa que el menú, los pasos, las ventanas y la partida con 8 jugadores quepan en la pantalla.

### Cambiado
- Un escalón de un bloque se sube caminando, sin saltar (en el jardín las lomas ya no tienen "paredes invisibles"). Dos bloques siguen pidiendo salto.
- Con el lanzallamas encendido se puede caminar, y el insecto mira hacia donde sale la llama.
- Fondo del menú: en el estilo jardín la cámara va cerca, entre el pasto, y el paisaje llena la pantalla alrededor del panel; al elegir el mapa se aleja para mostrar la isla. El mar del jardín tiene colores apagados y lejos queda quieto (sin el dibujo cuadriculado), y ya no se ve el borde cuadrado del fondo marino.

- Pantalla Historia: tocar una misión muestra su detalle, ordenado: a la izquierda el objetivo, con qué insectos y armas se juega; a la derecha las 3 estrellas, una por línea. El botón amarillo de abajo dice **Iniciar misión**. Antes tocarla la empezaba al tiro y el botón amarillo era el de Mudas. El de Mudas ahora dice "Mudas: +vida" y va al lado de Volver.
- Ventana de mudas: explica qué son, muestra los 8 insectos (los que aún no se suman dicen en qué misión llegan) y el botón "+10 vida" tiene el estilo del resto.

- Misión 2-2 Tras los cerros: granadas sin límite (con 4 no alcanzaba y quedaba solo pelear cuerpo a cuerpo). El detalle de cada misión muestra cuántos usos tiene cada arma.

### Arreglado
- Historia: el nombre de la misión ("Misión 3-1 · Atrapada") sale en los diálogos y queda a la vista arriba, sobre el objetivo.
- Historia: cuando habla un insecto que está en la partida (por ejemplo, la Araña), la cámara lo muestra; antes se veía al insecto del turno y parecía que hablaba él.
- Misiones de proteger (1-3 El hormiguero, 4-2 El refugio): ahora es un búnker de 5 × 5 con techo y una puerta hacia tus insectos, donde se puede entrar a esconderse. Ya no lleva la capa amarilla encima (parecía un bloque de mantequilla). Se pierde cuando queda menos de un cuarto en pie.
- Rescatar (3-1): la abeja queda lejos (unos 14 bloques o más de todos) y tierra adentro, no en la orilla, así que ya no se llega en un turno. Al rescatarla se queda a la vista en vez de desaparecer.
- Llegar a la meta: ahora siempre se ve el poste y el anillo (en la 3-2 y otras solo salía en el mapa).
- Si hay que llevar 2 insectos a la meta y te queda 1 vivo, la misión se pierde al tiro, sin esperar a que caigan todos.
- En tu turno, cuando termina la retirada (o la saltas con Enter), la cámara sigue a la hormiga kamikaze, la granada o el cohete y se queda mirando dónde explotó o cayó al agua. Antes explotaban fuera de la vista y no se sabía qué habían hecho.
- El lanzallamas quema en 5 quemadas: en cada una pasa todo junto (el daño, el sonido, el número chico y el empujón). Al final sale el total grande. Antes quemaba de a poquito sin mostrar nada y el sonido iba por su lado.
- Llegar a la meta: la meta va tierra adentro cuando se puede (en la 3-3 quedaba en la orilla y un bazucazo te tiraba al agua).
- En línea caben 6 jugadores en total, contando al anfitrión y los bots (antes eran 8). Al que no cabe se le avisa que la partida puede estar llena. En el mismo computador siguen siendo hasta 8.
- Mientras cargas la bazuca o la granada puedes usar Q (por ejemplo, el gran salto del Saltamontes) y soltar el disparo en el aire. Antes la Q no hacía nada mientras cargabas.
- La Cigarra que narra tiene su retrato: una cigarra café grisáceo con alas transparentes, y su nombre va en beige (no es de ningún equipo).
- Historia: el radar de abajo a la derecha marca la meta (el poste celeste) con un punto celeste; si está lejos, una flecha en el borde apunta hacia ella.
- Rescatar o llegar: también vale llegar con un escalón de diferencia (por ejemplo, al lado de la abeja desde un cerrito). Si una explosión le quita el suelo a la meta o a la abeja, bajan con él en vez de quedar flotando.
- Jardín: un insecto apoyado en el borde de un bloque (por ejemplo, después de un empujón) ya no se ve flotando.
- Jardín: un insecto metido en una cueva o túnel bajo la loma ya no queda escondido: se ve por una ventana redonda en la loma, dentro de su cueva de tierra (antes se veía un hoyo gris).
- Jardín: las piedras en una ladera ya no se ven flotando: el bloque de abajo llega hasta la loma. La abeja atrapada y la meta también se apoyan en la loma.
- Jardín: el mar lejos ya no se ve blanco ni con una franja marcada en la orilla, y no queda una rendija en el borde del mapa.
- Misiones de llegar a la meta (como 2-1 La cima): ya no se gana solo por quedar al pie del cerro, hay que estar arriba en el anillo. La meta va en un lugar plano de tierra al que se llega caminando (antes podía caer sobre una torre de piedra).
- Al ganar con mudas por dar, el aviso dice qué son: "+10 de vida para un insecto, en Historia → Mudas".
- Jardín: el túnel de la hormiga ya no deja bloques sueltos ni invisibles; la loma lo sigue tapando.
- Lanzallamas: la llama apuntaba solo a la mitad del cuerpo y a veces no quemaba aunque se viera encima; ahora quema si toca pies, centro o cabeza.
- La punta del mástil de la bandera es del color del equipo ganador (era siempre amarilla).
- Autogol: ya no se gana por dañarte y después tirarte al agua; solo si tu golpe te deja fuera o te lanza al agua al tiro.
- El recorrido automático de fotos (`--captura`) volvía a fallar.
- El historial (J) con más de 4 jugadores se salía por abajo de la pantalla.

## [0.13.1] - 2026-12-15

### Cambiado
- Armas por tipo: el selector las ordena en 5 columnas (Disparos, Lanzables, Trampas, De cerca, Desde el aire) y las teclas **1 a 5** eligen la columna; apretar la misma otra vez baja a la siguiente. Ya no hay teclas 6 a 0 ni letras (Z, X, C, F).

### Arreglado
- Los pasos de "Nueva partida" siempre caben en pantalla: con 13 armas (ahora en 5 columnas) se ven los botones de abajo, y con 8 equipos también se ve el paso 3. El encabezado dice solo "Paso N de 3", sin repetir el título.
- La ventana de cantidades se llama **Munición** y sus − y + quedan en columna.
- El selector dice "Hormiga kamikaze" (antes solo "Kamikaze").
- La marca amarilla de la Luciérnaga dice qué es ("TNT" o "MINA") y la ve solo su dueño, no el rival.
- LEEME y README revisados contra el código: la TNT quita 55 (decía 40), las teclas nuevas, qué rompen la espina, la escopeta y el mordisco, cómo crece la cadena de TNT, la música por isla, los pasos con sus nombres reales, lo que ya está hecho del juego en línea y la lista completa de scripts y pruebas.
- Dos pistas de la historia todavía decían "F y clic" para el ataque sin arma: ahora dicen tecla 4.

## [0.13.0] - 2026-12-15

### Agregado
- Tres armas nuevas: **Piña** (Z), que estalla y suelta 5 semillas que estallan solas; **Gota de rocío** (X), que no quita vida pero empuja fuerte y apaga el fuego; y **Hormiga kamikaze** (C), que camina sola derecho y explota al llegar. Los bots usan la piña y la hormiga.
- Música según la isla: tres temas nuevos para Valles, Ruinas y Pueblo, y Nevado.
- Los insectos tienen más vida en el cuerpo: rebotan al caminar, se inclinan y levantan polvo al correr, respiran quietos y se sacuden y ponen rojos al recibir daño.
- Cómo termina la partida, en "Mapa y agua": **Sube el agua** (como antes, por defecto), **Muerte súbita** (a la hora elegida todos quedan con 1 de vida y el agua no sube) o **Nada** (hasta que quede un equipo). Reemplaza a "Nunca" en el agua.
- Los bots a veces prefieren la granada aunque la bazuca sirva: más variedad.
- Los bots usan la Espina (de lejos, si te ven sin nada al medio) y el Ramazo (para botarte al agua si estás en la orilla).

### Cambiado

- Código: el daño de la ráfaga, el chorro y el bombardeo se junta en un solo objeto (`DanoJunto`); las teclas de arma están en una sola tabla; y las funciones más largas de `juego.gd` quedaron en partes.
- Código: la persona y el bot usan las armas por una sola función, y la barra de armas, la tarjeta del insecto y el marcador se rearman solo cuando cambia algo (antes, en cada cuadro).
- Metralleta: 24 balas y la ráfaga se abre con la distancia. De cerca quita 48; a 12 bloques, unos 23. Antes quitaba 60 a cualquier distancia, más que un bazucazo directo y sin límite de usos.

## [0.12.1] - 2026-12-15

### Cambiado

- Historia: mientras un personaje habla, en pantalla quedan solo el diálogo y de quién es el turno. El objetivo, las estrellas, el reloj, la mira y la barra de armas aparecen al terminar de hablar.
- Historia: ya no sale "Sorteo: parte…" (no hay sorteo) y los avisos van bajo el objetivo, sin taparlo.

### Arreglado

- En la historia aparecía la ayuda de controles completa en el primer turno, aunque las misiones ya la enseñan a su modo.

## [0.12.0] - 2026-12-15

### Agregado

- **Trofeos:** 32 trofeos (24 de partidas y 8 de la historia).
  - Botón "Trofeos" en el menú, con cuántos llevas.
  - Pantalla con cada trofeo, la fecha en que lo ganaste y el avance de los que se juntan de a poco. Los ocultos dicen "???".
  - Al ganar uno sale un aviso a la derecha.
  - Son del PC; los bots no ganan trofeos.
- **Votación del mapa en la Sala en línea:** cada persona toca el mapa que quiere y los bots también votan. Gana el más votado; si empatan, uno de ellos al azar. Al pasar el mouse se ve quién votó qué.
- **En línea, si alguien se desconecta, un bot juega su equipo** desde ese momento (también si era su turno), igual en todos los computadores. Sale un aviso y queda en el historial.
- **Correr con Shift:**
  - Manteniendo Shift izquierdo, el insecto corre casi al doble de rápido mientras le quede aliento (2,5 segundos por turno). El aliento se ve como una barrita celeste bajo la vida.
  - Si saltas corriendo, el salto llega casi al doble de lejos (2,5 bloques en vez de 1,4).
  - Volando, Shift baja (Espacio sube).
- **Más vida en la partida:**
  - **Últimos 5 segundos del turno:** suena un tic por segundo (más agudo en los 3 últimos), el reloj se pone rojo y late, y la música se apura.
  - **Gritos al atacar:** "¡Fuego!", "¡Aleluya!" con coro (granada), "¡Cúbranse!" con sirena (aéreo), "¡Jonrón!" (ramazo) y uno por cada arma.
  - **Caras:** el que recibe daño pone cara de enojo y los compañeros del que atacó se ríen.
  - **Nube de "mmm…"** si te quedas 5 segundos quieto pensando; los bots la muestran mientras calculan.
- **Dos armas nuevas:**
  - **Espina (9):** un tiro recto y certero de 35 hasta 40 bloques. No explota: hay que ver al rival.
  - **Ramazo (0):** un palo al rival pegado a ti. Quita 15, pero lo lanza lejos.
  - Los bots todavía no las usan.
- **Cantidad de cada arma:** en "La partida" → Armas, una ventana para elegir cuántos usos trae cada arma (1 a 10 o ∞), con "Todo ∞" y "Como siempre". Por ejemplo, solo ataque aéreo e infinito.

### Cambiado

- **La TNT pega hasta 55** (antes 40): ahora pega más que la bazuca, porque hay que acercarse a dejarla y son pocas. Revisados los daños de todas las armas; el resto tiene sentido.
- **Historia: los bots van por el hormiguero (y el refugio).**
  - Cada tiro suma el daño a tus insectos y los bloques que rompe.
  - Eligen lo que más rinde: si tienes un insecto débil a tiro, van por él; si no, le disparan al hormiguero.

### Pruebas

- 4 pruebas nuevas (trofeos, movimiento, reacciones, turnos) y más casos en bot, red, armas y menú: veneno, pegado y encandilado al empezar el turno, caídas, fin de partida y "jugar otra vez", daños con sentido y que toda arma gaste su uso.

### Arreglado

- La cámara ya no tira errores cuando mira justo hacia abajo (pasaba seguido con el ataque aéreo).
- Historia 1-3: el hormiguero ahora es de 3 × 3 × 2 y de concreto. Como los bots ahora le disparan, con tierra un solo bazucazo se llevaba 12 de 18 bloques; así aguanta varios turnos y se puede defender. Los bots no excavan túneles para llegar a él.
- Las caras (enojada, risa) y la nube de "pensando" se ven más grandes y sobre el número de vida.

- La bazuca y la metralleta no gastaban usos. Antes no se notaba (eran sin límite), pero con "Cantidad de cada arma" una bazuca de 2 usos habría quedado infinita. Ahora toda arma gasta por el mismo camino, para personas y bots.

## [0.11.0] - 2026-12-15

### Agregado

- **Presentación al empezar:** la cámara pasa volando sobre la isla mientras un panel muestra el mapa y los jugadores en el orden de los turnos (J1 parte), si son persona o bot y con qué insectos juegan. Termina detrás del que parte. Cualquier tecla la salta (en línea no, para partir todos a la vez). No sale en el tutorial ni en la historia.

### Cambiado

- **Marcador:** los jugadores van en el orden de los turnos, con J1, J2, J3…, y los bots dicen "bot".

## [0.10.1] - 2026-12-14

### Arreglado

- El título del final ("¡Felipe (Amarillo) conquistó la isla!") ya no queda cortado: se parte en dos líneas y se achica con nombres largos.
- El turno de arriba se achica con nombres largos para no chocar con el marcador, y en la Sala en línea el nombre va en una línea y el color abajo.

## [0.10.0] - 2026-12-14

### Agregado

- **Chat en línea:** en la Sala y en la partida, T abre la barra para escribir (Enter manda, Esc cierra), con 6 mensajes rápidos para tocar ("¡Buena!", "¡Nooo!", "Jajaja"…). Los mensajes salen abajo a la izquierda con el nombre en el color de cada uno y se van solos.

## [0.9.0] - 2026-12-14

### Agregado

- **Sala en línea:** después de "Crear partida" o "Unirse", todos entran a una Sala.
  - Cada uno elige sus insectos (con foto, vida y habilidad) y marca ¡Listo!.
  - El anfitrión fija insectos por jugador, mapa, bots (ahora pueden ser 0) y su nivel, y empieza cuando todos están listos.
- **Nombre en línea:** se escribe en "Jugar en línea" y queda guardado. En la partida se ve "Kevin (Rojo)".
- **Cierre del tutorial:** cada tarea cumplida suena, y al terminar sale "¡Terminaste el tutorial!" con "Seguir practicando" y "Volver al menú".

### Cambiado

- El túnel de la hormiga mide 2 bloques de alto, así que la cámara cabe detrás de ella. Si el cerro es ancho, sigue hasta salir por el otro lado (hasta 10 bloques); si ni así sale, queda de 5 como antes.

### Arreglado

- La explosión de un insecto al morir ahora rompe el terreno de verdad: el hueco pasa de 1 a 1,8 bloques de radio, a la altura de las patas.
- Las tomas de explosiones buscan un ángulo libre: si un cerro tapa la vista, la cámara da la vuelta alrededor del punto o sube.

## [0.8.0] - 2026-12-14

### Agregado

- Botón **En línea** en el menú: "Crear partida" deja tu juego esperando y "Unirse" se conecta a la dirección que escribas, con o sin puerto (sirve la de playit.gg para jugar entre casas distintas sin tocar el router). Pueden entrar varios, hasta 8 personas en total, y el que creó la partida aprieta "¡Empezar!" cuando están todos. La espera tiene "Volver al menú" (o Esc).

## [0.7.0] - 2026-12-14

### Cambiado

- Pantalla de juego más despejada (la parte tapada baja de cerca del 19 % a cerca del 8 %): el radar es más chico (150 px) y semitransparente, salvo al apuntar; la tarjeta del insecto va en una fila, con la tecla Q a la derecha que se apaga al usar la habilidad, y el nombre de la habilidad solo en los 2 primeros turnos de cada insecto; el marcador lleva el tiempo y el agua en una línea.
- Si el marcador, la tarjeta o el radar tapan al insecto que juega o a la mira, se vuelven casi transparentes hasta que dejan de taparlos.

### Agregado

- Ajuste "Pantalla: completa / limpia". En "limpia", el marcador, la tarjeta y el radar se esconden y aparecen unos segundos al cambiar de turno y cuando hay daño o bajas. Viene en "completa".
- Mantener F2 esconde todos los textos y recuadros (también la vida sobre los insectos), para mirar la isla o sacar fotos.

## [0.6.0] - 2026-12-14

### Agregado

- Modo historia completo: 6 capítulos, uno por mapa, con 3 misiones cada uno (18 en total). Cada capítulo suma un insecto y armas nuevas. Además de eliminar, botar al agua y proteger el hormiguero, hay misiones de aguantar una emboscada, llegar a la cima o al otro lado de la isla, rescatar a la Abeja, sacar a la Libélula de una jaula de hielo, cruzar un campo minado, proteger un refugio, destruir depósitos y aguantar un incendio. Dos jefes: la Langosta (un saltamontes gigante que llama refuerzos) y la Reina, escondida en una casa de metal.
- Mudas en el modo historia: cada 3 estrellas ganas una para darle +10 de vida a un insecto (hasta 3 por insecto), en la ventana **Mudas** de la pantalla Historia. Solo valen en la historia.

## [0.5.0] - 2026-12-14

### Cambiado

- Los insectos ya no saltan tiesos: se estiran al despegar, recogen y estiran las patas en el aire y se aplastan un momento al caer.
- La vida sobre cada insecto ya no es un número grande: ahora es un número más chico con una barra del color del equipo debajo, que se vacía a medida que pierde vida.
- Pantalla de inicio más compacta: la frase va bajo el nombre, Historia, Nueva partida y Tutorial quedan en una fila con ícono, y Ajustes y Salir pasan a íconos (engranaje y apagar) abajo a la derecha.
- En la Sala, cada insecto muestra su vida (con una barrita para comparar) y su habilidad sin pasar el mouse. El botón "¡Listo!" se pone amarillo cuando el equipo está completo y, mientras falta, dice cuántos quedan por elegir.
- La ayuda de teclas de arriba a la izquierda se ve completa (en 4 líneas) solo en tu primer turno al abrir el juego; después queda "F1: controles". En la historia y el tutorial parte corta.

### Agregado

- Modo historia "La Gran Colonia" (botón **Historia** en el menú), capítulo 1 en la Llanura con 3 misiones: eliminar a las exploradoras, botar 2 hormigas al agua con la patada del saltamontes y proteger el hormiguero 6 turnos. Cada misión tiene diálogos con retrato (Esc los salta), un objetivo bajo el reloj y hasta 3 estrellas; ganar una abre la siguiente y el progreso queda guardado. Los capítulos 2 a 6 vienen después.

### Arreglado

- La cámara muestra la explosión de los insectos que quedan fuera, y las de TNT y minas, también en el turno de una persona (antes solo en el de un bot: se escuchaban sin verse). Si son varias seguidas, va a cada una, y el turno cambia después de la última.

## [0.4.0] - 2026-12-14

### Agregado

- El juego para Windows: con cada versión, GitHub arma un `.exe` que abre sin Godot instalado, con la misma calidad gráfica, y lo adjunta al Release. Si está configurado, también lo sube a una página privada de itch.io para pruebas con amigos.
- Ícono del juego (provisorio, en pixel art).
- Tutorial en el menú: práctica con los 8 insectos contra muñecos que no atacan, y una lista de 11 cosas por probar (moverse, saltar, habilidad, armas, mapa…) que se marcan solas.
- Base del juego en red (en prueba): el anfitrión crea la partida y un invitado se une por la red. Todos los computadores calculan la misma partida "a la par" y por la red viaja solo lo que hace el que juega (moverse, apuntar, disparar). Cada segundo se revisa que todos vayan iguales. `JUGAR_RED.bat` abre dos ventanas para probarlo.

### Cambiado

- Los bots sin armas a distancia ya no pasan el turno: caminan hasta el rival más cercano y le pegan sin arma (tecla F para las personas). Si no alcanzan a llegar en un turno, siguen en el próximo. Antes, en una partida con solo ataque aéreo, se quedaban pasando el turno para siempre.

### Arreglado

- La ventana de armas se caía al pasar el mouse por el ataque sin arma de la Termita, la Abeja, la Araña o la Luciérnaga.

## [0.3.0] - 2026-12-14

### Agregado

- Cuatro insectos nuevos: Termita (roe madera y tierra), Abeja (vuelo rasante y aguijón con veneno), Araña (sube con su tela y atrapa) y Luciérnaga (destello que encandila y marca TNT y minas).
- La Sala: todos eligen sus insectos en una sola pantalla, una columna por jugador, en cualquier orden, y marcan "¡Listo!". Los bots aparecen con su equipo. Después, "¡A la batalla!" muestra los equipos frente a frente. Queda lista para jugar en línea más adelante (cada columna tiene dueño, el anfitrión fija las reglas y el mapa se puede votar).
- Conquista al ganar: junto al insecto con más vida sube un mástil y se iza una bandera del color del ganador, que flamea. Caen papelitos, el insecto salta de alegría, suena una fanfarria y la cámara gira alrededor. El panel final aparece después, a la derecha ("¡Rojo conquistó la isla!"), o antes con un clic.
- Música hecha por código: un tema para el menú, uno para la partida y uno de tensión cuando sube el agua, con olas del mar de fondo. Ajustes tiene una barra aparte para la música.
- Estadísticas en el historial (pestaña nueva y botón en la pantalla final): tabla por jugador, daño a rivales, daño por arma y vida de cada jugador turno a turno.
- Vista previa del mapa desde arriba en la pestaña "Mapa y agua".
- Historial corto con H: las últimas 5 jugadas quedan fijas arriba a la izquierda, medio transparentes, sin pausar el juego. El historial completo pasa a la tecla J.

### Cambiado

- Nuevo estilo "panel táctico" en menús, pausa, pantalla final, ajustes e historial: paneles oscuros con franja amarilla, un botón principal amarillo y los pasos "PASO 1 DE 3", "PASO 2 DE 3"…
- "La partida" se ordena en tres pestañas (Armas, Reglas, Mapa y agua). Las armas son fichas con ícono que se encienden y apagan, y los números se eligen con barras por tramos: cada tramo vale lo mismo y la barra cuenta desde cero (los tramos bajo el mínimo se ven fijos). El tiempo del agua va solo con flechas.
- Los tres pasos de "Nueva partida" usan un panel del mismo tamaño y en el mismo lugar, con títulos iguales. Con 8 jugadores ya no se sale de la pantalla.
- Los insectos en la elección y en la ficha del turno se ven sobre un fondo más claro, con luz de contorno y un pedestal, así que los del equipo Negro se distinguen.
- Ataque aéreo: en vez de la flecha grande, cada bomba muestra su zona de daño real (círculo rojo) y unas flechitas chicas que avanzan marcan el sentido.
- El número de daño muestra el golpe completo, aunque la vida no baje de 0.
- Un insecto que queda fuera explota al terminar el ataque, no en medio de una ráfaga.
- La ficha del turno (abajo a la izquierda) pasa a ser una tarjeta compacta con una imagen fija del insecto, barra de vida y la habilidad con su tecla.

- Al armar la partida basta con dejar cualquier arma marcada (antes había que dejar la bazuca o la metralleta). "Dejar TNT" sola no basta, y un aviso lo explica.
- 12 colores para elegir (se suman Verde, Azul, Café y Gris): con 8 jugadores siempre quedan libres, y cambiar el color de uno ya no le cambia el color a otro.
- La TNT escondida pasa al bloque "Mapa y agua", y los insectos por jugador pasan a la pantalla "La partida".

## [0.2.0] - 2026-12-14

Primera beta: el prototipo pasa a llamarse Insect Ops.

### Cambiado

- El juego deja de ser un prototipo y pasa a llamarse **Insect Ops** (antes "Bichos", nombre provisorio). Cambia en el menú, la ventana y los Releases.
- Los ajustes de sonido se guardan en una carpeta nueva: al abrir Insect Ops por primera vez, el volumen vuelve al valor inicial.

- El lanzallamas ahora lanza un chorro de fuego por 3 segundos. Quema poco a poco (35 en total si el blanco no sale de la llama) y empuja suave. Se puede ir apuntando mientras dispara y los bloques lo detienen.
- El historial ahora muestra avisos cortos con íconos, solo de lo importante (daño, bajas, estallidos, agua), de a lo más 4 y que se borran solos.
- La ventana del historial (H) agrupa por turno, trae un resumen por jugador y filtros (Todo, Daño, Bajas, por jugador).
- La ayuda de controles se ve sola los 2 primeros turnos; después se muestra u oculta con F1.

### Agregado

- Ventana de armas con **Tab**: íconos, usos que quedan y una descripción de cada arma. Abajo al centro se ve el arma elegida.
- Ataque aéreo con rumbo visible: una flecha en el suelo muestra hacia dónde pasa el avión y un avión chico muestra por dónde entra. La rueda gira la pasada de a 15°.
- Registro de errores en un archivo (`insect-ops.log`) con las últimas 10 partidas, y el botón **Ajustes → Abrir carpeta de registros**.
- Si las opciones de la partida vienen con valores fuera de rango, se usan los valores normales y queda un aviso en el registro.
- Release automático en GitHub con las notas del CHANGELOG al subir una etiqueta `vX.Y.Z`.

## [0.1.0] - 2026-12-13

Primera versión numerada del prototipo, todavía con el nombre provisorio "Bichos".

### Agregado

- Partidas de 2 a 8 jugadores, todos contra todos, con personas y bots (fácil, normal y difícil).
- Cuatro insectos con habilidad propia: Libélula (vuela), Saltamontes (gran salto), Hormiga (excava) y Escarabajo (caparazón).
- Ocho armas con usos por partida, y un ataque sin arma distinto para cada insecto.
- Ocho materiales con distinta dureza y protección; la madera se quema, el hielo resbala y la goma hace rebotar.
- Seis tipos de mapa (Llanura, Colinas, Valles, Ruinas, Nevado y Pueblo) más "Al azar"; el mapa crece con la cantidad de insectos.
- TNT enterrada con explosiones en cadena.
- Agua que sube para apurar el final de la partida.
- Radar, marcador, historial de la partida (H), sonido con volumen y pausa.
- Versión visible en el menú principal.

[Sin publicar]: https://github.com/kev-dfs/insect-ops/compare/v0.16.0...HEAD
[0.16.0]: https://github.com/kev-dfs/insect-ops/compare/v0.15.1...v0.16.0
[0.15.1]: https://github.com/kev-dfs/insect-ops/compare/v0.15.0...v0.15.1
[0.15.0]: https://github.com/kev-dfs/insect-ops/compare/v0.14.1...v0.15.0
[0.14.1]: https://github.com/kev-dfs/insect-ops/compare/v0.14.0...v0.14.1
[0.14.0]: https://github.com/kev-dfs/insect-ops/compare/v0.13.1...v0.14.0
[0.13.1]: https://github.com/kev-dfs/insect-ops/compare/v0.13.0...v0.13.1
[0.13.0]: https://github.com/kev-dfs/insect-ops/compare/v0.12.1...v0.13.0
[0.12.1]: https://github.com/kev-dfs/insect-ops/compare/v0.12.0...v0.12.1
[0.12.0]: https://github.com/kev-dfs/insect-ops/compare/v0.11.0...v0.12.0
[0.11.0]: https://github.com/kev-dfs/insect-ops/compare/v0.10.1...v0.11.0
[0.10.1]: https://github.com/kev-dfs/insect-ops/compare/v0.10.0...v0.10.1
[0.10.0]: https://github.com/kev-dfs/insect-ops/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/kev-dfs/insect-ops/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/kev-dfs/insect-ops/compare/v0.7.0...v0.8.0
[0.7.0]: https://github.com/kev-dfs/insect-ops/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/kev-dfs/insect-ops/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/kev-dfs/insect-ops/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/kev-dfs/insect-ops/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/kev-dfs/insect-ops/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/kev-dfs/insect-ops/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/kev-dfs/insect-ops/releases/tag/v0.1.0
