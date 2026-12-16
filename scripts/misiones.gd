extends RefCounted
## Las misiones del modo historia "La Gran Colonia" (ver openspec/changes/modo-historia).
## Cada misión es un diccionario con datos; la lógica está en mision.gd.
##
## - mapa: estilo (0 Llanura ... 5 Pueblo). semilla: la isla es siempre la misma.
## - tuyos / rivales: los insectos de cada lado (igual cantidad). Tú juegas Verde; la Gran Colonia, Café.
## - armas: las que se pueden usar (números de Armas.Arma); el ataque sin arma (F) siempre está.
## - usos: { arma: veces } para cambiar los usos normales en esta misión (-1: sin límite).
## - nivel: nivel de los bots (0 Fácil, 1 Normal, 2 Difícil). vida_rivales: % de su vida normal.
## - rivales_orilla: si está, los rivales parten a esa distancia del agua (en bloques).
## - pista: una línea de ayuda que queda a la vista en el cuadro de la misión.
## - agua / cada: segundos de partida en que empieza a subir el mar y cada cuánto sube (0: nunca).
## - objetivo:
##   { tipo: "eliminar" } | { tipo: "ahogar", cuantos } | { tipo: "sobrevivir", turnos }
##   | { tipo: "proteger", turnos, nombre?, material? }   bloques marcados cerca de tus insectos
##   | { tipo: "destruir", cuantos, material? }           depósitos junto a los rivales
##   | { tipo: "llegar", lugar, cuantos? }                 lugar: "lejos", "cima" o "bajo"
##   | { tipo: "rescatar", insecto, lugar, jaula? }       llegar hasta él, o romper su jaula de hielo
##   | { tipo: "jefe" }                                   vencer al jefe (ver "jefe").
##   Salvo "ahogar", eliminar a todos los rivales también gana la misión.
## - jefe: { nombre, vida, escala, casa_metal?, quieto? }: el primer rival es el jefe.
## - eventos: [{ tipo, turno, cada?, veces? ... }] al empezar ese turno tuyo (turno 0: al partir):
##   { tipo: "refuerzos", tipos } | { tipo: "minas", cuantas } | { tipo: "fuego", focos }.
## - estrellas: los dos desafíos que dan la 2.ª y la 3.ª estrella (la 1.ª es ganar):
##   { tipo: "sin_bajas" } | { tipo: "turnos", max } | { tipo: "intacto" } | { tipo: "derribar", cuantos }.
## - antes / despues: diálogo, líneas [quién, texto]. durante: { turno: [líneas] } al empezar
##   ese turno tuyo. Quién: "cigarra" (narra), un nombre de insecto tuyo, "colonia", "langosta" o "reina".

const BAZUCA := 0
const METRALLETA := 1
const TNT := 2
const GRANADA := 3
const ESCOPETA := 4
const MINA := 5
const LANZALLAMAS := 6
const AEREO := 7

const LIBELULA := 0
const SALTAMONTES := 1
const HORMIGA := 2
const ESCARABAJO := 3
const TERMITA := 4
const ABEJA := 5
const ARANA := 6
const LUCIERNAGA := 7

const CONCRETO := 5     # Mapa.CONCRETO
const MADERA := 8       # Mapa.MADERA

const CAPITULOS := [
	{"numero": 1, "mapa": 0, "titulo": "Llanura", "misiones": ["1-1", "1-2", "1-3"]},
	{"numero": 2, "mapa": 1, "titulo": "Colinas", "misiones": ["2-1", "2-2", "2-3"]},
	{"numero": 3, "mapa": 2, "titulo": "Valles", "misiones": ["3-1", "3-2", "3-3"]},
	{"numero": 4, "mapa": 3, "titulo": "Ruinas", "misiones": ["4-1", "4-2", "4-3"]},
	{"numero": 5, "mapa": 4, "titulo": "Nevado", "misiones": ["5-1", "5-2", "5-3"]},
	{"numero": 6, "mapa": 5, "titulo": "Pueblo", "misiones": ["6-1", "6-2", "6-3"]},
]

