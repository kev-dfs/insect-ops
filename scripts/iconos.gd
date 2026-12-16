extends RefCounted
## Íconos dibujados por código como pequeños SVG (arte propio): trazos redondos con borde oscuro y
## colores del jardín, para que combinen con el resto del juego. Se dibujan una vez por tamaño.
## Los usan el selector de armas, el historial, los menús y los trofeos:
##     var r := TextureRect.new(); Iconos.poner(r, "bazuca", 36)

const LADO := 48   # el tamaño de la textura "normal" (la que se agranda o achica suave)

const BORDE := "#1d2129"

# Cada dibujo, en una caja de 48 × 48. El grupo de afuera ya trae el borde oscuro y redondo.
const DIBUJOS := {
	# --- Armas (como se ven en la mano en el jardín) ---
	"bazuca": """<g transform="rotate(-28 24 24)"><rect x="3" y="18" width="34" height="12" rx="4" fill="#9fc24f"/>
		<path d="M14 18v12M25 18v12"/><path d="M6 21h5M17 21h5M28 21h6" stroke="#dcef9c" stroke-width="1.8"/>
		<ellipse cx="41" cy="24" rx="5" ry="4.6" fill="#c98a3f"/><path d="M37 20.5q5-3.5 9.5 0v3h-9.5z" fill="#7a5230"/></g>""",
	"metralleta": """<path d="M4 29C13 14 34 11 44 17C37 30 18 37 4 29Z" fill="#79b043"/>
		<path d="M10 27C18 21 31 18 38 20C32 27 20 30 10 27Z" fill="#d3eba5" stroke-width="1.8"/>
		<circle cx="16.5" cy="25.2" r="3.6" fill="#64a537"/><circle cx="23.5" cy="23.6" r="3.6" fill="#64a537"/>
		<circle cx="30.5" cy="22.4" r="3.6" fill="#64a537"/><path d="M44 17l3-5" fill="none"/>""",
	"tnt": """<path d="M23 15Q25 7 31 5" fill="none"/><circle cx="33" cy="5" r="3" fill="#ffcf3a" stroke="none"/>
		<circle cx="23" cy="21" r="7.5" fill="#d9342b"/><circle cx="15" cy="32" r="7.5" fill="#c62d25"/>
		<circle cx="31" cy="32" r="7.5" fill="#e03a30"/><g fill="#fff" stroke="none" opacity="0.75">
		<ellipse cx="20.5" cy="18.5" rx="2" ry="1.4"/><ellipse cx="12.5" cy="29.5" rx="2" ry="1.4"/>
		<ellipse cx="28.5" cy="29.5" rx="2" ry="1.4"/></g>""",
	"granada": """<path d="M24 14V6"/><ellipse cx="24" cy="30" rx="11" ry="13" fill="#cf9246"/>
		<path d="M10 23Q24 7 38 23Q24 27 10 23Z" fill="#7a5230"/>
		<path d="M17 19l2 2M24 16v3M31 19l-2 2" stroke="#a37548" stroke-width="1.6"/>
		<ellipse cx="19" cy="32" rx="2.5" ry="5" fill="#e6b574" stroke="none"/>""",
	"escopeta": """<g transform="rotate(-28 24 24)"><rect x="3" y="15" width="40" height="8" rx="3" fill="#9fc24f"/>
		<rect x="3" y="25" width="40" height="8" rx="3" fill="#86ad3c"/><rect x="19" y="12" width="6" height="24" rx="2" fill="#c99a5b"/></g>""",
	"espina": """<path d="M7 43L37 11" stroke-width="7"/><path d="M7 43L37 11" stroke="#7cb342" stroke-width="3.5"/>
		<path d="M33 9L45 3L39 15Z" fill="#efe7c8"/>""",
	"ramazo": """<path d="M7 43L37 11" stroke-width="8"/><path d="M7 43L37 11" stroke="#8d5c30" stroke-width="4.5"/>
		<path d="M18 31l-7-3" stroke-width="5"/><path d="M18 31l-7-3" stroke="#8d5c30" stroke-width="2.5"/>
		<path d="M31 17Q40 5 46 11Q40 23 31 17Z" fill="#6fae3a"/><path d="M32 16L44 10" stroke-width="1.5"/>""",
	"pina": """<path d="M20 15Q24 3 28 15" fill="#6fae3a"/><ellipse cx="24" cy="29" rx="11.5" ry="14" fill="#a8743c"/>
		<path d="M14 22l5 4 5-4 5 4 5-4M13 30l5.5 4 5.5-4 5.5 4 5.5-4M16 38l4 3 4-3 4 3 4-3" fill="none"
		stroke="#6b4421" stroke-width="2"/>""",
	"rocio": """<path d="M5 39Q24 26 43 39Q24 47 5 39Z" fill="#6fae3a"/><path d="M8 39Q24 34 40 39" fill="none" stroke-width="1.5"/>
		<path d="M24 4C30 14 34 20 34 25.5A10 10 0 0 1 14 25.5C14 20 18 14 24 4Z" fill="#7cc6f2"/>
		<ellipse cx="19.5" cy="25" rx="2.2" ry="4" fill="#fff" stroke="none" opacity="0.85"/>""",
	"kamikaze": """<path d="M10 33l-4 6M17 34l-2 7M24 34l1 7M31 34l3 6M17 26l-3-5M25 26l2-5" fill="none"/>
		<circle cx="10" cy="29" r="4.5" fill="#e39a52"/><ellipse cx="18.5" cy="30" rx="4.5" ry="3.5" fill="#e39a52"/>
		<ellipse cx="31" cy="30" rx="8" ry="6" fill="#e39a52"/><rect x="12" y="13" width="15" height="10" rx="3.5" fill="#d9342b"/>
		<path d="M19.5 13Q21 7 26 6" fill="none"/><circle cx="27.5" cy="5.5" r="2.6" fill="#ffcf3a" stroke="none"/>""",
	"mina": """<rect x="18.5" y="24" width="11" height="17" rx="4" fill="#f1e7d0"/>
		<path d="M5 28Q8 6 24 6Q40 6 43 28Q24 32 5 28Z" fill="#d9342b"/>
		<g fill="#fff6e6" stroke="none"><circle cx="15" cy="19" r="3"/><circle cx="26" cy="12.5" r="2.8"/>
		<circle cx="33.5" cy="21" r="2.4"/><circle cx="22" cy="24" r="1.8"/></g>""",
	"llamas": """<path d="M36 24C46 17 41 7 34 4C36 11 29 13 30 21C31 24 33 25 36 24Z" fill="#ffb52e"/>
		<path d="M34 22C38 18 36 13 34 11C34 15 31 17 32 21Z" fill="#ffe36b" stroke="none"/>
		<path d="M30 25Q20 23 14 30Q8 38 4 44Q14 42 24 37Q32 32 30 25Z" fill="#e0392b"/>
		<path d="M30 25Q33 21 37 22" fill="none" stroke-width="3"/><path d="M27 26q-3-5 1-9" stroke="#4f8f2f" stroke-width="3.5" fill="none"/>""",
	"aereo": """<ellipse cx="18" cy="15" rx="6.5" ry="9" fill="#eef8ff" transform="rotate(-25 18 15)" opacity="0.95"/>
		<ellipse cx="28" cy="14" rx="5.5" ry="8" fill="#eef8ff" transform="rotate(20 28 14)" opacity="0.95"/>
		<ellipse cx="23" cy="29" rx="13" ry="10" fill="#f5c22b"/><path d="M19 20v18M27 20v18" stroke-width="4"/>
		<circle cx="38" cy="28" r="5.5" fill="#2b2420"/><path d="M10 29l-6 2v-4z" fill="#2b2420"/>
		<path d="M40 23q2-6 6-6M37 23q0-6 3-8" fill="none" stroke-width="1.8"/>""",
	# --- Ataques sin arma (uno por insecto) ---
	"picada": """<path d="M8 6Q12 30 33 38" fill="none" stroke-width="7"/><path d="M8 6Q12 30 33 38" fill="none" stroke="#56b4e9" stroke-width="3.5"/>
		<path d="M27 43L39 40L34 29Z" fill="#56b4e9"/><path d="M20 8q3 10 10 16M28 6q2 7 7 11" fill="none" stroke="#bfe4fa" stroke-width="2"/>""",
	"patada": """<path d="M8 8L23 30L40 22" fill="none" stroke-width="9"/><path d="M8 8L23 30L40 22" fill="none" stroke="#7cb342" stroke-width="5"/>
		<path d="M40 22l5 5" stroke-width="4"/><g stroke="#ffcf3a" stroke-width="2.5"><path d="M38 35l3 6M44 32l3 2M31 37l-1 6"/></g>""",
	"mordida": """<path d="M8 9Q28 7 31 25Q26 21 20 21Q13 20 8 9Z" fill="#b07a4a"/>
		<path d="M40 39Q20 41 17 23Q22 27 28 27Q35 28 40 39Z" fill="#b07a4a"/>
		<path d="M23 21l1 4M27 23l1 3" stroke="#f1e7d0" stroke-width="2"/>""",
	"cornada": """<ellipse cx="22" cy="38" rx="16" ry="7" fill="#7a5a40"/>
		<path d="M12 36Q12 16 36 5Q28 22 28 36Z" fill="#9a7250"/><path d="M17 33Q18 20 31 10" fill="none" stroke="#8a6a52" stroke-width="2"/>""",
	"mordisco": """<path d="M12 9H36V28Q36 36 30.5 36H28V24H20V36H17.5Q12 36 12 28Z" fill="#fff8e6"/>
		<path d="M24 9V24" stroke-width="2"/>""",
	"aguijon": """<ellipse cx="33" cy="24" rx="11" ry="9" fill="#f5c22b"/><path d="M30 16v16M37 17v14" stroke-width="3.5"/>
		<path d="M23 21L4 24L23 27Z" fill="#2b2420"/>""",
	"atrapar": """<g fill="none"><g stroke-width="4.5"><path d="M24 4V44M4 24H44M10 10L38 38M38 10L10 38"/>
		<path d="M24 12L32.5 15.5L36 24L32.5 32.5L24 36L15.5 32.5L12 24L15.5 15.5Z"/></g>
		<g stroke="#eceff3" stroke-width="2"><path d="M24 4V44M4 24H44M10 10L38 38M38 10L10 38"/>
		<path d="M24 12L32.5 15.5L36 24L32.5 32.5L24 36L15.5 32.5L12 24L15.5 15.5Z"/></g></g>""",
	"chispazo": """<path d="M24 3L29 19L45 24L29 29L24 45L19 29L3 24L19 19Z" fill="#ffd23a"/>
		<circle cx="24" cy="24" r="4" fill="#fff7c2" stroke="none"/>""",
	# --- Estados y sucesos ---
	"veneno": """<path d="M24 5C31 15 36 22 36 28A12 12 0 0 1 12 28C12 22 17 15 24 5Z" fill="#8bd35a"/>
		<circle cx="20" cy="28" r="3" fill="#cdf0a8" stroke="none"/><circle cx="27" cy="33" r="2" fill="#cdf0a8" stroke="none"/>
		<circle cx="38" cy="10" r="3" fill="#8bd35a"/><circle cx="10" cy="14" r="2.2" fill="#8bd35a"/>""",
	"pegado": """<path d="M10 22Q8 10 20 11Q26 4 33 10Q42 11 39 22Q44 32 34 35Q28 43 20 37Q8 38 10 27Z" fill="#e6e8ec"/>
		<path d="M16 20Q24 26 32 18M18 30Q25 25 31 31" fill="none" stroke="#a9afb8" stroke-width="2"/>""",
	"destello": """<path d="M24 2L27.5 17L40 8L31 20.5L46 24L31 27.5L40 40L27.5 31L24 46L20.5 31L8 40L17 27.5L2 24L17 20.5L8 8L20.5 17Z"
		fill="#fff1a0"/><circle cx="24" cy="24" r="6" fill="#ffffff"/>""",
	"calavera": """<path d="M9 22A15 15 0 0 1 39 22V30Q39 35 33.5 35V41H14.5V35Q9 35 9 30Z" fill="#f2efe6"/>
		<circle cx="18" cy="25" r="4.2" fill="#1d2129"/><circle cx="30" cy="25" r="4.2" fill="#1d2129"/>
		<path d="M24 29l-2.5 4h5z" fill="#1d2129"/><path d="M20 41v-4M24 41v-4M28 41v-4" stroke-width="2"/>""",
	"gota": """<path d="M24 4C31 14 37 21 37 28.5A13 13 0 0 1 11 28.5C11 21 17 14 24 4Z" fill="#4aa3e8"/>
		<ellipse cx="18.5" cy="29" rx="2.5" ry="5" fill="#d6eeff" stroke="none"/>""",
	"caida": """<path d="M24 4V31" stroke-width="9"/><path d="M24 4V31" stroke="#f2efe6" stroke-width="5"/>
		<path d="M13 25L24 38L35 25Z" fill="#f2efe6"/><path d="M8 44H40" stroke-width="3"/>
		<path d="M8 38l-4-3M40 38l4-3" stroke="#ffcf3a" stroke-width="2.5"/>""",
	"ola": """<path d="M3 30Q11 17 19 25Q27 34 33 21Q39 10 45 19V43H3Z" fill="#4aa3e8"/>
		<path d="M3 30Q11 17 19 25Q27 34 33 21Q39 10 45 19" fill="none" stroke="#e8f6ff" stroke-width="2.5"/>
		<path d="M8 37q6-4 12 0t12 0 12 0" fill="none" stroke="#2f7fc0" stroke-width="2"/>""",
	"habilidad": """<path d="M29 3L11 28H22L18 45L37 18H26Z" fill="#ffd23a"/>""",
	"engranaje": """<g fill="#a9b1bb"><rect x="20.5" y="3" width="7" height="42" rx="2"/><rect x="20.5" y="3" width="7" height="42" rx="2" transform="rotate(45 24 24)"/>
		<rect x="20.5" y="3" width="7" height="42" rx="2" transform="rotate(90 24 24)"/><rect x="20.5" y="3" width="7" height="42" rx="2" transform="rotate(135 24 24)"/>
		<circle cx="24" cy="24" r="14"/></g><circle cx="24" cy="24" r="5.5" fill="#1d2129"/>""",
	"apagar": """<path d="M15 12A15 15 0 1 0 33 12" fill="none" stroke-width="8"/><path d="M15 12A15 15 0 1 0 33 12" fill="none" stroke="#f2efe6" stroke-width="4"/>
		<path d="M24 5V24" stroke-width="8"/><path d="M24 5V24" stroke="#f2efe6" stroke-width="4"/>""",
	"bandera": """<path d="M12 5V44" stroke-width="5"/><path d="M12 5V44" stroke="#d9cdb4" stroke-width="2.5"/>
		<path d="M13 7Q24 3 37 8Q31 14 37 21Q25 17 13 22Z" fill="#e0392b"/><circle cx="12" cy="5" r="3" fill="#ffcf3a"/>""",
	"diana": """<circle cx="24" cy="24" r="19" fill="#e0392b"/><circle cx="24" cy="24" r="12.5" fill="#fff6e6"/>
		<circle cx="24" cy="24" r="6" fill="#e0392b"/>""",
	"antena": """<path d="M18 18Q14 8 8 6M30 18Q34 8 40 6" fill="none" stroke-width="3"/><circle cx="8" cy="6" r="3" fill="#ffcf3a"/>
		<circle cx="40" cy="6" r="3" fill="#ffcf3a"/><circle cx="24" cy="29" r="14" fill="#7cb342"/>
		<circle cx="18.5" cy="27" r="4.5" fill="#fff"/><circle cx="29.5" cy="27" r="4.5" fill="#fff"/>
		<circle cx="19.5" cy="28" r="2.2" fill="#1d2129" stroke="none"/><circle cx="30.5" cy="28" r="2.2" fill="#1d2129" stroke="none"/>
		<path d="M19 36q5 3 10 0" fill="none" stroke-width="2"/>""",
	"explosion": """<path d="M24 2L28 14L39 6L35 18L47 20L37 27L45 37L32 34L30 46L24 36L17 46L16 34L3 37L11 27L1 20L13 18L9 6L20 14Z" fill="#ff8a2a"/>
		<path d="M24 13L27 20L34 18L30 25L35 31L27 30L24 37L21 30L13 31L18 25L14 18L21 20Z" fill="#ffd23a" stroke="none"/>""",
	"fallo": """<path d="M12 12L36 36M36 12L12 36" stroke-width="10"/><path d="M12 12L36 36M36 12L12 36" stroke="#b7bec8" stroke-width="5.5"/>""",
	"cara_enojada": """<circle cx="24" cy="24" r="20" fill="#ffcc33"/><path d="M12 15l9 5M36 15l-9 5" stroke-width="3"/>
		<circle cx="17.5" cy="23" r="2.6" fill="#1d2129"/><circle cx="30.5" cy="23" r="2.6" fill="#1d2129"/>
		<path d="M16 35q8-7 16 0" fill="none" stroke-width="3"/>""",
	"cara_risa": """<circle cx="24" cy="24" r="20" fill="#ffcc33"/><path d="M13 20q4.5-5 9 0M26 20q4.5-5 9 0" fill="none" stroke-width="3"/>
		<path d="M13 27Q24 29 35 27Q33 39 24 39Q15 39 13 27Z" fill="#8f2a1f"/><path d="M18 35q6 3 12 0" fill="#ff8a7a" stroke="none"/>""",
	"pensando": """<circle cx="22" cy="26" r="18" fill="#ffcc33"/><path d="M12 17q5-3 9 0M25 15l8 2" fill="none" stroke-width="2.6"/>
		<circle cx="16.5" cy="23" r="2.4" fill="#1d2129"/><circle cx="28.5" cy="23" r="2.4" fill="#1d2129"/>
		<path d="M17 34h10" stroke-width="3"/><circle cx="40" cy="9" r="2.5" fill="#fff"/><circle cx="45" cy="3.5" r="1.8" fill="#fff"/>""",
	"trofeo": """<path d="M14 9Q6 9 8 17Q10 23 17 23M34 9Q42 9 40 17Q38 23 31 23" fill="none" stroke-width="3"/>
		<path d="M13 6H35V18A11 11 0 0 1 13 18Z" fill="#ffcf3a"/><rect x="21" y="28" width="6" height="7" fill="#e0a92a"/>
		<rect x="14" y="35" width="20" height="7" rx="2" fill="#a0693a"/><path d="M18 9v9" stroke="#fff3b8" stroke-width="2.5"/>""",
	"candado": """<path d="M16 22V15A8 8 0 0 1 32 15V22" fill="none" stroke-width="8"/><path d="M16 22V15A8 8 0 0 1 32 15V22" fill="none" stroke="#a9b1bb" stroke-width="4"/>
		<rect x="10" y="21" width="28" height="22" rx="4" fill="#ffcf3a"/><circle cx="24" cy="30" r="3" fill="#1d2129"/><path d="M24 31v6" stroke-width="3"/>""",
}

