extends RefCounted
## Las misiones del modo historia "La Gran Colonia" (ver openspec/changes/modo-historia).
## Cada misión es un diccionario con datos; la lógica está en mision.gd.
##
## - mapa: estilo (0 Llanura ... 5 Pueblo). semilla: la isla es siempre la misma.
## - tuyos / rivales: los insectos de cada lado (igual cantidad). Tú juegas Verde; la Gran Colonia, Café.
## - armas: las que se pueden usar (números de Armas.Arma); el ataque sin arma (F) siempre está.
## - nivel: nivel de los bots (0 Fácil, 1 Normal, 2 Difícil). vida_rivales: % de su vida normal.
## - rivales_orilla: si está, los rivales parten a esa distancia del agua (en bloques).
## - pista: una línea de ayuda que queda a la vista en el cuadro de la misión.
## - objetivo: { tipo: "eliminar" } | { tipo: "ahogar", cuantos } | { tipo: "proteger", turnos }.
## - estrellas: los dos desafíos que dan la 2.ª y la 3.ª estrella (la 1.ª es ganar):
##   { tipo: "sin_bajas" } | { tipo: "turnos", max } | { tipo: "intacto" }.
## - antes / despues: diálogo, líneas [quién, texto]. durante: { turno: [líneas] } al empezar
##   ese turno tuyo. Quién: "cigarra" (narra), un nombre de insecto tuyo, o "colonia".

const BAZUCA := 0

const CAPITULOS := [
	{"numero": 1, "mapa": 0, "titulo": "Llanura", "misiones": ["1-1", "1-2", "1-3"]},
	{"numero": 2, "mapa": 1, "titulo": "Colinas", "misiones": []},
	{"numero": 3, "mapa": 2, "titulo": "Valles", "misiones": []},
	{"numero": 4, "mapa": 3, "titulo": "Ruinas", "misiones": []},
	{"numero": 5, "mapa": 4, "titulo": "Nevado", "misiones": []},
	{"numero": 6, "mapa": 5, "titulo": "Pueblo", "misiones": []},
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
			["cigarra", "Camina con W A S D y mira con el mouse. Bazuca: mantén el clic para cargar y suelta. Pegado a un rival, F y clic."],
		],
		"durante": {
			2: [["cigarra", "Con Q usas la habilidad de tu insecto. La Hormiga cava un túnel: sirve para esconderse."]],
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
		"pista": "Patada: pégate a un rival, F y clic. Ponte del lado de tierra para mandarlo al mar",
		"estrellas": [{"tipo": "sin_bajas"}, {"tipo": "turnos", "max": 8}],
		"antes": [
			["Saltamontes", "Mi patada los manda lejos: más de 8 bloques. ¡Y esas hormigas están paradas en la orilla!"],
			["cigarra", "Bota a 2 al agua. Con el Saltamontes, pégate a un rival y aprieta F y clic: es su ataque sin arma."],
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
		"objetivo": {"tipo": "proteger", "turnos": 6},
		"estrellas": [{"tipo": "intacto"}, {"tipo": "sin_bajas"}],
		"antes": [
			["Hormiga", "¡Vienen por el hormiguero!"],
			["cigarra", "Los bloques marcados en amarillo son el hormiguero. Si lo rompen entero, se pierde."],
			["cigarra", "Aguanta 6 turnos. Y ojo con tus propios bazucazos: también rompen bloques."],
		],
		"despues": [
			["Hormiga", "El hormiguero sigue en pie."],
			["Saltamontes", "La Gran Colonia se fue hacia los cerros. Vamos tras ella."],
			["cigarra", "Así termina el capítulo 1. Las Colinas vienen pronto."],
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
