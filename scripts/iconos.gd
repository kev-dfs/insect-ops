extends RefCounted
## Íconos pixelados de 12 × 12, dibujados por código (arte propio, como texturas.gd).
## Los usan el selector de armas y el historial. Se muestran sin suavizado:
##     var r := TextureRect.new(); Iconos.poner(r, "bazuca", 36)

const LADO := 12

const PALETA := {
	"k": Color(0.08, 0.09, 0.11), "G": Color(0.36, 0.39, 0.44), "g": Color(0.62, 0.66, 0.72),
	"w": Color(0.95, 0.95, 0.92), "r": Color(0.86, 0.2, 0.14), "o": Color(1.0, 0.55, 0.1),
	"y": Color(1.0, 0.85, 0.2), "b": Color(0.55, 0.36, 0.2), "B": Color(0.2, 0.45, 0.9),
	"c": Color(0.55, 0.85, 1.0), "v": Color(0.36, 0.6, 0.24), "V": Color(0.22, 0.4, 0.14),
}

const DIBUJOS := {
	"bazuca": [
		"", "", "..........o.", ".........ooy", "kkkkkkkkkkoo", "GgggggggggGk",
		"GgggggggggGk", "kkkkkkkkkkkk", "...kG.......", "...kG.......",
	],
	"metralleta": [
		"", "", ".kkkkkkkkkk.", "kGGGGGGGGGGy", "kggggggggGk.", ".kkkkGGkkk..",
		"....kGk.....", "....kGk.....", "...kGGk.....",
	],
	"tnt": [
		".......y....", "......o.....", ".....k......", ".kkkkkkkkkk.", ".krrrrrrrrk.", ".krrrrrrrrk.",
		".kwwwwwwwwk.", ".kwkkwkwkkk.", ".kwwwwwwwwk.", ".krrrrrrrrk.", ".krrrrrrrrk.", ".kkkkkkkkkk.",
	],
	"granada": [
		"......gg....", ".....g..g...", "....kGGk....", "...kvvvvk...", "..kvvVvvvk..", "..kvvvvvvk..",
		"..kvVvvvVk..", "..kvvvvvvk..", "...kvvvvk...", "....kkkk....",
	],
	"escopeta": [
		"", "", "", "kkkkkkkkk...", "GGGGGGGGGk..", "gggggggggbk.", "kkkkkkkkkbbk",
		"........kbbk", ".........kbk", "..........k.",
	],
	"espina": [
		"", "", "...........w", "..........wg", ".........wg.", "........vg..", ".......vV...", "......vV....",
		".....vV.....", "....vV......", "...vV.......", "..VV........",
	],
	"ramazo": [
		"..........bb", ".........bbb", "........bbb.", ".......bbb..", "......bbbv..", ".....bbb.vv.",
		"....bbb.....", "...bbb......", "..bbb.......", ".kbb........", "kkb.........",
	],
	"pina": [
		".....vv.....", "....vVVv....", ".....vv.....", "...kkkkkk...", "..kbobobok..", "..kobobobk..",
		"..kbobobok..", "..kobobobk..", "..kbobobok..", "...kkkkkk...",
	],
	"rocio": [
		".....c......", "....cc......", "....cBc.....", "...cBBBc....", "..cBwBBBc...", "..cBwBBBc...",
		"..cBBBBBc...", "...cBBBc....", "....ccc.....", "", "..vVVVVVv...", ".vV.....Vv..",
	],
	"kamikaze": [
		"......y.....", "......o.....", ".....rrr....", ".....rrr....", "", "GG..GGG..GGG",
		"GG.GGGGG.GGG", "..G.GGG.GGG.", ".G..G.G.G.G.", "G..G..G..G..",
	],
	"mina": [
		"", "", ".....rr.....", ".....rr.....", ".....kk.....", "...kkGGkk...", "..kGggggGk..",
		".kGggggggGk.", "kkkkkkkkkkkk", "kGGGGGGGGGGk", "kkkkkkkkkkkk",
	],
	"llamas": [
		".....y......", "....yy......", "....yo...y..", "...yoo..yy..", "..yoooy.yo..", "..yorooyoo..",
		".yoorrooroy.", ".yorrrrrroy.", ".yorryyrroy.", "..yoryyroy..", "...yoooyy...", "....yyyy....",
	],
	"aereo": [   # un abejorro y la abejita que lanza
		"....ww.ww...", "...wwwwwww..", "....wwwww...", "..kyykyykk..", ".kyykyykkkk.", ".kyykyykkwk.",
		"..kyykyykk..", "...k..k.k...", "......w.....", ".....kyk....", ".....yky....", "......k.....",
	],
	"picada": [
		".....cc.....", ".....cc.....", ".....cc.....", ".....cc.....", ".....cc.....", "..c..cc..c..",
		"..cc.cc.cc..", "...cccccc...", "....cccc....", ".....cc.....",
	],
	"patada": [
		"", "...bbbb.....", "...bbbb.....", "...bbbb.....", "...bbbb.....", "...bbbb.....",
		"...bbbbbbb..", "...bbbbbbbb.", "...kkkkkkkk.",
	],
	"mordida": [
		"", "..rrrrrrrr..", ".rwrwrwrwrr.", ".r.w.w.w..r.", ".r........r.", ".r........r.",
		".r..w.w.w.r.", ".rrwrwrwrwr.", "..rrrrrrrr..",
	],
	"cornada": [
		"..........y.", ".........yy.", "........yy..", ".......yyy..", "......yyy...", ".....yyyy...",
		"....yyyy....", "...yyyyy....", "..yyyyyy....", "..ggggggg...", "..GGGGGGG...",
	],
	# Insectos nuevos: ataques sin arma y efectos de varios turnos.
	"mordisco": [
		"", "..bbbbbbbb..", ".bwbwbwbwbb.", ".b.w.w.w..b.", ".b...gg...b.", ".b..gGGg..b.",
		".b..w.w.w.b.", ".bbwbwbwbwb.", "..bbbbbbbb..",
	],
	"aguijon": [
		"y.y.........", ".yky........", "y.kky.......", "...kyy......", "....kyy.....", ".....kyy....",
		"......kyy...", ".......kyk..", "........kk..", ".........vv.", "..........v.",
	],
	"atrapar": [
		"w....w....w.", ".w...w...w..", "..w..w..w...", "...wwwww....", "wwwwkkkwwwww", "...wwwww....",
		"..w..w..w...", ".w...w...w..", "w....w....w.",
	],
	"chispazo": [
		"......y.....", ".....yy.....", "....yyw.....", "...yyw......", "..yyyyyyy...", "......wyy...",
		".....wyy....", "....yyy.....", "....yy......", "...y........",
	],
	"veneno": [
		"....vvvv....", "...vVVVVv...", "..vVvvvvVv..", "..vvkvvkvv..", "..vvkvvkvv..", "...vvvvvv...",
		"....vkkv....", "...v.vv.v...", "..v..vv..v..", "", "..vvvvvvvv..",
	],
	"pegado": [
		"w...w...w...", ".w..w..w....", "..w.w.w.....", "wwwwkwwww...", "..w.w.w.....", ".w..w..w....",
		"w...w...w...", "", "..kkkk......", ".kGGGGk.....", ".kkkkkk.....",
	],
	"destello": [
		".....y......", "..y..y..y...", "...y.y.y....", "....yyy.....", "yyyyywyyyyy.", "....yyy.....",
		"...y.y.y....", "..y..y..y...", ".....y......",
	],
	"calavera": [
		"...wwwwww...", "..wwwwwwww..", ".wwwwwwwwww.", ".wwkkwwkkww.", ".wwkkwwkkww.", ".wwwwkkwwww.",
		"..wwwwwwww..", "...wkwkwkw..", "...wwwwwww..",
	],
	"gota": [
		".....B......", ".....B......", "....BBB.....", "....BBB.....", "...BBcBB....", "..BBcBBBB...",
		"..BcBBBBB...", "..BBBBBBB...", "...BBBBB....", "....BBB.....",
	],
	"caida": [
		".....ww.....", ".....ww.....", ".....ww.....", ".....ww.....", "..w..ww..w..", "..ww.ww.ww..",
		"...wwwwww...", "....wwww....", ".....ww.....", "", "gggggggggggg", "GGGGGGGGGGGG",
	],
	"ola": [
		"", "..cc....cc..", ".cBBc..cBBc.", "cBBBBccBBBBc", "BBBBBBBBBBBB", "",
		"..cc....cc..", ".cBBc..cBBc.", "cBBBBccBBBBc", "BBBBBBBBBBBB",
	],
	"habilidad": [
		"......yy....", ".....yy.....", "....yy......", "...yyyyyy...", "......yy....", ".....yy.....",
		"....yy......", "...yy.......", "..y.........",
	],
	# Del menú principal.
	"engranaje": [
		"...g.gg.g...", "..gggggggg..", ".gggggggggg.", "..ggg..ggg..", "gggg....gggg", "ggg......ggg",
		"ggg......ggg", "gggg....gggg", "..ggg..ggg..", ".gggggggggg.", "..gggggggg..", "...g.gg.g...",
	],
	"apagar": [
		".....gg.....", ".....gg.....", "..g..gg..g..", ".gg..gg..gg.", "gg...gg...gg", "gg........gg",
		"gg........gg", "gg........gg", ".gg......gg.", "..gg....gg..", "...gggggg...",
	],
	"bandera": [
		"..g.........", "..gyyyyyy...", "..gyyyyyyy..", "..gyyyyyy...", "..gyyyyy....", "..g.........",
		"..g.........", "..g.........", "..g.........", "..g.........", ".ggg........", "ggggg.......",
	],
	"diana": [
		"....rrrr....", "..rrwwwwrr..", ".rwwrrrrwwr.", ".rwrwwwwrwr.", "rwrwwrrwwrwr", "rwrwrrrrwrwr",
		"rwrwrrrrwrwr", "rwrwwrrwwrwr", ".rwrwwwwrwr.", ".rwwrrrrwwr.", "..rrwwwwrr..", "....rrrr....",
	],
	"antena": [
		"..B......B..", ".B..B..B..B.", ".B.B....B.B.", ".B.B.cc.B.B.", ".B..cwwc..B.", "....cwwc....",
		".....kk.....", ".....kk.....", "....kGGk....", "...kGGGGk...", "..kkkkkkkk..",
	],
	"explosion": [
		"y....y....y.", ".y...o...y..", "..y.ooo.y...", "...ooyoo....", ".ooyywyyoo..", "ooyywwwyyoo.",
		".ooyywyyoo..", "...ooyoo....", "..y.ooo.y...", ".y...o...y..", "y....y....y.",
	],
	"fallo": [
		"", "..g......g..", "...g....g...", "....g..g....", ".....gg.....", ".....gg.....",
		"....g..g....", "...g....g...", "..g......g..",
	],
	"cara_enojada": [
		"...kkkkkk...", "..krrrrrrk..", ".krrrrrrrrk.", "krkkrrrrkkrk", "krrkwrrwkrrk", "krrrkrrkrrrk",
		"krrrrrrrrrrk", "krrrkkkkrrrk", ".krkrrrrkrk.", "..krrrrrrk..", "...kkkkkk...",
	],
	"cara_risa": [
		"...kkkkkk...", "..kyyyyyyk..", ".kyyyyyyyyk.", "kyykyyyykyyk", "kykykyykykyk", "kyyyyyyyyyyk",
		"kykkkkkkkkyk", "kykwwwwwwkyk", ".kykrrrrkyk.", "..kykkkkyk..", "...kkkkkk...",
	],
	"pensando": [
		"..wwwwwwww..", ".wwwwwwwwww.", "wwwwwwwwwwww", "wwkwwkwwkwww", "wwwwwwwwwwww", ".wwwwwwwwww.",
		"..wwwwwwww..", "...ww.......", "....ww......", "......w.....", ".......w....",
	],
	"trofeo": [
		"..yyyyyyyy..", "yyywyyyyyyyy", "y.ywyyyyyy.y", "y.ywyyyyyy.y", ".yyyyyyyyyy.", "...yyyyyy...",
		"....oyyo....", ".....oo.....", ".....oo.....", "...kyyyyk...", "..kkkkkkkk..",
	],
	"candado": [
		"....gggg....", "...g....g...", "...g....g...", "...g....g...", "..kkkkkkkk..", "..kGGGGGGk..",
		"..kGGkkGGk..", "..kGGkkGGk..", "..kGGGGGGk..", "..kkkkkkkk..",
	],
}

