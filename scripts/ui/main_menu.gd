extends Control

const SavannaWorld = preload("res://scripts/world/savanna_world.gd")
const FieldScene = "res://scenes/world/savanna_field.tscn"

const IVORY := Color("#f0eadb")
const MUTED := Color("#cbc8b7")
const AMBER := Color("#dfb36c")

func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_build_backdrop()
	_build_ui()

func _build_backdrop() -> void:
	var container := SubViewportContainer.new()
	container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	viewport.add_child(SavannaWorld.new())

	var camera := Camera3D.new()
	viewport.add_child(camera)
	camera.position = Vector3(0.0, 9.0, 34.0)
	camera.look_at(Vector3(0.0, 3.3, -5.0), Vector3.UP)
	camera.fov = 52.0
	camera.make_current()

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.012, 0.022, 0.014, 0.35)
	add_child(shade)

	var gradient := ColorRect.new()
	gradient.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gradient.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	float left = 1.0 - smoothstep(0.08, 0.82, UV.x);
	float lower = smoothstep(0.58, 1.0, UV.y);
	vec3 tone = vec3(0.012, 0.022, 0.014);
	float alpha = clamp(0.20 + left * 0.69 + lower * 0.15, 0.0, 0.88);
	COLOR = vec4(tone, alpha);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	gradient.material = material
	add_child(gradient)

func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 74)
	margin.add_theme_constant_override("margin_right", 52)
	margin.add_theme_constant_override("margin_top", 42)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 78
	header.add_theme_constant_override("separation", 14)
	layout.add_child(header)

	var logo := TextureRect.new()
	logo.texture = load("res://assets/branding/wild_unknown_logo.svg")
	logo.custom_minimum_size = Vector2(72, 72)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(logo)

	var brand := VBoxContainer.new()
	brand.alignment = BoxContainer.ALIGNMENT_CENTER
	brand.add_theme_constant_override("separation", 0)
	header.add_child(brand)
	brand.add_child(_label("WILD UNKNOWN", 31, IVORY, true))
	brand.add_child(_label("RESERVA DE VIDA SILVESTRE", 14, MUTED, true))

	var right_space := Control.new()
	right_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(right_space)
	header.add_child(_label("SECTOR A  /  CHIAPAS", 15, IVORY, true))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(spacer)

	var intro := VBoxContainer.new()
	intro.custom_minimum_size.x = 650
	intro.add_theme_constant_override("separation", 15)
	layout.add_child(intro)
	intro.add_child(_label("TU PRIMER TURNO COMIENZA AHORA", 16, AMBER, true))

	var headline := _label("La reserva está\ndespertando.", 54, IVORY, true)
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_child(headline)

	var description := _label("Recorre el sector, conoce a sus habitantes y mantente atento a lo que sucede más allá de los senderos.", 20, MUTED)
	description.custom_minimum_size.x = 590
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_child(description)

	var start := Button.new()
	start.text = "COMENZAR TURNO     →"
	start.custom_minimum_size = Vector2(390, 72)
	start.focus_mode = Control.FOCUS_NONE
	start.add_theme_font_size_override("font_size", 20)
	start.add_theme_color_override("font_color", IVORY)
	start.add_theme_color_override("font_hover_color", Color.WHITE)
	start.add_theme_stylebox_override("normal", _panel_style(Color(0.16, 0.22, 0.13, 0.97), Color(0.88, 0.71, 0.44, 0.86)))
	start.add_theme_stylebox_override("hover", _panel_style(Color(0.22, 0.29, 0.17, 0.99), Color(0.96, 0.79, 0.51, 0.98)))
	start.add_theme_stylebox_override("pressed", _panel_style(Color(0.10, 0.15, 0.09, 1.0), AMBER))
	start.pressed.connect(_start_shift)
	intro.add_child(start)

	var bottom_spacer := Control.new()
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(bottom_spacer)

	var footer := HBoxContainer.new()
	footer.custom_minimum_size.y = 24
	layout.add_child(footer)
	footer.add_child(_label("PRIMERA RONDA  ·  SABANA", 13, Color("#b0b39f"), true))
	var footer_spacer := Control.new()
	footer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(footer_spacer)
	footer.add_child(_label("WILD UNKNOWN", 13, Color("#b0b39f"), true))

func _start_shift() -> void:
	GameState.start_new_shift()
	get_tree().change_scene_to_file(FieldScene)

func _label(value: String, size: int, color: Color, strong: bool = false) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if strong:
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.32))
		label.add_theme_constant_override("outline_size", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _panel_style(color: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	return style
