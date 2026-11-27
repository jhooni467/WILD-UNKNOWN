extends Node3D

const SavannaWorld = preload("res://scripts/world/savanna_world.gd")
const FieldPlayer = preload("res://scripts/player/field_player.gd")
const VirtualJoystick = preload("res://scripts/player/virtual_joystick.gd")
const LookArea = preload("res://scripts/player/look_area.gd")
const SurveillanceScene = "res://scenes/ui/surveillance.tscn"

const IVORY := Color("#f0eadb")
const MUTED := Color("#c7c5b7")
const AMBER := Color("#d9ae6c")

var player: FieldPlayer
var joystick: VirtualJoystick
var look_area: LookArea
var interaction_button: Button
var objective_title_label: Label
var objective_detail_label: Label
var notification_label: Label
var pda_overlay: Control
var pda_objective_label: Label
var pda_detail_label: Label
var pda_log_label: Label
var binocular_button: Button
var notification_tween: Tween

func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	var savanna := SavannaWorld.new()
	add_child(savanna)
	var terrain := savanna.get_node("Terrain") as MeshInstance3D
	terrain.create_trimesh_collision()
	_create_player(savanna)
	_create_hud()
	GameState.objective_changed.connect(_on_objective_changed)
	GameState.notification_requested.connect(_show_notification)
	_on_objective_changed(GameState.objective_title, GameState.objective_detail)
	_update_pda()
	_show_notification("Turno de campo · Estación del sector A")

func _create_player(savanna: SavannaWorld) -> void:
	player = FieldPlayer.new()
	var floor_height := savanna.ground_height(0.0, 48.0) + 0.27
	if GameState.has_field_return_state:
		player.position = GameState.field_return_position
		player.rotation.y = GameState.field_return_rotation
		player.pitch = GameState.field_return_pitch
		GameState.has_field_return_state = false
	else:
		player.position = Vector3(0.0, floor_height, 48.0)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.72
	collision.shape = capsule
	collision.position.y = 0.86
	player.add_child(collision)
	add_child(player)
	player.interaction_target_changed.connect(_on_interaction_target_changed)
	player.interaction_requested.connect(_on_interaction_requested)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	# Look input occupies the open right half of the screen; visible controls sit above it.
	look_area = LookArea.new()
	look_area.anchor_left = 0.43
	look_area.anchor_right = 1.0
	look_area.anchor_top = 0.12
	look_area.anchor_bottom = 1.0
	look_area.offset_bottom = -12
	look_area.look_delta.connect(player.apply_look)
	root.add_child(look_area)

	joystick = VirtualJoystick.new()
	joystick.anchor_left = 0.025
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 0
	joystick.offset_top = -198
	joystick.offset_right = 178
	joystick.offset_bottom = -20
	joystick.vector_changed.connect(player.set_move_vector)
	root.add_child(joystick)

	var objective_panel := PanelContainer.new()
	objective_panel.position = Vector2(24, 22)
	objective_panel.custom_minimum_size = Vector2(390, 108)
	objective_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.035, 0.027, 0.84), Color(0.72, 0.66, 0.49, 0.36), 8))
	root.add_child(objective_panel)
	var objective_margin := MarginContainer.new()
	objective_margin.add_theme_constant_override("margin_left", 16)
	objective_margin.add_theme_constant_override("margin_right", 16)
	objective_margin.add_theme_constant_override("margin_top", 10)
	objective_margin.add_theme_constant_override("margin_bottom", 10)
	objective_panel.add_child(objective_margin)
	var objective_column := VBoxContainer.new()
	objective_column.add_theme_constant_override("separation", 4)
	objective_margin.add_child(objective_column)
	objective_column.add_child(_label("OBJETIVO ACTUAL", 13, AMBER, true))
	objective_title_label = _label("", 19, IVORY, true)
	objective_column.add_child(objective_title_label)
	objective_detail_label = _label("", 15, MUTED)
	objective_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_column.add_child(objective_detail_label)

	var pda_button := _button("DISPOSITIVO", false)
	pda_button.anchor_left = 1.0
	pda_button.anchor_right = 1.0
	pda_button.offset_left = -208
	pda_button.offset_right = -24
	pda_button.offset_top = 22
	pda_button.offset_bottom = 80
	pda_button.pressed.connect(_toggle_pda)
	root.add_child(pda_button)

	binocular_button = _button("BINOCULARES", false)
	binocular_button.anchor_left = 1.0
	binocular_button.anchor_right = 1.0
	binocular_button.anchor_top = 1.0
	binocular_button.anchor_bottom = 1.0
	binocular_button.offset_left = -202
	binocular_button.offset_right = -24
	binocular_button.offset_top = -82
	binocular_button.offset_bottom = -22
	binocular_button.pressed.connect(_toggle_binoculars)
	root.add_child(binocular_button)

	interaction_button = _button("E  ·  INTERACTUAR", true)
	interaction_button.anchor_left = 0.5
	interaction_button.anchor_right = 0.5
	interaction_button.anchor_top = 1.0
	interaction_button.anchor_bottom = 1.0
	interaction_button.offset_left = -140
	interaction_button.offset_right = 140
	interaction_button.offset_top = -96
	interaction_button.offset_bottom = -26
	interaction_button.visible = false
	interaction_button.pressed.connect(player.try_interact)
	root.add_child(interaction_button)

	var reticle := _label("+", 23, Color(0.96, 0.94, 0.84, 0.76), true)
	reticle.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	reticle.position = Vector2(-7, -16)
	root.add_child(reticle)

	notification_label = _label("", 17, IVORY, true)
	notification_label.anchor_left = 0.5
	notification_label.anchor_right = 0.5
	notification_label.anchor_top = 1.0
	notification_label.anchor_bottom = 1.0
	notification_label.offset_left = -300
	notification_label.offset_right = 300
	notification_label.offset_top = -160
	notification_label.offset_bottom = -125
	notification_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notification_label.visible = false
	root.add_child(notification_label)

	_create_pda(root)