# `arma` en el orden de Armas.Arma; el ataque sin arma depende del insecto.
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


## El ícono a su tamaño normal (48 píxeles); los TextureRect lo achican o agrandan suave.
static func textura(nombre: String) -> ImageTexture:
	return grande(nombre, LADO)


## El ícono dibujado justo a `tam` píxeles (para botones, que no lo agrandan solos).
static func grande(nombre: String, tam: int) -> ImageTexture:
	var clave := "%s@%d" % [nombre, tam]
	if not _hechas.has(clave):
		_hechas[clave] = ImageTexture.create_from_image(imagen(nombre, tam))
	return _hechas[clave]


## La imagen del ícono a `tam` píxeles (con mipmaps, para que se vea bien también más chica).
static func imagen(nombre: String, tam: int) -> Image:
	var dibujo: String = DIBUJOS.get(nombre, DIBUJOS.fallo)
	var svg := "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"%d\" height=\"%d\" viewBox=\"0 0 48 48\">" % [LADO, LADO] \
		+ "<g stroke=\"%s\" stroke-width=\"2.4\" stroke-linejoin=\"round\" stroke-linecap=\"round\">%s</g></svg>" % [BORDE, dibujo]
	var img := Image.new()
	if img.load_svg_from_string(svg, float(tam) / LADO) != OK or img.is_empty():
		img = Image.create(tam, tam, false, Image.FORMAT_RGBA8)
	img.generate_mipmaps()
	return img


