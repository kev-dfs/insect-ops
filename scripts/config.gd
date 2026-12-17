extends RefCounted
## Todos los números del juego, en un solo lugar.

# Mapa
static var ANCHO := 32     # bloques de lado
const ALTO := 16           # espacio máximo hacia arriba
const NIVEL_AGUA := 0.5    # altura de la superficie del agua

# Terreno y agua de la partida
static var ESTILO_MAPA := 1          # índice de NOMBRES_MAPA
const NOMBRES_MAPA := ["Llanura", "Colinas", "Valles", "Ruinas", "Nevado", "Pueblo", "Al azar"]
static var TNT_ENTERRADA := false
static var AGUA_DESDE := 0.0         # segundos de partida en que sube el agua; 0: nunca
static var AGUA_CADA := 60.0         # segundos entre un nivel y el siguiente
const AGUA_AUTO := -1                 # en las reglas: "automático", según jugadores, insectos y vida
static var SUBITA_DESDE := 0.0        # segundos de partida en que llega la muerte súbita; 0: nunca
const SUBITA_VIDA := 1

# Por material, en el orden de Mapa: aire, pasto, tierra, piedra, arena, concreto, TNT,
# hielo, madera, goma, metal.
const DEJA_PASAR := [1.0, 0.5, 0.5, 0.25, 0.75, 0.0, 1.0, 0.75, 0.5, 0.5, 0.0]   # parte del daño que lo atraviesa

# TNT
const TNT_DANO := 55   # más que la bazuca (50): hay que acercarse a dejarla, y son pocas
const TNT_ALCANCE := 3.5
const TNT_MECHA := 0.28          # segundos entre una explosión y la siguiente
# Cada TNT de una cadena pega un 20 % más que la primera, hasta el doble.
const TNT_CADENA_EXTRA := 0.2
const TNT_CADENA_TOPE := 1.0
# La TNT lanza más que la bazuca y hacia arriba, y en una cadena los empujones se suman.
const TNT_EMPUJE := 14.0         # velocidad que da a quemarropa
const TNT_ELEVACION := 1.3       # cuánto hacia arriba por cada 1 hacia el lado
const TNT_VEL_TOPE := 17.0       # máximo que junta una cadena

# Balas que aguanta cada tipo de bloque
const BALAS_ARENA := 2
const BALAS_CONCRETO := 10
const BALAS_TIERRA := 3
const BALAS_PASTO := 3
const BALAS_PIEDRA := 5
const BALAS_HIELO := 2
const BALAS_MADERA := 4
const BALAS_GOMA := 6
const BALAS_METAL := 20

# Lo que hace distinto a cada material
const HIELO_FRENO := 4.0           # cuánto cambia la velocidad por segundo sobre hielo
const GOMA_REBOTE := 0.7           # parte de la velocidad que devuelve
const GOMA_VEL_MIN := 6.0          # más lento que esto, ya no rebota
const FUEGO_DANO := 10             # por turno, al que lo está tocando

# Armas
const BAZUCA_CRATER := 2.0      # radio del hueco, en bloques
const METRALLETA_BALAS := 24
const METRALLETA_DURACION := 1.5

# Insectos (el orden es: libélula, saltamontes, hormiga, escarabajo, termita, abeja, araña, luciérnaga).
# Los nuevos van al final para no cambiar el número de los primeros.
enum Tipo { LIBELULA, SALTAMONTES, HORMIGA, ESCARABAJO, TERMITA, ABEJA, ARANA, LUCIERNAGA }
const NOMBRES := ["Libélula", "Saltamontes", "Hormiga", "Escarabajo", "Termita", "Abeja", "Araña", "Luciérnaga"]
const VIDA := [80, 100, 100, 125, 90, 70, 100, 70]
static var POR_EQUIPO := 3      # insectos por jugador (1 a 4)
static var VIDA_BASE := 100      # las VIDA de arriba son el porcentaje de esta
# 12 colores para 8 jugadores: así siempre quedan libres y cambiar uno no le cambia el color a otro.
const PALETA_NOMBRES := ["Rojo", "Amarillo", "Morado", "Blanco", "Naranjo", "Rosado", "Negro", "Turquesa",
	"Verde", "Azul", "Café", "Gris"]