const MISIONES := {
	"1-1": {
		"titulo": "Exploradoras",
		"mapa": 0, "semilla": 1101, "vida": 100, "segundos": 45,
		"tuyos": [2, 1], "rivales": [2, 2], "armas": [BAZUCA],
		"nivel": 0, "vida_rivales": 50,
		"objetivo": {"tipo": "eliminar"},
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 6}],
		"antes": [
			["cigarra", "Esta isla era tranquila. Yo cantaba, las abejas zumbaban y la Hormiga cavaba su hormiguero."],
			["cigarra", "Hasta que llegaron ellas."],
			["Hormiga", "¡Hormigas café! Nunca había visto tantas iguales."],
			["cigarra", "Son la Gran Colonia: millones de hormigas que se tratan como una sola familia y echan a todas las demás."],
			["Saltamontes", "Ahí vienen dos exploradoras. Muéstrales quién vive aquí."],
			["cigarra", "Camina con W A S D y mira con el mouse. Bazuca: mantén el clic para cargar y suelta. Pegado a un rival, tecla 4 y clic."],
		],
		"durante": {
			2: [["cigarra", "Con Q usas la habilidad de tu insecto. La Hormiga saca su fuerza: su ataque de ese turno pega el doble."]],
		},
		"despues": [
			["Hormiga", "Se fueron... pero van a volver con más."],
			["cigarra", "Dato real: en Europa, una sola supercolonia de hormiga argentina ocupa 6.000 km de costa, de Italia a Portugal."],
		],
	},
	"1-2": {
		"titulo": "Al agua, pato",
		"mapa": 0, "semilla": 1207, "vida": 100, "segundos": 45,
		"tuyos": [1, 1, 2], "rivales": [2, 2, 2], "armas": [BAZUCA],
		"nivel": 0, "vida_rivales": 60, "rivales_orilla": 3,
		"objetivo": {"tipo": "ahogar", "cuantos": 2},
		"pista": "Patada: pégate a un rival, tecla 4 y clic. Ponte del lado de tierra para mandarlo al mar",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 8}],
		"antes": [
			["Saltamontes", "Mi patada los manda lejos: más de 8 bloques. ¡Y esas hormigas están paradas en la orilla!"],
			["cigarra", "Bota a 2 al agua. Con el Saltamontes, pégate a un rival y aprieta 4 y clic: es su ataque sin arma."],
			["cigarra", "La patada lo lanza hacia el otro lado de donde estás tú. Ponte entre el rival y la isla, mirando al mar."],
			["cigarra", "Si estás lejos, el gran salto (Q) te deja cerca de una. Y un bazucazo a sus pies también lo empuja."],
		],
		"despues": [
			["Saltamontes", "¡Chapuzón!"],
			["cigarra", "Dicen que la hormiga trabaja y la cigarra canta. Esopo lo contó al revés."],
			["cigarra", "Un naturalista, Fabre, vio que la cigarra abre la corteza para tomar savia... y las hormigas llegan a quitársela."],
		],
	},
	"1-3": {
		"titulo": "El hormiguero",
		"mapa": 0, "semilla": 1313, "vida": 100, "segundos": 40,
		"tuyos": [2, 1, 2], "rivales": [2, 2, 2], "armas": [BAZUCA],
		"nivel": 1, "vida_rivales": 80,
		"objetivo": {"tipo": "proteger", "turnos": 6, "material": CONCRETO},   # firme: los bots le disparan y con tierra no duraba ni un turno
		"estrellas": [{"tipo": "intacto"}, {"tipo": "sin_bajas"}],
		"antes": [
			["Hormiga", "¡Vienen por el hormiguero!"],
			["cigarra", "Los bloques marcados en amarillo son el hormiguero. Si lo rompen entero, se pierde."],
			["cigarra", "Los rivales van a dispararle. Lo reforzamos, pero no aguanta para siempre: sácalos del camino."],
			["cigarra", "Aguanta 6 turnos. Y ojo con tus propios bazucazos: también rompen bloques."],
		],
		"despues": [
			["Hormiga", "El hormiguero sigue en pie."],
			["Saltamontes", "La Gran Colonia se fue hacia los cerros. Vamos tras ella."],
			["cigarra", "Así termina el capítulo 1. Siguiente parada: las Colinas."],
		],
	},
	# --- Capítulo 2: Colinas. Se suma el Escarabajo; armas nuevas: Granada y Escopeta ---
	"2-1": {
		"titulo": "La cima",
		"mapa": 1, "semilla": 2104, "vida": 100, "segundos": 45,
		"tuyos": [HORMIGA, SALTAMONTES, ESCARABAJO], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA], "nivel": 0, "vida_rivales": 70,
		"objetivo": {"tipo": "llegar", "lugar": "cima"},
		"pista": "Sigue el poste celeste. El gran salto del Saltamontes (Q) sube cerros",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 5}],
		"antes": [
			["Escarabajo", "¿Ustedes también vienen escapando de las hormigas café? Me sumo."],
			["cigarra", "Desde la cima de las Colinas se ve toda la isla. Llega con un insecto al poste celeste."],
			["cigarra", "Arma nueva: la Granada. Rebota y explota después de unos segundos: sirve para tirar detrás de un cerro."],
		],
		"despues": [
			["Escarabajo", "Desde aquí arriba se ve... ¡un hormiguero café en cada cerro!"],
			["cigarra", "Dato real: un escarabajo rinoceronte levanta muchas veces su propio peso."],
		],
	},
	"2-2": {
		"titulo": "Tras los cerros",
		"mapa": 1, "semilla": 2211, "vida": 100, "segundos": 45,
		"tuyos": [HORMIGA, SALTAMONTES, ESCARABAJO], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [GRANADA], "usos": {GRANADA: -1}, "nivel": 1, "vida_rivales": 70,
		"objetivo": {"tipo": "eliminar"},
		"pista": "Granadas sin límite: cárgala más o menos para que caiga detrás del cerro",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 8}],
		"antes": [
			["cigarra", "Las hormigas se esconden detrás de los cerros: una bazuca choca con la tierra."],
			["Hormiga", "Entonces, granadas. Que caigan del otro lado."],
		],
		"despues": [
			["Saltamontes", "No quedó ni una detrás de los cerros."],
		],
	},
	"2-3": {
		"titulo": "Emboscada",
		"mapa": 1, "semilla": 2302, "vida": 100, "segundos": 40,
		"tuyos": [ESCARABAJO, HORMIGA, SALTAMONTES], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA], "nivel": 1, "vida_rivales": 60,
		"eventos": [{"tipo": "refuerzos", "turno": 0, "tipos": [HORMIGA, HORMIGA, HORMIGA]}],
		"objetivo": {"tipo": "sobrevivir", "turnos": 5},
		"pista": "Escopeta: dos tiros por turno. El caparazón del Escarabajo (Q) aguanta golpes",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "derribar", "cuantos": 3}],
		"antes": [
			["colonia", "Seis contra tres. Ríndanse."],
			["cigarra", "¡Es una emboscada! Aguanta 5 turnos y la Gran Colonia se cansa."],
			["cigarra", "Arma nueva: la Escopeta, dos disparos por turno y empuja harto de cerca."],
		],
		"despues": [
			["Escarabajo", "Se fueron hacia los valles. Allá abajo hay agua por todas partes."],
			["cigarra", "Fin del capítulo 2. Siguen los Valles."],
		],
	},
	# --- Capítulo 3: Valles. Se suman la Araña y la Abeja; armas nuevas: Metralleta y Dejar TNT ---
	"3-1": {
		"titulo": "Atrapada",
		"mapa": 2, "semilla": 3107, "vida": 100, "segundos": 45,
		"tuyos": [HORMIGA, SALTAMONTES, ARANA], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA], "nivel": 1, "vida_rivales": 70,
		"objetivo": {"tipo": "rescatar", "insecto": ABEJA, "lugar": "bajo"},
		"pista": "Llega hasta la Abeja, en el fondo del valle. La tela de la Araña (Q) te tira lejos",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 6}],
		"antes": [
			["Araña", "Psst. Soy la Araña. Las hormigas tienen atrapada a una abeja allá abajo."],
			["cigarra", "Baja al fondo del valle y llega hasta la Abeja."],
			["cigarra", "Arma nueva: la Metralleta. Muchas balas pequeñas, sin explosión."],
		],
		"despues": [
			["Abeja", "¡Gracias! Me quedo con ustedes."],
			["cigarra", "Dato real: por su peso, la seda de araña es más resistente que el acero."],
		],
	},
	"3-2": {
		"titulo": "Sube la marea",
		"mapa": 2, "semilla": 3215, "vida": 100, "segundos": 40, "agua": 40, "cada": 25,
		"tuyos": [HORMIGA, ARANA, ABEJA], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA], "nivel": 1, "vida_rivales": 70,
		"objetivo": {"tipo": "llegar", "lugar": "cima", "cuantos": 2},
		"pista": "El mar sube cada 25 segundos: lleva a 2 insectos a lo alto antes de que te alcance",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 6}],
		"antes": [
			["cigarra", "En los Valles el mar sube rápido. Lleva a 2 insectos al poste celeste, en lo alto."],
			["Abeja", "Yo vuelo con Q. Llego primero."],
		],
		"despues": [
			["Hormiga", "Por poco nos tapa el agua."],
		],
	},
	"3-3": {
		"titulo": "Puente roto",
		"mapa": 2, "semilla": 3308, "vida": 100, "segundos": 45,
		"tuyos": [ARANA, ABEJA, ESCARABAJO], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, TNT], "nivel": 1, "vida_rivales": 80,
		"objetivo": {"tipo": "llegar", "lugar": "lejos", "cuantos": 2},
		"pista": "Cruza con la tela de la Araña y el vuelo de la Abeja. Dejar TNT abre paso",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 5}],
		"antes": [
			["Escarabajo", "Rompieron el puente. La Gran Colonia está en la otra punta."],
			["cigarra", "Lleva a 2 insectos al poste celeste, al otro lado de la isla."],
			["cigarra", "Arma nueva: Dejar TNT. La pones y tienes unos segundos para alejarte."],
		],
		"despues": [
			["cigarra", "Fin del capítulo 3. Más allá están las Ruinas: casas viejas de concreto."],
		],
	},
	# --- Capítulo 4: Ruinas. Se suma la Luciérnaga; arma nueva: Mina ---
	"4-1": {
		"titulo": "Campo minado",
		"mapa": 3, "semilla": 4103, "vida": 100, "segundos": 45,
		"tuyos": [LUCIERNAGA, HORMIGA, ESCARABAJO], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA], "nivel": 1, "vida_rivales": 70,
		"eventos": [{"tipo": "minas", "turno": 0, "cuantas": 10}],
		"objetivo": {"tipo": "llegar", "lugar": "lejos"},
		"pista": "La Luciérnaga marca las minas que tiene cerca con un rombo amarillo",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 6}],
		"antes": [
			["Luciérnaga", "¡Cuidado! El camino está lleno de minas. Yo las veo con mi luz."],
			["cigarra", "Llega al poste celeste sin volar en pedazos. Camina cerca de la Luciérnaga."],
		],
		"despues": [
			["cigarra", "Dato real: la luz de la luciérnaga casi no da calor. Es luz fría, hecha por una reacción química."],
		],
	},
	"4-2": {
		"titulo": "El refugio",
		"mapa": 3, "semilla": 4209, "vida": 100, "segundos": 40,
		"tuyos": [LUCIERNAGA, ESCARABAJO, ARANA], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, TNT, MINA], "nivel": 1, "vida_rivales": 90,
		"objetivo": {"tipo": "proteger", "turnos": 7, "nombre": "refugio", "material": CONCRETO},
		"pista": "Arma nueva: la Mina. Déjala en el camino de las hormigas",
		"estrellas": [{"tipo": "intacto"}, {"tipo": "sin_bajas"}],
		"antes": [
			["Escarabajo", "Encontramos un refugio de concreto. Que no lo rompan."],
			["cigarra", "Protege el refugio 7 turnos. Arma nueva: la Mina, salta cuando alguien pasa cerca."],
		],
		"despues": [
			["Luciérnaga", "El refugio aguantó. Y vi dónde guardan su comida."],
		],
	},
	"4-3": {
		"titulo": "Sabotaje",
		"mapa": 3, "semilla": 4311, "vida": 100, "segundos": 45,
		"tuyos": [LUCIERNAGA, ARANA, ABEJA], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, TNT, MINA], "nivel": 1, "vida_rivales": 90,
		"objetivo": {"tipo": "destruir", "cuantos": 3, "material": MADERA},
		"pista": "Los depósitos son de madera: una explosión o el fuego los rompen",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 7}],
		"antes": [
			["Luciérnaga", "Ahí están: 3 depósitos de comida de la Gran Colonia."],
			["cigarra", "Rompe los 3 depósitos marcados en rojo. Sin comida, se tienen que ir."],
		],
		"despues": [
			["cigarra", "Fin del capítulo 4. Las hormigas huyeron hacia la nieve... y algo grande salta allá arriba."],
		],
	},
	# --- Capítulo 5: Nevado. Se suma la Libélula; arma nueva: Lanzallamas. Jefe: la Langosta ---
	"5-1": {
		"titulo": "Hielo",
		"mapa": 4, "semilla": 5106, "vida": 100, "segundos": 45,
		"tuyos": [HORMIGA, ESCARABAJO, LUCIERNAGA], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, LANZALLAMAS], "nivel": 1, "vida_rivales": 90,
		"objetivo": {"tipo": "rescatar", "insecto": LIBELULA, "lugar": "lejos", "jaula": true},
		"pista": "El Lanzallamas derrite el hielo. También sirve la bazuca",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 6}],
		"antes": [
			["Hormiga", "¡Hay una libélula encerrada en un cubo de hielo!"],
			["cigarra", "Rompe la jaula de hielo para liberarla. Arma nueva: el Lanzallamas."],
		],
		"despues": [
			["Libélula", "¡Por fin! Llevaba días congelada. Vuelo con ustedes."],
			["cigarra", "Dato real: las libélulas atrapan a casi todas las presas que persiguen. Son de los mejores cazadores del mundo."],
		],
	},
	"5-2": {
		"titulo": "Pista de hielo",
		"mapa": 4, "semilla": 5214, "vida": 70, "segundos": 40,
		"tuyos": [LIBELULA, SALTAMONTES, ESCARABAJO], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, TNT, MINA, LANZALLAMAS], "nivel": 1, "vida_rivales": 100,
		"objetivo": {"tipo": "eliminar"},
		"pista": "En el hielo se resbala: frena antes de la orilla",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 8}],
		"antes": [
			["cigarra", "Aquí el frío cansa: todos tienen menos vida. Y el hielo resbala."],
			["Libélula", "Yo no me resbalo: vuelo."],
		],
		"despues": [
			["Saltamontes", "Oigan... ¿escuchan ese zumbido? Son saltamontes. Muchos."],
		],
	},
	"5-3": {
		"titulo": "La Langosta",
		"mapa": 4, "semilla": 5301, "vida": 100, "segundos": 45,
		"tuyos": [LIBELULA, SALTAMONTES, ESCARABAJO], "rivales": [SALTAMONTES, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, TNT, MINA, LANZALLAMAS], "nivel": 2, "vida_rivales": 90,
		"jefe": {"nombre": "la Langosta", "vida": 300, "escala": 1.8},
		"eventos": [{"tipo": "refuerzos", "turno": 3, "cada": 3, "veces": 2, "tipos": [SALTAMONTES]}],
		"objetivo": {"tipo": "jefe"},
		"pista": "La Langosta tiene 300 de vida. Cada 3 turnos llama a otro saltamontes",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 10}],
		"antes": [
			["langosta", "Antes era un saltamontes como tú. Ahora somos un enjambre."],
			["Saltamontes", "¿Primo?"],
			["cigarra", "Pasa de verdad: cuando los saltamontes se amontonan, cambian de color y de conducta y se vuelven langostas."],
			["cigarra", "Vence a la Langosta. Es grande y aguanta mucho."],
		],
		"despues": [
			["langosta", "Uf... ya estoy más tranquilo. Me vuelvo a mi pasto."],
			["cigarra", "Dato real: un enjambre de langostas puede tener millones de insectos y avanzar decenas de kilómetros en un día."],
			["cigarra", "Fin del capítulo 5. La Reina de la Gran Colonia vive en el Pueblo."],
		],
	},
	# --- Capítulo 6: Pueblo. Se suma la Termita; arma nueva: Ataque aéreo. Jefe final: la Reina ---
	"6-1": {
		"titulo": "Casas de madera",
		"mapa": 5, "semilla": 6105, "vida": 100, "segundos": 45,
		"tuyos": [TERMITA, HORMIGA, ESCARABAJO], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, TNT, MINA, LANZALLAMAS], "nivel": 1, "vida_rivales": 90,
		"objetivo": {"tipo": "llegar", "lugar": "lejos"},
		"pista": "La Termita (Q) se come la madera de frente y se cura con ella",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 5}],
		"antes": [
			["Termita", "¿Casas de madera en el camino? Yo me las como."],
			["cigarra", "Llega al poste celeste. La Termita abre camino comiendo madera."],
		],
		"despues": [
			["cigarra", "Dato real: hay termitas que construyen montículos de varios metros de alto."],
		],
	},
	"6-2": {
		"titulo": "Incendio",
		"mapa": 5, "semilla": 6212, "vida": 100, "segundos": 40,
		"tuyos": [TERMITA, ARANA, LIBELULA], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, TNT, MINA, LANZALLAMAS], "nivel": 1, "vida_rivales": 90,
		"eventos": [{"tipo": "fuego", "turno": 1, "focos": 4}, {"tipo": "fuego", "turno": 3, "focos": 4}],
		"objetivo": {"tipo": "sobrevivir", "turnos": 5},
		"pista": "El fuego pasa de madera en madera: la Termita corta el camino comiéndosela",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "derribar", "cuantos": 2}],
		"antes": [
			["colonia", "Si no se van, quemamos el pueblo."],
			["cigarra", "¡Prendieron fuego! Aguanta 5 turnos. Corta la madera antes de que el fuego llegue a tu equipo."],
		],
		"despues": [
			["Libélula", "Se apagó. La casa de la Reina está aquí cerca: es de metal."],
		],
	},
	"6-3": {
		"titulo": "La Reina",
		"mapa": 5, "semilla": 6309, "vida": 100, "segundos": 45,
		"tuyos": [TERMITA, ABEJA, ESCARABAJO], "rivales": [HORMIGA, HORMIGA, HORMIGA],
		"armas": [BAZUCA, GRANADA, ESCOPETA, METRALLETA, TNT, MINA, LANZALLAMAS, AEREO], "nivel": 2, "vida_rivales": 90,
		"jefe": {"nombre": "la Reina", "vida": 250, "escala": 1.6, "casa_metal": true, "quieto": true},
		"eventos": [{"tipo": "refuerzos", "turno": 2, "cada": 2, "veces": 4, "tipos": [HORMIGA]}],
		"objetivo": {"tipo": "jefe"},
		"pista": "El metal aguanta mucho: el Ataque aéreo y la TNT abren la casa. Cada 2 turnos llegan refuerzos",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 12}],
		"antes": [
			["reina", "Esta isla es de la Gran Colonia. Todas somos una sola familia."],
			["Hormiga", "Una familia que echa a todos los demás."],
			["cigarra", "La Reina está en su casa de metal. Ábrela y véncela. Arma nueva: el Ataque aéreo."],
		],
		"despues": [
			["reina", "Está bien... compartiremos la isla."],
			["Hormiga", "Por fin. Ahora sí, todos caben."],
			["cigarra", "Y así termina esta historia. Esopo dijo que la hormiga trabaja y la cigarra canta... yo prefiero que todos canten."],
		],
	},
}


static func mision(id: String) -> Dictionary:
	return MISIONES.get(id, {})


## Todas las misiones que existen, en orden.
static func orden() -> Array:
	var lista := []
	for c: Dictionary in CAPITULOS:
		lista.append_array(c.misiones)
	return lista


## La misión que viene después, o "" si es la última.
static func siguiente(id: String) -> String:
	var lista := orden()
	var k := lista.find(id)
	return lista[k + 1] if k >= 0 and k + 1 < lista.size() else ""
