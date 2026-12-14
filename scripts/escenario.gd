extends Node3D
## Cielo y sol (el agua la dibuja agua_vista.gd).


func _ready() -> void:
	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.25, 0.52, 0.90)
	cielo.sky_horizon_color = Color(0.72, 0.86, 0.97)
	cielo.ground_horizon_color = Color(0.72, 0.86, 0.97)
	cielo.ground_bottom_color = Color(0.20, 0.42, 0.65)
	var fondo := Sky.new()
	fondo.sky_material = cielo
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_SKY
	ambiente.sky = fondo
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.75, 0.80, 0.90)
	ambiente.ambient_light_energy = 0.65
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	add_child(mundo)

	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, -35, 0)
	sol.light_energy = 0.9
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 90.0
	add_child(sol)