const PALETA_COLORES := [Color(0.88, 0.22, 0.18), Color(1.0, 0.78, 0.10), Color(0.58, 0.26, 0.82),
	Color(0.95, 0.95, 0.95), Color(1.0, 0.47, 0.05), Color(1.0, 0.50, 0.74), Color(0.20, 0.20, 0.23),
	Color(0.10, 0.85, 0.80), Color(0.18, 0.62, 0.20), Color(0.20, 0.42, 0.95), Color(0.55, 0.33, 0.16),
	Color(0.56, 0.59, 0.64)]
# El nombre y el color de cada jugador, según lo que eligió (ver usar_colores).
static var NOMBRES_EQUIPO: Array = PALETA_NOMBRES.duplicate()
static var COLORES_EQUIPO: Array = PALETA_COLORES.duplicate()

# Movimiento (en bloques y segundos)
const VEL_CAMINAR := 2.0
const CORRER := 1.8              # con Shift camina 1,8 veces más rápido (3,6 bloques por segundo)…
const ALIENTO := 2.5             # …mientras le quede aliento: segundos de correr por turno
const VEL_SALTO := 7.0          # alcanza para subir 1 bloque
const GRAVEDAD := 20.0
const CAIDA_SIN_DANO := 3       # bloques
const DANO_POR_BLOQUE := 10

# Al empezar nadie parte a menos de estos bloques del agua (un bazucazo empuja unos 6)
const ORILLA_MARGEN := 7
const SEPARACION_MINIMA := 6.0     # antes de acercarlos más que esto, se achica el margen

# Bazuca
const BAZUCA_DANO := 50            # en impacto directo
const BAZUCA_ALCANCE_DANO := 3.0   # a esta distancia ya no daña
const BAZUCA_EMPUJE := 10.0        # velocidad que da un impacto directo
const BAZUCA_VEL_MIN := 7.0        # sin cargar
const BAZUCA_VEL_MAX := 20.0       # con carga completa: unos 20 bloques en plano
const BAZUCA_TIEMPO_CARGA := 1.5   # segundos hasta la carga completa
const BAZUCA_ELEVACION := 0.35     # el tiro sale un poco más arriba que la mirada

# Metralleta
const METRALLETA_DANO := 2
const METRALLETA_DISPERSION := 0.05  # radianes
const METRALLETA_ALCANCE := 15.0     # bloques
# En el orden de Armas.Arma: bazuca, metralleta, TNT, granada, escopeta, mina, lanzallamas, aéreo,
# espina, ramazo.
static var ARMAS_ACTIVAS := [true, true, true, true, true, true, true, true, true, true, true, true, true]
# Armas que ya no se eligen (se pisaban con otras): Dejar TNT (2), Escopeta (4) y Espina (8). Siguen
# en el código para no mover los números de las demás; la TNT sigue escondida en el mapa.
const RETIRADAS := [2, 4, 8]
const USOS_NORMALES := [-1, -1, 3, 4, 4, 2, 2, 1, 3, -1, 2, 2, 2]   # por jugador y por partida; -1: sin límite
static var ARMAS_USOS: Array = USOS_NORMALES.duplicate()   # los de esta partida (se eligen en "La partida")

# Espina: tiro recto y certero. Menos que la bazuca (no explota ni rompe), pero llega lejos y no falla.
const ESPINA_DANO := 35
const ESPINA_ALCANCE := 40.0
const ESPINA_EMPUJE := 4.0

# Ramazo: golpe con un palo al que está pegado. Quita poco, pero lo lanza como la patada del saltamontes.
const RAMAZO_DANO := 15
const RAMAZO_EMPUJE := 11.0      # un poco más que la bazuca; con 17 botaba a todos de un golpe
const RAMAZO_ELEVACION := 0.6   # cuánto hacia arriba por cada 1 hacia el lado

