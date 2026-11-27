extends Control

const SavannaWorld = preload("res://scripts/world/savanna_world.gd")
const SurveillanceScene = "res://scenes/ui/surveillance.tscn"
const FieldScene = "res://scenes/world/savanna_field.tscn"

const IVORY := Color("#f0eadb")
const MUTED := Color("#c4c3ad")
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
	viewport.size = Vector2i(1600, 900)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	viewport.add_child(SavannaWorld.new())

	var camera := Camera3D.new()
	viewport.add_child(camera)
	camera.position = Vector3(1.0, 9.5, 34.0)
	camera.look_at(Vector3(0.0, 3.8, -1.0), Vector3.UP)
	camera.fov = 54.0
	camera.make_current()

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.012, 0.023, 0.015, 0.30)
	add_child(shade)

	var gradient := ColorRect.new()
	gradient.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gradient.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	float left = 1.0 - smoothstep(0.12, 0.82, UV.x);
	float lower = smoothstep(0.58, 1.0, UV.y);
	vec3 tone = vec3(0.012, 0.022, 0.014);
	float alpha = clamp(0.18 + left * 0.68 + lower * 0.12, 0.0, 0.86);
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
	margin.add_theme_constant_override("margin_left", 68)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 38)
	margin.add_theme_constant_override("margin_bottom", 26)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	margin.add_child(layout)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 76
	header.add_theme_constant_override("separation", 14)
	layout.add_child(header)

	var logo := TextureRect.new()
	logo.texture = load("res://assets/branding/wild_unknown_logo.svg")
	logo.custom_minimum_size = Vector2(66, 66)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(logo)

	var brand := VBoxContainer.new()
	brand.alignment = BoxContainer.ALIGNMENT_CENTER
	brand.add_theme_constant_override("separation", 0)
	header.add_child(brand)
	brand.add_child(_label("WILD UNKNOWN", 30, IVORY, true))
	brand.add_child(_label("RESERVA NATURAL · SECTOR A", 14, MUTED, true))

	var header_spacer := Control.new()
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(header_spacer)
	header.add_child(_label("SABANA  /  01", 15, IVORY, true))

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(body)

	var content := VBoxContainer.new()
	content.custom_minimum_size.x = 560
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 17)
	body.add_child(content)

	content.add_child(_label("UNA RESERVA POR DESCUBRIR", 16, AMBER, true))

	var headline := _label("La naturaleza\nno sigue un guion.", 52, IVORY, true)
	headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(headline)

	var description := _label("Explora la sabana, observa a sus habitantes y descubre lo que ocurre cuando nadie está mirando.", 20, MUTED)
	description.custom_minimum_size.x = 500
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 10
	content.add_child(spacer)

	var play_button := _action_button("EXPLORAR LA RESERVA", true)
	play_button.custom_minimum_size = Vector2(390, 68)
	play_button.pressed.connect(_open_field)
	content.add_child(play_button)

	var camera_button := _action_button("OBSERVAR CÁMARAS", false)
	camera_button.custom_minimum_size = Vector2(390, 62)
	camera_button.pressed.connect(_open_surveillance)
	content.add_child(camera_button)

	var footer := HBoxContainer.new()
	footer.custom_minimum_size.y = 22
	layout.add_child(footer)
	footer.add_child(_label("WILD UNKNOWN", 13, Color("#b0b39f"), true))
	var footer_spacer := Control.new()
	footer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(footer_spacer)
	footer.add_child(_label("PRIMERA ZONA JUGABLE · SABANA", 13, Color("#b0b39f"), true))

func _action_button(value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 19 if primary else 17)
	button.add_theme_color_override("font_color", IVORY)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", IVORY)
	var normal := _panel_style(Color(0.16, 0.22, 0.13, 0.96) if primary else Color(0.035, 0.055, 0.038, 0.78), Color(0.87, 0.70, 0.43, 0.85) if primary else Color(0.83, 0.80, 0.68, 0.42), 8)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.22, 0.29, 0.17, 0.98), Color(0.96, 0.79, 0.51, 0.95), 8))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.11, 0.16, 0.10, 1.0), AMBER, 8))
	return button

func _label(value: String, size: int, color: Color, strong: bool = false) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.32) if strong else Color(0, 0, 0, 0.0))
	label.add_theme_constant_override("outline_size", 2 if strong else 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _panel_style(color: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 22
	style.content_margin_right = 18
	style.content_margin_top = 13
	style.content_margin_bottom = 13
	return style

func _open_surveillance() -> void:
	get_tree().change_scene_to_file(SurveillanceScene)

func _open_field() -> void:
	get_tree().change_scene_to_file(FieldScene)
