extends Node3D

const SavannaWorld = preload("res://scripts/world/savanna_world.gd")
const FieldPlayer = preload("res://scripts/player/field_player.gd")
const VirtualJoystick = preload("res://scripts/player/virtual_joystick.gd")
const LookArea = preload("res://scripts/player/look_area.gd")
const SurveillanceScene = "res://scenes/ui/surveillance.tscn"

var player: FieldPlayer
var binocular_button: Button
var notes_panel: PanelContainer

func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	var savanna := SavannaWorld.new()
	add_child(savanna)
	var terrain := savanna.get_node("Terrain") as MeshInstance3D
	terrain.create_trimesh_collision()
	_create_player(savanna)
	_create_hud()

func _create_player(savanna: SavannaWorld) -> void:
	player = FieldPlayer.new()
	player.position = Vector3(0, savanna.ground_height(0.0, 22.0), 22.0)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.75
	collision.shape = capsule
	collision.position.y = 0.88
	player.add_child(collision)
	add_child(player)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var look_area := LookArea.new()
	look_area.anchor_left = 0.43
	look_area.anchor_right = 1.0
	look_area.anchor_top = 0.08
	look_area.anchor_bottom = 1.0
	look_area.offset_bottom = -14
	look_area.look_delta.connect(player.apply_look)
	root.add_child(look_area)

	var joystick := VirtualJoystick.new()
	joystick.anchor_left = 0.03
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 0
	joystick.offset_top = -206
	joystick.offset_right = 184
	joystick.offset_bottom = -22
	joystick.vector_changed.connect(player.set_move_vector)
	root.add_child(joystick)

	var top := PanelContainer.new()
	top.position = Vector2(26, 22)
	top.custom_minimum_size = Vector2(390, 78)
	top.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.043, 0.029, 0.82), Color(0.74, 0.69, 0.52, 0.38), 10))
	root.add_child(top)
	var top_margin := MarginContainer.new()
	top_margin.add_theme_constant_override("margin_left", 16)
	top_margin.add_theme_constant_override("margin_right", 16)
	top_margin.add_theme_constant_override("margin_top", 8)
	top_margin.add_theme_constant_override("margin_bottom", 8)
	top.add_child(top_margin)
	var title_column := VBoxContainer.new()
	title_column.alignment = BoxContainer.ALIGNMENT_CENTER
	title_column.add_theme_constant_override("separation", 2)
	top_margin.add_child(title_column)
	title_column.add_child(_label("EXPLORANDO LA SABANA", 19, Color("#f0eadb"), true))
	title_column.add_child(_label("SECTOR A  ·  ZONA DE AGUA", 15, Color("#c4c3ad"), true))

	var operations := _button("CÁMARAS", false)
	operations.anchor_left = 1.0
	operations.anchor_right = 1.0
	operations.offset_left = -194
	operations.offset_right = -26
	operations.offset_top = 22
	operations.offset_bottom = 78
	operations.pressed.connect(_return_to_operations)
	root.add_child(operations)

	binocular_button = _button("BINOCULARES", true)
	binocular_button.anchor_left = 1.0
	binocular_button.anchor_right = 1.0
	binocular_button.anchor_top = 1.0
	binocular_button.anchor_bottom = 1.0
	binocular_button.offset_left = -222
	binocular_button.offset_right = -26
	binocular_button.offset_top = -84
	binocular_button.offset_bottom = -22
	binocular_button.pressed.connect(_toggle_binoculars)
	root.add_child(binocular_button)

	var notes_button := _button("NOTAS", false)
	notes_button.anchor_left = 1.0
	notes_button.anchor_right = 1.0
	notes_button.anchor_top = 1.0
	notes_button.anchor_bottom = 1.0
	notes_button.offset_left = -430
	notes_button.offset_right = -234
	notes_button.offset_top = -84
	notes_button.offset_bottom = -22
	notes_button.pressed.connect(_toggle_notes)
	root.add_child(notes_button)

	notes_panel = PanelContainer.new()
	notes_panel.anchor_left = 1.0
	notes_panel.anchor_right = 1.0
	notes_panel.offset_left = -430
	notes_panel.offset_right = -26
	notes_panel.offset_top = 92
	notes_panel.offset_bottom = 242
	notes_panel.visible = false
	notes_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.043, 0.029, 0.93), Color(0.74, 0.69, 0.52, 0.38), 10))
	root.add_child(notes_panel)
	var notes_margin := MarginContainer.new()
	notes_margin.add_theme_constant_override("margin_left", 17)
	notes_margin.add_theme_constant_override("margin_right", 17)
	notes_margin.add_theme_constant_override("margin_top", 12)
	notes_margin.add_theme_constant_override("margin_bottom", 12)
	notes_panel.add_child(notes_margin)
	var notes_column := VBoxContainer.new()
	notes_column.add_theme_constant_override("separation", 7)
	notes_margin.add_child(notes_column)
	notes_column.add_child(_label("REGISTRO DE CAMPO", 17, Color("#dfb36c"), true))
	var notes_text := _label("Jirafas en el corredor de acacias. Un grupo de cebras permanece cerca de la charca oeste.", 16, Color("#f0eadb"))
	notes_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notes_column.add_child(notes_text)

func _toggle_binoculars() -> void:
	player.set_zoom(not player.zoomed)
	binocular_button.text = "VISTA NORMAL" if player.zoomed else "BINOCULARES"

func _toggle_notes() -> void:
	notes_panel.visible = not notes_panel.visible

func _return_to_operations() -> void:
	get_tree().change_scene_to_file(SurveillanceScene)

func _button(value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(168, 56)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", Color("#f0eadb"))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.13, 0.18, 0.12, 0.92) if primary else Color(0.035, 0.055, 0.038, 0.88), Color(0.84, 0.68, 0.42, 0.75) if primary else Color(0.71, 0.71, 0.59, 0.32), 8))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.18, 0.23, 0.15, 0.98), Color(0.91, 0.76, 0.50, 0.88), 8))
	return button

func _label(value: String, size: int, color: Color, strong: bool = false) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if strong:
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.20))
	return label

func _panel_style(color: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style
