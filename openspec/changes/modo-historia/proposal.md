## Why

Hoy Insect Ops solo tiene partidas sueltas. Un modo historia le da al que juega solo una razón para volver: una aventura de mapa en mapa, insectos que se van sumando y mejorando, y metas distintas a "eliminar a todos". Además sirve de **tutorial que se va abriendo de a poco**: cada capítulo enseña un insecto y un arma nuevos, en vez de mostrar los 8 y las 8 de golpe. Y en Steam, un modo para un jugador con estrellas y trofeos ayuda a vender.

## What Changes

### Base narrativa: tres opciones

| | A. Dominio público | B. Hechos reales | C. Historia original |
|---|---|---|---|
| Idea | Tomar una obra antigua: "La cigarra y la hormiga", los *Recuerdos entomológicos* de Fabre, *La vida de las abejas* de Maeterlinck o *La vida de los insectos* de los hermanos Čapek | Usar algo que pasó de verdad: la supercolonia de hormiga argentina, que se extendió por 6.000 km de costa en Europa y pelea a muerte con otras supercolonias; los enjambres de langosta | Inventar todo desde cero |
| ¿Se puede usar libre? | **Sí**, con cuidado: los textos originales de Fabre (m. 1915), Maeterlinck (m. 1949) y los Čapek (m. 1938 y 1945) ya son libres en Chile, la UE y EE. UU. Ojo con las **traducciones** modernas: tienen su propio dueño. Las ideas y los personajes genéricos nunca tienen dueño | **Sí**: los hechos no tienen dueño. Solo hay que escribir el texto con palabras propias | **Sí**, es todo propio |
| A favor | Prestigio y una vuelta de tuerca conocida: Fabre escribió que la fábula está al revés (la cigarra comparte su savia y la hormiga se la roba) | Gancho real y sorprendente ("¿sabías que...?"). Calza con el juego: un equipo de bichos distintos contra una ola de hormigas iguales | Libertad total para calzar con mapas, armas y humor del juego |
| En contra | Los Čapek son una sátira oscura y adulta; Maeterlinck es poético y lento. Cuesta hacerlos divertidos | Si se cuenta muy en serio, parece documental | Sin gancho propio, cuesta que destaque |

**Recomendación: C con el gancho de B (y un guiño a A).** Una historia original, "**La Gran Colonia**", inspirada en la supercolonia real de hormiga argentina, contada con humor chileno y para todo público. Una cigarra cronista narra entre misiones y de vez en cuando corrige la fábula ("Esopo lo contó al revés, mi amigo"), tomando la idea de Fabre sin copiar su texto. Cada carga de misión puede mostrar un dato real ("Una supercolonia de hormigas cubre 6.000 km de costa en Europa").

### La historia en simple

Una hormiga nativa vive tranquila en la isla hasta que llega **la Gran Colonia**: millones de hormigas iguales que se tratan como una sola familia y echan a todos los demás. La hormiga escapa, junta un equipo con los otros insectos de la isla y va reconquistando mapa por mapa, hasta llegar a la Reina de la Gran Colonia. A mitad de camino aparece otro problema: un saltamontes que, de tanto amontonarse con otros, se volvió **langosta** (pasa de verdad: así nacen los enjambres).

### Capítulos (uno por mapa, 3 misiones cada uno = 18 misiones)

| Cap. | Mapa | Se suma al equipo | Arma nueva | Misiones (objetivo además de ganar) | Misión especial |
|---|---|---|---|---|---|
| 1 | Llanura | Hormiga y Saltamontes | Bazuca y ataque sin arma | 1. Aprende a moverte y a disparar contra exploradoras. 2. Bota a 2 rivales al agua con la patada | **Defender el hormiguero:** que no rompan los bloques marcados durante 6 turnos |
| 2 | Colinas | Escarabajo | Granada y Escopeta | 1. Llega a la cima con la bandera. 2. Elimina usando solo granadas (los cerros tapan) | **Emboscada:** sobrevive 5 turnos contra el doble de rivales |
| 3 | Valles | Araña y Abeja | Metralleta y Dejar TNT | 1. Rescata a la abeja atrapada en el fondo de un valle. 2. Carrera contra el agua: el mar sube desde el turno 3 | **Puente roto:** cruza con la tela de la araña y el vuelo de la abeja hasta la otra orilla |
| 4 | Ruinas | Luciérnaga | Mina | 1. Campo minado: la luciérnaga marca las minas; cruza sin pisar ninguna. 2. Defiende un refugio de concreto | **Sabotaje:** destruye los 3 depósitos de la Gran Colonia |
| 5 | Nevado | Libélula | Lanzallamas | 1. Derrite el hielo que encierra a la libélula. 2. Pelea resbalando en hielo con vida base 70 | **Jefe: la Langosta.** Un saltamontes gigante con mucha vida que salta lejos cada turno y llama a otros saltamontes |
| 6 | Pueblo | Termita | Ataque aéreo | 1. Abre camino comiendo casas de madera. 2. Incendio: apaga el avance (corta la madera) antes de que llegue a tu equipo | **Jefe final: la Reina de la Gran Colonia.** Escondida en una casa de metal; hay que abrirla mientras llegan refuerzos cada 2 turnos. Al ganar, la bandera más grande del juego |