# Granada
const GRANADA_DANO := 45
const GRANADA_ALCANCE_DANO := 3.0
const GRANADA_CRATER := 2.0
const GRANADA_MECHA := 3.0          # segundos hasta que explota
# Piña: se lanza como la granada; estalla chico y suelta semillas que estallan solas.
const PINA_DANO := 20
const PINA_ALCANCE_DANO := 2.5
const PINA_CRATER := 1.4
const PINA_SEMILLAS := 5
const SEMILLA_DANO := 15
const SEMILLA_ALCANCE_DANO := 2.5
const SEMILLA_CRATER := 1.0
const SEMILLA_MECHA := 1.1
const SEMILLA_VEL := 2.6
# Gota de rocío: vuela como el cohete; no daña, empuja y apaga el fuego.
const GOTA_ALCANCE := 3.5
const GOTA_EMPUJE := 15.0
const GOTA_APAGA := 3.5
# Hormiga kamikaze: camina sola en línea recta y explota.
const KAMIKAZE_VEL := 3.2
const KAMIKAZE_TIEMPO := 7.0
const KAMIKAZE_DANO := 45
const KAMIKAZE_ALCANCE_DANO := 3.0
const KAMIKAZE_CRATER := 2.0
const GRANADA_REBOTE := 0.45        # parte de la velocidad que conserva al rebotar
const GRANADA_VEL_MIN := 4.0
const GRANADA_VEL_MAX := 17.0

# Escopeta: dos tiros por turno
const ESCOPETA_DANO := 25
const ESCOPETA_ALCANCE := 8.0
const ESCOPETA_EMPUJE := 7.0

# Mina
const MINA_DANO := 45
const MINA_ALCANCE := 3.0
const MINA_SENSOR := 1.4            # a esta distancia salta
const MINA_ARMADO := 2.0            # segundos desde que se deja hasta que se arma (antes de la retirada)

# Lanzallamas
const LLAMA_DANO := 35              # en total, al que aguanta todo el chorro
const LLAMA_DURACION := 3.0         # segundos que dura el chorro
const LLAMA_PULSOS := 5             # quemadas del chorro: cada una daña, empuja, suena y muestra el número a la vez
const LLAMA_EMPUJE := 3.0           # velocidad del empujón suave de cada quemada
const LLAMA_ALCANCE := 5.0
const LLAMA_APERTURA := 0.42        # radianes a cada lado

# Ataque aéreo
const AEREO_BOMBAS := 5
const AEREO_SEPARACION := 2.5       # bloques entre una bomba y la siguiente
const AEREO_DANO := 35
const AEREO_TOPE := 60              # lo más que un ataque le quita a un mismo insecto
const AEREO_ALCANCE_DANO := 2.8
const AEREO_CRATER := 1.8
const AEREO_ALTURA := 22.0          # por donde pasa el avión
const AEREO_ENTRADA := 35.0         # bloques antes del blanco donde aparece el avión (y suelta desde ahí)
const AEREO_VELOCIDAD := 11.0

# Ataque sin arma de cada insecto, en el orden de Tipo
const NOMBRES_ATAQUE := ["Picada", "Patada", "Mordida", "Cornada", "Mordisco", "Aguijón", "Atrapar", "Chispazo"]
const ATAQUE_DANO := [30, 15, 35, 25, 20, 10, 15, 20]
const ATAQUE_EMPUJE := [6.0, 16.0, 4.0, 11.0, 4.0, 3.0, 0.0, 5.0]
const ATAQUE_ELEVACION := [0.2, 0.8, 0.4, 1.4, 0.4, 0.3, 0.0, 0.6]   # cuánto hacia arriba por cada 1 hacia el lado
const ATAQUE_ALCANCE := 1.8
const PICADA_BAJA := 4.0            # la libélula alcanza a quien está hasta aquí abajo

# Dejar TNT
const TNT_PONER_ALCANCE := 4.0     # a cuántos bloques se puede dejar
const TNT_CAIDA := 0.08            # segundos que demora en bajar cada bloque

# Explosión del que queda fuera en tierra
const MUERTE_DANO := 25
const MUERTE_ALCANCE := 2.5
const MUERTE_CRATER := 1.8         # hueco que hace en tierra (casi como una granada: que se note)
const MUERTE_ESPERA := 1.0         # segundos entre que cae y explota (la cámara alcanza a llegar)
const MUERTE_PACIENCIA := 4.0      # si no termina de caer, explota igual

# Turnos
static var TURNO_SEGUNDOS := 30.0
const RETIRADA_SEGUNDOS := 3.0
const PAUSA_ENTRE_TURNOS := 1.5

# Habilidades
const NOMBRES_HABILIDAD := ["Volar", "Gran salto", "Fuerza de hormiga", "Cerrar caparazón", "Roer", "Vuelo rasante",
	"Tela", "Destello"]
