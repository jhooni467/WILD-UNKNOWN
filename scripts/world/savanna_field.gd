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

    var top := PanelContainer.new()
    top.position = Vector2(28, 24)
    top.custom_minimum_size = Vector2(470, 74)
    top.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.055, 0.04, 0.82), Color(0.74, 0.69, 0.52, 0.38), 10))
    root.add_child(top)
    var top_row := HBoxContainer.new()
    top_row.add_theme_constant_override("separation", 13)
    top.add_child(top_row)
    var logo := TextureRect.new()
    logo.texture = load("res://assets/branding/icon.svg")
    logo.custom_minimum_size = Vector2(47, 47)
    logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    top_row.add_child(logo)
    var title_column := VBoxContainer.new()
    title_column.alignment = BoxContainer.ALIGNMENT_CENTER
    title_column.add_child(_label("FIELD OBSERVATION", 14, Color("#e4dcc7"), true))
    title_column.add_child(_label("SAVANNA / SECTOR A  ·  06:42", 10, Color("#a9ae94"), true))
    top_row.add_child(title_column)

    var operations := _button("OPERATIONS ROOM", false)
    operations.anchor_left = 1.0
    operations.anchor_right = 1.0
    operations.offset_left = -218
    operations.offset_right = -28
    operations.offset_top = 24
    operations.offset_bottom = 78
    operations.pressed.connect(_return_to_operations)
    root.add_child(operations)

    var hint := _label("WASD / LEFT STICK TO MOVE     ·     DRAG RIGHT SIDE TO LOOK", 10, Color("#ddd5bd"), true)
    hint.anchor_left = 0.5
    hint.anchor_right = 0.5
    hint.anchor_top = 1.0
    hint.anchor_bottom = 1.0
    hint.offset_left = -280
    hint.offset_right = 280
    hint.offset_top = -35
    hint.offset_bottom = -13
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    root.add_child(hint)

    var joystick := VirtualJoystick.new()
    joystick.anchor_left = 0.03
    joystick.anchor_top = 1.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 0
    joystick.offset_top = -220
    joystick.offset_right = 190
    joystick.offset_bottom = -30
    joystick.vector_changed.connect(player.set_move_vector)
    root.add_child(joystick)

    var look_area := LookArea.new()
    look_area.anchor_left = 0.45
    look_area.anchor_right = 1.0
    look_area.anchor_top = 0.12
    look_area.anchor_bottom = 1.0
    look_area.offset_bottom = -18
    look_area.look_delta.connect(player.apply_look)
    root.add_child(look_area)

    binocular_button = _button("BINOCULARS", true)
    binocular_button.anchor_left = 1.0
    binocular_button.anchor_right = 1.0
    binocular_button.anchor_top = 1.0
    binocular_button.anchor_bottom = 1.0
    binocular_button.offset_left = -220
    binocular_button.offset_right = -28
    binocular_button.offset_top = -92
    binocular_button.offset_bottom = -34
    binocular_button.pressed.connect(_toggle_binoculars)
    root.add_child(binocular_button)

    var notes_button := _button("FIELD NOTES", false)
    notes_button.anchor_left = 1.0
    notes_button.anchor_right = 1.0
    notes_button.offset_left = -218
    notes_button.offset_right = -28
    notes_button.offset_top = 92
    notes_button.offset_bottom = 146
    notes_button.pressed.connect(_toggle_notes)
    root.add_child(notes_button)

    notes_panel = PanelContainer.new()
    notes_panel.anchor_left = 1.0
    notes_panel.anchor_right = 1.0
    notes_panel.offset_left = -440
    notes_panel.offset_right = -28
    notes_panel.offset_top = 158
    notes_panel.offset_bottom = 270
    notes_panel.visible = false
    notes_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.055, 0.04, 0.92), Color(0.74, 0.69, 0.52, 0.38), 10))
    root.add_child(notes_panel)
    var notes_margin := MarginContainer.new()
    notes_margin.add_theme_constant_override("margin_left", 14)
    notes_margin.add_theme_constant_override("margin_right", 14)
    notes_margin.add_theme_constant_override("margin_top", 9)
    notes_margin.add_theme_constant_override("margin_bottom", 9)
    notes_panel.add_child(notes_margin)
    var notes_column := VBoxContainer.new()
    notes_column.add_child(_label("OBSERVATION LOG", 11, Color("#d8ad6b"), true))
    var notes_text := _label("Giraffes browsing along the eastern acacia line. Zebra group near the western water point.", 10, Color("#e4dcc7"))
    notes_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    notes_column.add_child(notes_text)
    notes_margin.add_child(notes_column)

func _toggle_binoculars() -> void:
    player.set_zoom(not player.zoomed)
    binocular_button.text = "NORMAL VIEW" if player.zoomed else "BINOCULARS"

func _toggle_notes() -> void:
    notes_panel.visible = not notes_panel.visible

func _return_to_operations() -> void:
    get_tree().change_scene_to_file(SurveillanceScene)

func _button(text_value: String, primary: bool) -> Button:
    var button := Button.new()
    button.text = text_value
    button.custom_minimum_size = Vector2(190, 54)
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 10)
    button.add_theme_color_override("font_color", Color("#e4dcc7"))
    button.add_theme_stylebox_override("normal", _panel_style(Color(0.12, 0.17, 0.11, 0.90) if primary else Color(0.04, 0.065, 0.047, 0.86), Color(0.79, 0.65, 0.39, 0.65) if primary else Color(0.71, 0.71, 0.59, 0.26), 8))
    button.add_theme_stylebox_override("hover", _panel_style(Color(0.18, 0.23, 0.15, 0.98), Color(0.85, 0.72, 0.48, 0.82), 8))
    return button

func _label(text_value: String, size: int, color: Color, strong: bool = false) -> Label:
    var label := Label.new()
    label.text = text_value
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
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