# Arma (en el orden de Armas.Arma) -> ícono. El ataque sin arma depende del insecto.
const DE_ARMA := ["bazuca", "metralleta", "tnt", "granada", "escopeta", "mina", "llamas", "aereo", "espina", "ramazo",
	"pina", "rocio", "kamikaze"]
const DE_CUERPO := ["picada", "patada", "mordida", "cornada", "mordisco", "aguijon", "atrapar", "chispazo"]
# Causa de daño del registro -> ícono.
const DE_CAUSA := {"bazuca": "bazuca", "metralleta": "metralleta", "tnt": "tnt", "muerte": "explosion",
	"granada": "granada", "escopeta": "escopeta", "llamas": "llamas", "aereo": "aereo", "mina": "mina", "espina": "espina", "ramazo": "ramazo",
	"pina": "pina", "gota": "rocio", "kamikaze": "kamikaze",
	"picada": "picada", "patada": "patada", "mordida": "mordida", "cornada": "cornada", "caida": "caida",
	"fuego": "llamas", "agua": "gota",
	"mordisco": "mordisco", "aguijón": "aguijon", "atrapar": "atrapar", "chispazo": "chispazo", "veneno": "veneno"}

static var _hechas := {}


static func textura(nombre: String) -> ImageTexture:
	if not _hechas.has(nombre):
		_hechas[nombre] = ImageTexture.create_from_image(_dibujar(DIBUJOS.get(nombre, DIBUJOS.fallo)))
	return _hechas[nombre]


