extends RefCounted
## El aspecto de los botones, igual en el menú, la pausa y las ventanas.
## - Botón de acción: relleno y con borde. El principal, amarillo.
## - Flecha de selector: oscura, con la punta amarilla.

const AMARILLO := Color(1.0, 0.8, 0.15)
const PRINCIPALES := ["rapida", "siguiente", "jugar", "seguir", "otra"]


static func boton(b: Button, nombre: String) -> void:
	if nombre in PRINCIPALES:
		_pintar(b, AMARILLO, Color(1.0, 0.92, 0.55), Color(0.1, 0.08, 0.02))
	else:
		_pintar(b, Color(0.2, 0.3, 0.46), Color(0.55, 0.72, 1.0), Color.WHITE)


static func flecha(b: Button) -> void:
	_pintar(b, Color(0.1, 0.12, 0.17), Color(0.45, 0.38, 0.14), AMARILLO)


static func _pintar(b: Button, fondo: Color, borde: Color, letra: Color) -> void:
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caja := StyleBoxFlat.new()
		caja.bg_color = fondo
		caja.border_color = borde
		caja.set_border_width_all(2)
		caja.set_corner_radius_all(8)
		caja.set_content_margin_all(6)
		match estado:
			"hover": caja.bg_color = fondo.lightened(0.15)
			"pressed": caja.bg_color = fondo.darkened(0.2)
			"disabled":
				caja.bg_color = Color(fondo, 0.3)
				caja.border_color = Color(borde, 0.3)
			"focus": caja.draw_center = false
		b.add_theme_stylebox_override(estado, caja)
	for clave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(clave, letra)
