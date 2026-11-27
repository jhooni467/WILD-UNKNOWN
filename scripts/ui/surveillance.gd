extends Control

const WildlifeCameraFeedScript = preload("res://scripts/ui/camera_feed.gd")
const FieldScene = "res://scenes/world/savanna_field.tscn"

const IVORY := Color("#f0eadb")
const MUTED := Color("#b8bca8")
const AMBER := Color("#dfb36c")
const PANEL := Color(0.035, 0.052, 0.038, 0.97)
const CAMERA_INFO := {
	"CAM-01": {"name":"CHARCA OESTE", "subtitle":"Planicie de cebras"},
	"CAM-02": {"name":"ACACIAS", "subtitle":"Zona de jirafas"},
	"CAM-03": {"name":"LOMA NORTE", "subtitle":"Vista general de la sabana"}
}

var feed: WildlifeCameraFeed
var active_camera: String = "CAM-01"
var active_mode: String = "COLOR"
var camera_buttons: Dictionary = {}
var mode_buttons: Dictionary = {}

func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_build_interface()
	_select_camera("CAM-01")
	_set_mode("COLOR")

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color("#101911")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	margin.add_child(layout)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 58
	header.add_theme_constant_override("separation", 17)
	layout.add_child(header)

	var back := _button("CERRAR MONITOR", false)
	back.custom_minimum_size = Vector2(170, 54)
	back.pressed.connect(_return_to_field)
	header.add_child(back)

	var title_column := VBoxContainer.new()
	title_column.alignment = BoxContainer.ALIGNMENT_CENTER
	title_column.add_theme_constant_override("separation", 1)
	header.add_child(title_column)
	title_column.add_child(_label("MONITOR DE CAMPO", 22, IVORY, true))
	title_column.add_child(_label("UNIDAD DE OBSERVACIÓN · SECTOR A", 14, MUTED, true))

	var header_spacer := Control.new()
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(header_spacer)
	header.add_child(_label("●  CONEXIÓN ESTABLE", 16, Color("#b7d18e"), true))

	var feed_shell := PanelContainer.new()
	feed_shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feed_shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	feed_shell.add_theme_stylebox_override("panel", _panel_style(Color("#080d09"), Color(0.78, 0.72, 0.54, 0.54), 10, 5))
	layout.add_child(feed_shell)

	feed = WildlifeCameraFeedScript.new()
	feed.custom_minimum_size = Vector2(0, 500)
	feed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feed.size_flags_vertical = Control.SIZE_EXPAND_FILL
	feed_shell.add_child(feed)

	var controls := HBoxContainer.new()
	controls.custom_minimum_size.y = 74
	controls.add_theme_constant_override("separation", 10)
	layout.add_child(controls)

	for id in ["CAM-01", "CAM-02", "CAM-03"]:
		var data: Dictionary = CAMERA_INFO[id]
		var button := _button(id.replace("CAM-", "") + "   ·   " + data["name"], false)
		button.custom_minimum_size = Vector2(0, 70)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 16)
		button.pressed.connect(_on_camera_selected.bind(id))
		camera_buttons[id] = button
		controls.add_child(button)

	var mode_group := HBoxContainer.new()
	mode_group.custom_minimum_size.x = 300
	mode_group.add_theme_constant_override("separation", 6)
	controls.add_child(mode_group)

	for mode in ["COLOR", "IR B/N", "IR VERDE"]:
		var button := _button(mode, false)
		button.custom_minimum_size = Vector2(94, 70)
		button.add_theme_font_size_override("font_size", 15)
		button.pressed.connect(_on_mode_selected.bind(mode))
		mode_buttons[mode] = button
		mode_group.add_child(button)

func _on_camera_selected(camera_id: String) -> void:
	_select_camera(camera_id)

func _on_mode_selected(mode: String) -> void:
	_set_mode(mode)

func _select_camera(camera_id: String) -> void:
	if not CAMERA_INFO.has(camera_id):
		return
	active_camera = camera_id
	if is_instance_valid(feed):
		feed.set_camera_profile(camera_id)
	for id in camera_buttons.keys():
		var button: Button = camera_buttons[id]
		_set_button_selected(button, id == camera_id)

func _set_mode(mode: String) -> void:
	active_mode = mode
	var feed_mode := "COLOR" if mode == "COLOR" else ("IR MONO" if mode == "IR B/N" else "IR GREEN")
	if is_instance_valid(feed):
		feed.set_signal_mode(feed_mode)
	for key in mode_buttons.keys():
		var button: Button = mode_buttons[key]
		_set_button_selected(button, key == mode)

func _set_button_selected(button: Button, selected: bool) -> void:
	button.add_theme_stylebox_override(
		"normal",
		_panel_style(
			Color(0.16, 0.22, 0.14, 1.0) if selected else Color(0.045, 0.068, 0.048, 0.92),
			Color(0.88, 0.70, 0.42, 0.88) if selected else Color(0.67, 0.72, 0.59, 0.28),
			8,
			18
		)
	)

func _button(value: String, selected: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", IVORY)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.16, 0.22, 0.14, 1.0) if selected else Color(0.045, 0.068, 0.048, 0.92), Color(0.88, 0.70, 0.42, 0.88) if selected else Color(0.67, 0.72, 0.59, 0.28), 8, 18))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.19, 0.26, 0.16, 1.0), Color(0.92, 0.77, 0.51, 0.9), 8, 18))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.11, 0.16, 0.10, 1.0), AMBER, 8, 18))
	return button

func _label(value: String, size: int, color: Color, strong: bool = false) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.25) if strong else Color(0, 0, 0, 0.0))
	label.add_theme_constant_override("outline_size", 2 if strong else 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _panel_style(color: Color, border: Color, radius: int, padding: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _return_to_field() -> void:
	get_tree().change_scene_to_file(FieldScene)