Notas:

- El orden va de lo fácil a lo difícil y respeta cómo es cada mapa (Valles enseña el agua; Ruinas, los refugios; Nevado, el hielo; Pueblo, la madera, el fuego y la goma).
- En cada misión solo están los insectos y armas ya ganados (más alguno prestado si la misión lo pide). Así nadie se pierde con 8 armas en el primer minuto.
- Las partidas sueltas no cambian: ahí todo sigue disponible desde el principio.

### Estrellas

Cada misión da hasta 3 estrellas:
1. Ganarla.
2. Cumplir su desafío (por ejemplo, sin perder insectos o sin usar la bazuca).
3. Ganarla en pocos turnos (el número cambia por misión).

Las estrellas sirven para las **mudas** y como puntaje para las tablas con amigos de Steam (ver `funciones-steam`).

### Los insectos evolucionan: mudas

Los insectos de verdad crecen mudando su caparazón. En el modo historia, cada 3 estrellas se gana una **muda** para darle a un insecto. Cada insecto tiene 3 mudas posibles, por ejemplo:

- Hormiga: túnel de 7 bloques · mordida 40 · +10 de vida.
- Abeja: vuelo de 10 bloques · veneno de 4 turnos · +10 de vida.
- Escarabajo: caparazón que también reduce el empujón · +15 de vida · cornada 30.

Las mudas **solo valen en el modo historia**: en las partidas sueltas y en línea todos parten igual, para que sea justo.

### Unión con los trofeos

Los trofeos 25 a 32 de `openspec/changes/logros` salen de aquí (terminar capítulos, vencer a la Langosta, 3 estrellas, todas las mudas de un insecto). Además, varias misiones empujan a ganar trofeos de partida suelta: la misión de patadas al agua ayuda con "Al agua, pato", la del campo minado con "Pisaste el palito".

### Lo que el juego necesita y hoy no tiene

1. **Diálogos:** cuadro con retrato y texto antes y después de cada misión (y a veces en medio, al pasar algo). Se pasa con clic o Enter.
2. **Guardar el progreso:** misiones ganadas, estrellas, mudas y equipo, en `user://guardado/historia.json` (la carpeta que copia Steam Cloud).
3. **Misiones con reglas especiales:** mapa fijo (misma semilla siempre), equipos y armas fijos, objetivo propio (llegar, proteger, destruir, sobrevivir, rescatar), y eventos ("en el turno 3 sube el agua", "cada 2 turnos llegan refuerzos").
4. **Bloques y puntos marcados:** hormiguero que proteger, depósitos que romper, bandera a la que llegar.
5. **Jefes:** insectos con más vida, más tamaño y una forma de jugar propia del bot.
6. **Pantalla de campaña:** la isla con los 6 capítulos, candados, estrellas y la ventana de mudas.
7. **Pruebas automáticas** que ganen cada misión con un bot, para saber que se pueden terminar.

## Capabilities

### New Capabilities

- `modo-historia`: campaña por capítulos, misiones con objetivos, diálogos, estrellas, mudas y guardado del progreso.

### Modified Capabilities

Ninguna por ahora (las partidas sueltas quedan igual).

## Impact

- Botón "Historia" en el menú principal.
- Archivos nuevos: misiones como datos (`scripts/misiones.gd`, así se exportan sin configurar nada), `historia.gd`, `historia_vista.gd`, `dialogo.gd`, `mision.gd`.
- `juego.gd` debe aceptar una misión: equipos fijos, armas permitidas, objetivo propio y eventos por turno.
- Bot con conductas nuevas para jefes y para misiones de "proteger" o "llegar".
- Textos de diálogo para 18 misiones (y su traducción al inglés si se vende afuera).

## Esfuerzo estimado

**Alto: unos 2 a 3 meses de trabajo**, en tres partes que se pueden entregar por separado:

| Parte | Qué | Esfuerzo |
|---|---|---|
| 1 | Base: misiones con reglas, diálogos, guardado y el capítulo 1 completo | 3 a 4 semanas |
| 2 | Capítulos 2 a 4, estrellas y pantalla de campaña | 3 a 4 semanas |
| 3 | Capítulos 5 y 6, jefes, mudas y trofeos de historia | 3 a 4 semanas |

## Fuentes

Detalle en `openspec/changes/funciones-steam/investigacion.md`.

- Supercolonia en Europa: https://pmc.ncbi.nlm.nih.gov/articles/PMC122904/ · https://www.sciencenews.org/article/european-union-ants-supercolony-reigns-italy-portugal
- Guerra de supercolonias en California: https://en.wikipedia.org/wiki/Argentine_ant
- Langostas: https://www.fao.org/locusts/faqs/es
- Fabre y la fábula: https://fr.wikisource.org/wiki/Souvenirs_entomologiques/S%C3%A9rie_5/Chapitre_21
- Čapek: https://gutenberg.org/ebooks/61420 · Maeterlinck: https://gutenberg.org/ebooks/4511 · Fabre: https://gutenberg.org/ebooks/79314