## El ícono agrandado a `tam` píxeles, sin suavizar (para botones, que no lo agrandan solos).
static func grande(nombre: String, tam: int) -> ImageTexture:
	var clave := "%s@%d" % [nombre, tam]
	if not _hechas.has(clave):
		var img := _dibujar(DIBUJOS.get(nombre, DIBUJOS.fallo))
		img.resize(tam, tam, Image.INTERPOLATE_NEAREST)
		_hechas[clave] = ImageTexture.create_from_image(img)
	return _hechas[clave]


## `arma` en el orden de Armas.Arma; `tipo` es el insecto (para el ataque sin arma).
static func de_arma(arma: int, tipo: int) -> String:
	return DE_ARMA[arma] if arma < DE_ARMA.size() else DE_CUERPO[tipo]


## Deja `rect` listo para mostrar el ícono a `tam` píxeles, sin suavizado.
static func poner(rect: TextureRect, nombre: String, tam: int) -> TextureRect:
	rect.texture = textura(nombre)
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(tam, tam)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


static func _dibujar(filas: Array) -> Image:
	var img := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Los dibujos más bajos que 12 se centran de arriba a abajo.
	var arriba := (LADO - filas.size()) / 2
	for y in filas.size():
		var fila: String = filas[y]
		for x in mini(fila.length(), LADO):
			if PALETA.has(fila[x]):
				img.set_pixel(x, y + arriba, PALETA[fila[x]])
	return img
