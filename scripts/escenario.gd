extends Node3D
## Cielo y sol (el agua la dibuja agua_vista.gd). Con el estilo jardín, una tarde tibia y suave.

const Ajustes = preload("res://scripts/ajustes.gd")


func _ready() -> void:
	if Ajustes.jardin():
		_jardin()
	else:
		_clasico()


func _clasico() -> void:
	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.25, 0.52, 0.90)
	cielo.sky_horizon_color = Color(0.72, 0.86, 0.97)
	cielo.ground_horizon_color = Color(0.72, 0.86, 0.97)
	cielo.ground_bottom_color = Color(0.20, 0.42, 0.65)
	var ambiente := _ambiente(cielo)
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.75, 0.80, 0.90)
	ambiente.ambient_light_energy = 0.65
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, -35, 0)
	sol.light_energy = 0.9
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 90.0
	add_child(sol)


# Luz de tarde, colores apagados y sombras que no tapan a los insectos.
func _jardin() -> void:
	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.34, 0.50, 0.70)
	cielo.sky_energy_multiplier = 0.65
	cielo.sky_horizon_color = Color(0.78, 0.72, 0.64)
	cielo.ground_horizon_color = Color(0.72, 0.68, 0.60)
	cielo.ground_bottom_color = Color(0.36, 0.42, 0.30)
	cielo.sun_angle_max = 18.0
	var ambiente := _ambiente(cielo)
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	ambiente.ambient_light_energy = 0.5
	ambiente.tonemap_mode = Environment.TONE_MAPPER_ACES
	ambiente.tonemap_exposure = 0.85
	ambiente.ssao_enabled = true
	ambiente.ssao_radius = 1.4
	ambiente.ssao_intensity = 1.4
	ambiente.fog_enabled = true
	ambiente.fog_light_color = Color(0.92, 0.84, 0.74)
	ambiente.fog_density = 0.0008
	ambiente.fog_aerial_perspective = 0.2
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, -140, 0)
	sol.light_color = Color(1.0, 0.92, 0.80)
	sol.light_energy = 1.1
	sol.shadow_enabled = true
	sol.shadow_opacity = 0.75
	sol.shadow_blur = 2.0
	sol.directional_shadow_max_distance = 90.0
	add_child(sol)


func _ambiente(cielo: ProceduralSkyMaterial) -> Environment:
	var fondo := Sky.new()
	fondo.sky_material = cielo
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_SKY
	ambiente.sky = fondo
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	add_child(mundo)
	return ambiente