func _create_pda(root: Control) -> void:
	pda_overlay = Control.new()
	pda_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pda_overlay.visible = false
	root.add_child(pda_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.008, 0.012, 0.009, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pda_overlay.add_child(dim)

	var device := PanelContainer.new()
	device.set_anchors_preset(Control.PRESET_CENTER)
	device.position = Vector2(-350, -235)
	device.custom_minimum_size = Vector2(700, 470)
	device.add_theme_stylebox_override("panel", _panel_style(Color("#182018"), Color(0.70, 0.66, 0.53, 0.72), 16))
	pda_overlay.add_child(device)

	var inset := MarginContainer.new()
	inset.add_theme_constant_override("margin_left", 24)
	inset.add_theme_constant_override("margin_right", 24)
	inset.add_theme_constant_override("margin_top", 21)
	inset.add_theme_constant_override("margin_bottom", 19)
	device.add_child(inset)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	inset.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var header_text := VBoxContainer.new()
	header_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_text.add_child(_label("DISPOSITIVO DE CAMPO", 22, IVORY, true))
	header_text.add_child(_label("RESERVA · SECTOR A", 14, MUTED, true))
	header.add_child(header_text)
	var close := _button("CERRAR", false)
	close.custom_minimum_size = Vector2(116, 48)
	close.pressed.connect(_toggle_pda)
	header.add_child(close)

	var divider := HSeparator.new()
	divider.add_theme_color_override("separator", Color(0.72, 0.69, 0.55, 0.38))
	column.add_child(divider)

	column.add_child(_label("ORDEN DE TRABAJO", 14, AMBER, true))
	pda_objective_label = _label("", 23, IVORY, true)
	column.add_child(pda_objective_label)
	pda_detail_label = _label("", 17, MUTED)
	pda_detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(pda_detail_label)

	var log_title := _label("REGISTRO DE OBSERVACIONES", 14, AMBER, true)
	column.add_child(log_title)
	pda_log_label = _label("Todavía no hay observaciones registradas.", 16, IVORY)
	pda_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pda_log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(pda_log_label)

func _on_objective_changed(title: String, detail: String) -> void:
	if is_instance_valid(objective_title_label):
		objective_title_label.text = title
		objective_detail_label.text = detail
	_update_pda()

func _on_interaction_target_changed(title: String, detail: String, available: bool) -> void:
	if not is_instance_valid(interaction_button):
		return
	interaction_button.visible = available and not pda_overlay.visible
	if available:
		interaction_button.text = "E  ·  " + title.to_upper()
		interaction_button.tooltip_text = detail

func _on_interaction_requested(action_id: String, target: Area3D) -> void:
	match action_id:
		"briefing":
			GameState.read_shift_briefing()
		"terminal":
			_store_player_position()
			get_tree().change_scene_to_file(SurveillanceScene)
		"radio":
			GameState.notify("Radio · Canal de guardaparques: sector A, comprueba la charca durante tu primera ronda.")
		"water_point":
			GameState.check_water_point()
		"observe_animal":
			GameState.record_animal_observation(
				str(target.get_meta("animal_id", "WILD-000")),
				str(target.get_meta("species", "unknown"))
			)
	_update_pda()

func _store_player_position() -> void:
	GameState.field_return_position = player.global_position
	GameState.field_return_rotation = player.rotation.y
	GameState.field_return_pitch = player.pitch
	GameState.has_field_return_state = true

func _toggle_binoculars() -> void:
	player.set_zoom(not player.zoomed)
	binocular_button.text = "VISTA NORMAL" if player.zoomed else "BINOCULARES"

func _toggle_pda() -> void:
	pda_overlay.visible = not pda_overlay.visible
	player.set_process(not pda_overlay.visible)
	player.set_physics_process(not pda_overlay.visible)
	look_area.mouse_filter = Control.MOUSE_FILTER_IGNORE if pda_overlay.visible else Control.MOUSE_FILTER_STOP
	joystick.visible = not pda_overlay.visible
	interaction_button.visible = false if pda_overlay.visible else is_instance_valid(player.current_target)
	if not pda_overlay.visible and not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_pda()

func _update_pda() -> void:
	if not is_instance_valid(pda_objective_label):
		return
	pda_objective_label.text = GameState.objective_title
	pda_detail_label.text = GameState.objective_detail
	if GameState.observation_log.is_empty():
		pda_log_label.text = "Todavía no hay observaciones registradas."
	else:
		pda_log_label.text = "\n".join(GameState.observation_log)

func _show_notification(message: String) -> void:
	if not is_instance_valid(notification_label):
		return
	notification_label.text = message
	notification_label.visible = true
	notification_label.modulate.a = 1.0
	if is_instance_valid(notification_tween):
		notification_tween.kill()
	notification_tween = create_tween()
	notification_tween.tween_interval(2.7)
	notification_tween.tween_property(notification_label, "modulate:a", 0.0, 0.35)
	notification_tween.finished.connect(func(): notification_label.visible = false)

func _button(value: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(176, 58)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 17)
	button.add_theme_color_override("font_color", IVORY)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.15, 0.20, 0.13, 0.94) if primary else Color(0.025, 0.039, 0.028, 0.86), Color(0.84, 0.68, 0.42, 0.72) if primary else Color(0.70, 0.69, 0.56, 0.32), 8))
	button.add_theme_stylebox_override("hover", _panel_style(Color(0.20, 0.27, 0.16, 0.98), Color(0.91, 0.76, 0.50, 0.88), 8))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.10, 0.14, 0.09, 1.0), AMBER, 8))
	return button

func _label(value: String, size: int, color: Color, strong: bool = false) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if strong:
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.28))
		label.add_theme_constant_override("outline_size", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _panel_style(color: Color, border: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 15
	style.content_margin_right = 15
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style
