extends RefCounted
## Dibuja por código las texturas pixeladas de los bloques (arte propio).
## Una columna por cara de cada material. Filas: sano, trizado, muy trizado.

const LADO := 16
const COLUMNAS := 13
const FILAS := 3

enum { PASTO_ARRIBA, PASTO_LADO, TIERRA, PIEDRA, ARENA, CONCRETO, TNT, HIELO, MADERA, GOMA, METAL,
	NIEVE, NIEVE_LADO }


static func crear_atlas() -> ImageTexture:
	var img := Image.create(LADO * COLUMNAS, LADO * FILAS, false, Image.FORMAT_RGBA8)
	var azar := RandomNumberGenerator.new()
	azar.seed = 7
	for columna in COLUMNAS:
		var base := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
		# Cuánto baja el pasto por el costado en cada columna de píxeles.
		var fleco: Array[int] = []
		for x in LADO:
			fleco.append(azar.randi_range(2, 5))
		for y in LADO:
			for x in LADO:
				var color: Color
				match columna:
					PASTO_ARRIBA:
						color = Color(0.36, 0.68, 0.24)
					PASTO_LADO:
						color = Color(0.34, 0.63, 0.22) if y < fleco[x] else Color(0.56, 0.38, 0.23)
					TIERRA:
						color = Color(0.56, 0.38, 0.23)
					ARENA:
						color = Color(0.90, 0.80, 0.52)
					CONCRETO:
						# Placas claras con juntas y remaches.
						color = Color(0.74, 0.75, 0.74)
						if x == 0 or y == 0 or y == 8:
							color = Color(0.50, 0.51, 0.52)
						elif (x == 3 or x == 12) and (y == 3 or y == 12):
							color = Color(0.40, 0.41, 0.43)
					TNT:
						color = _pixel_tnt(x, y)
					HIELO:
						# Celeste con brillos en diagonal.
						color = Color(0.66, 0.86, 0.97)
						if (x + y) % 11 < 2 and x > 2 and y > 2:
							color = Color(0.94, 0.98, 1.0)
						elif x == 0 or y == 0:
							color = Color(0.52, 0.74, 0.90)
					MADERA:
						# Tablas horizontales con las uniones alternadas.
						color = Color(0.72, 0.50, 0.26) if (y / 4) % 2 == 0 else Color(0.66, 0.45, 0.23)
						if y % 4 == 0 or x == (5 if (y / 4) % 2 == 0 else 12):
							color = Color(0.42, 0.27, 0.13)
					GOMA:
						# Negra con franjas verde limón en zigzag.
						color = Color(0.17, 0.18, 0.20)
						if (y + absi(x % 8 - 4)) % 8 < 2:
							color = Color(0.62, 0.88, 0.14)
					METAL:
						# Plancha oscura azulada, con bordes y remaches.
						color = Color(0.34, 0.40, 0.50)
						if x == 0 or y == 0 or x == 15 or y == 15:
							color = Color(0.20, 0.24, 0.31)
						elif (x == 2 or x == 13) and (y == 2 or y == 13):
							color = Color(0.72, 0.78, 0.86)
						elif (x + y) % 8 == 0:
							color = Color(0.45, 0.52, 0.63)
					NIEVE:
						color = Color(0.93, 0.95, 0.98)
					NIEVE_LADO:
						color = Color(0.91, 0.93, 0.97) if y < fleco[x] else Color(0.56, 0.38, 0.23)
					_:
						color = Color(0.54, 0.55, 0.58)
				var ruido := azar.randf_range(-0.09, 0.09) * (0.4 if columna >= ARENA else 1.0)
				if columna < ARENA and azar.randf() < 0.08:
					ruido -= 0.10
				base.set_pixel(x, y, color.lightened(ruido) if ruido > 0 else color.darkened(-ruido))
		for fila in FILAS:
			var copia: Image = base.duplicate()
			if fila > 0:
				_trizar(copia, fila * 3, 11 + columna)
			img.blit_rect(copia, Rect2i(0, 0, LADO, LADO), Vector2i(columna * LADO, fila * LADO))
	return ImageTexture.create_from_image(img)


# Cartucho rojo con una franja blanca que dice TNT.
static func _pixel_tnt(x: int, y: int) -> Color:
	if y >= 5 and y <= 10:
		var letras := ["111.1..1.111", ".1..11.1..1.", ".1..1.11..1.", ".1..1..1..1."]
		if y >= 6 and y <= 9 and x >= 2 and x < 14 and letras[y - 6][x - 2] == "1":
			return Color(0.08, 0.06, 0.06)
		return Color(0.96, 0.94, 0.86)
	return Color(0.86, 0.16, 0.10) if x % 4 != 0 else Color(0.62, 0.08, 0.06)


static func _trizar(img: Image, grietas: int, semilla: int) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	for g in grietas:
		var p := Vector2i(azar.randi_range(4, 11), azar.randi_range(4, 11))
		for paso in 8:
			if p.x < 0 or p.x >= LADO or p.y < 0 or p.y >= LADO:
				break
			img.set_pixelv(p, img.get_pixelv(p).darkened(0.6))
			p += Vector2i(azar.randi_range(-1, 1), azar.randi_range(-1, 1))