## `arma` en el orden de Armas.Arma; `tipo` es el insecto (para el ataque sin arma).
static func de_arma(arma: int, tipo: int) -> String:
	return DE_ARMA[arma] if arma < DE_ARMA.size() else DE_CUERPO[tipo]


## Deja `rect` listo para mostrar el ícono a `tam` píxeles, suave.
static func poner(rect: TextureRect, nombre: String, tam: int) -> TextureRect:
	rect.texture = grande(nombre, tam * 2)   # al doble, y se achica: bordes limpios
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.custom_minimum_size = Vector2(tam, tam)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## La tela de la bandera del ganador (jardín): su color, una franja más oscura junto al mástil y
## la cara de un insecto al medio.
static func bandera(color: Color) -> Image:
	var oscuro := color.darkened(0.3)
	var svg := "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"176\" height=\"110\" viewBox=\"0 0 72 45\">" \
		+ "<rect width=\"72\" height=\"45\" fill=\"#%s\"/><rect width=\"6\" height=\"45\" fill=\"#%s\"/>" % [color.to_html(false), oscuro.to_html(false)] \
		+ "<g transform=\"translate(14 -1) scale(0.98)\" stroke=\"%s\" stroke-width=\"2.4\" stroke-linejoin=\"round\" stroke-linecap=\"round\">%s</g></svg>" \
		% [BORDE, DIBUJOS.antena]
	var img := Image.new()
	if img.load_svg_from_string(svg, 1.0) != OK or img.is_empty():
		img = Image.create(176, 110, false, Image.FORMAT_RGBA8)
		img.fill(color)
	img.generate_mipmaps()
	return img