# Insectos nuevos (ver habilidades_nuevas.gd)
const ROER_LARGO := 6              # bloques blandos que se come al frente
const ROER_CURA := 3               # vida por cada bloque de madera
const ROER_CURA_TOPE := 15         # lo más que se cura en un turno
const RASANTE_LARGO := 8.0         # bloques que avanza la abeja
const RASANTE_VEL := 7.0
const TELA_LARGO := 10.0           # hasta dónde llega el hilo de la araña
const TELA_VEL := 12.0
const DESTELLO_ALCANCE := 8.0
const DESTELLO_MENOS := 10.0       # segundos menos del próximo turno del encandilado
const TURNO_MINIMO := 5.0
const VENENO_DANO := 5             # al empezar cada turno envenenado
const VENENO_TURNOS := 3
const MORDISCO_BALAS := 3          # lo que triza cada bloque alrededor del rival
const CHISPAZO_ALCANCE := 2        # bloques alrededor del rival donde prende la madera
const LUZ_ALCANCE := 10.0          # la luciérnaga muestra minas y TNT a esta distancia
const VUELO_SEGUNDOS := 3.0
const VUELO_VEL := 5.0
const GRAN_SALTO_VEL := 15.9      # sube un poco más de 6 bloques
const GRAN_SALTO_AVANCE := 5.0    # llega a unos 8 bloques de largo
const TUNEL_LARGO := 5
const TUNEL_TOPE := 10     # si el cerro es más ancho, sigue hasta salir (hasta 10) para no quedar enterrada
const TUNEL_VEL := 4.0

# Bot, por nivel: Fácil, Normal, Difícil
const NIVELES := ["Fácil", "Normal", "Difícil"]
const BOT_ERROR_ANGULO := [0.045, 0.022, 0.006]      # radianes
const BOT_ERROR_CARGA := [0.025, 0.012, 0.004]
const BOT_ERROR_METRALLETA := [0.45, 0.25, 0.08]     # bloques
const BOT_USA_HABILIDAD := [0.0, 0.6, 1.0]           # probabilidad de moverse con su habilidad


## `elegidos`: el color (número de la paleta) de cada jugador, en orden.
static func usar_colores(elegidos: Array) -> void:
	var orden := elegidos.duplicate()
	for k in PALETA_NOMBRES.size():
		if not k in orden:
			orden.append(k)
	NOMBRES_EQUIPO = orden.map(func(k: int) -> String: return PALETA_NOMBRES[k])
	COLORES_EQUIPO = orden.map(func(k: int) -> Color: return PALETA_COLORES[k])


## Daño a los bloques, con la bala como unidad: una explosión le hace a un bloque
## las balas que equivalen a su daño a un insecto (bazuca 50 = 25 balas), menos
## mientras más lejos. El bloque aguanta lo que diga BALAS_*.
static func balas_de(dano: int) -> int:
	return dano / METRALLETA_DANO


## ¿Se puede usar esa arma en esta partida?
static func activa(arma: int) -> bool:
	return arma < ARMAS_ACTIVAS.size() and ARMAS_ACTIVAS[arma] and not arma in RETIRADAS


static func vida_de(tipo: int) -> int:
	return maxi(1, roundi(VIDA[tipo] * VIDA_BASE / 100.0))


## Lado del mapa según cuántos insectos juegan: unos 392 bloques por insecto.
static func lado_para(insectos: int) -> int:
	return clampi(roundi(sqrt(insectos * 392.0) / 8.0) * 8, 48, 112)


## Cuánto dura más o menos una partida, en segundos. Medido con partidas enteras de bots (3 insectos
## de 100): se quitan ~30 de vida por turno y cada turno toma ~12 s entre personas y bots. Así,
## 2 jugadores ≈ 4 min, 4 ≈ 8 min y 6 ≈ 12 min.
static func duracion_estimada(jugadores: int, insectos: int, vida: int) -> float:
	return jugadores * insectos * vida / 30.0 * 12.0


## Cuándo sube el agua (o llega la muerte súbita) en "automático": el agua, a un 40 % de la partida,
## para que importe en la segunda mitad; la muerte súbita, cerca del final, para cortar la que se alarga.
static func agua_auto(jugadores: int, insectos: int, vida: int, subita := false) -> int:
	var parte := 0.85 if subita else 0.4
	return clampi(snappedi(roundi(duracion_estimada(jugadores, insectos, vida) * parte), 30), 60, 900)
