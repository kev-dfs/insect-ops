extends MeshInstance3D
## Lo que se va a inundar cuando suba el mar: una lámina de agua clara que late sobre esas
## columnas, a la altura que va a tener el agua. Como la zona que se achica en un battle royale:
## se ve con tiempo, no de repente. Solo dibujo (no cambia el juego ni la red).
## Es un solo plano sobre la isla: un sombreado lee la zona (agrandada y suavizada) y recorta
## un borde redondo y ondulado, sin escalones de bloque.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")

const SOMBREADO := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform sampler2D zona : filter_linear, repeat_disable;
uniform float fuerza = 0.0;
uniform vec3 color : source_color = vec3(0.55, 0.88, 1.0);

void fragment() {
	vec2 uv = UV;
	// Un poco de oleaje en el borde, para que no sea una línea quieta.
	uv += vec2(sin(UV.y * 60.0 + TIME * 1.3), cos(UV.x * 60.0 + TIME * 1.1)) * 0.0025;
	float z = texture(zona, uv).r;
	float dentro = smoothstep(0.42, 0.58, z);
	float borde = smoothstep(0.40, 0.52, z) - smoothstep(0.55, 0.75, z);   // una orilla más clara
	float latido = 0.40 + 0.20 * sin(TIME * 4.0);
	ALBEDO = mix(color, vec3(1.0), borde * 0.6);
	ALPHA = fuerza * (dentro * latido + borde * 0.35);
}
"""
const AUMENTO := 4   # la zona se agranda 4 veces y se suaviza: el borde sale redondo

var mapa: Mapa
var fuerza := 0.0          # 0: no se ve; 1: late fuerte (lo pone juego.gd según cuánto falta)
var zona := PackedByteArray()   # una por columna (x + ANCHO * z): 1 si queda bajo el agua al subir
var version_zona := 0      # sube cada vez que cambia la zona (el radar la vuelve a pintar)
var _clave := []
var _material := ShaderMaterial.new()
var _hay := false


func _init(m: Mapa) -> void:
	mapa = m
	name = "ZonaAgua"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := Shader.new()
	s.code = SOMBREADO
	_material.shader = s
	_material.render_priority = 1
	material_override = _material
	visible = false


## Revisa si la isla o el agua cambiaron y, si es así, vuelve a calcular la zona.
func revisar() -> void:
	var clave := [mapa.version, mapa.nivel_agua, mapa.generaciones]
	if clave == _clave:
		return
	_clave = clave
	zona = mapa.por_inundar()
	version_zona += 1
	_rehacer()


## Cuántas columnas de tierra se van a inundar.
func cuantas() -> int:
	return zona.count(1)


func _rehacer() -> void:
	var lado := Config.ANCHO
	_hay = zona.count(1) > 0
	if not _hay:
		return
	# Un borde de una columna vacía alrededor, para que la mancha no se corte en la orilla del mapa.
	var img := Image.create(lado + 2, lado + 2, false, Image.FORMAT_L8)
	for x in lado:
		for z in lado:
			if zona[x + lado * z] == 1:
				img.set_pixel(x + 1, z + 1, Color.WHITE)
	img.resize((lado + 2) * AUMENTO, (lado + 2) * AUMENTO, Image.INTERPOLATE_CUBIC)
	_material.set_shader_parameter("zona", ImageTexture.create_from_image(img))
	var plano := PlaneMesh.new()
	plano.size = Vector2(lado + 2, lado + 2)
	mesh = plano
	position = Vector3(lado / 2.0, mapa.superficie() + 1.0 + 0.03, lado / 2.0)


func _process(_delta: float) -> void:
	visible = fuerza > 0.01 and _hay
	if visible:
		_material.set_shader_parameter("fuerza", fuerza)
