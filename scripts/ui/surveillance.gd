extends Control

const WildlifeCameraFeedScript = preload("res://scripts/ui/camera_feed.gd")
const MainMenuScene = "res://scenes/ui/main_menu.tscn"
const FieldScene = "res://scenes/world/savanna_field.tscn"

const IVORY := Color("#e4dcc7")
const MUTED := Color("#9ea58e")
const AMBER := Color("#d8ad6b")
const PANEL := Color(0.045, 0.065, 0.047, 0.98)
const CAMERA_INFO := {
    "CAM-01": {"name":"WATERHOLE WEST", "sector":"A1 · ZEBRA PLAINS", "range":"140 m"},
    "CAM-02": {"name":"ACACIA CORRIDOR", "sector":"A2 · GIRAFFE RANGE", "range":"165 m"},
    "CAM-03": {"name":"NORTH RIDGE", "sector":"A3 · OVERLOOK", "range":"220 m"}
}

var feed: WildlifeCameraFeed
var active_camera: String = "CAM-01"
var active_mode: String = "COLOR"
var camera_buttons: Dictionary = {}
var mode_buttons: Dictionary = {}
var camera_title: Label
var camera_subtitle: Label

func _ready() -> void:
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
    _build_interface()
    _select_camera("CAM-01")

func _build_interface() -> void:
    var background := ColorRect.new()
    background.color = Color("#0d1510")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 25)
    margin.add_theme_constant_override("margin_right", 25)
    margin.add_theme_constant_override("margin_top", 19)
    margin.add_theme_constant_override("margin_bottom", 16)
    add_child(margin)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 13)
    margin.add_child(layout)

    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 64
    layout.add_child(header)
    var logo := TextureRect.new()
    logo.texture = load("res://assets/branding/wild_unknown_logo.svg")
    logo.custom_minimum_size = Vector2(54, 54)
    logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    header.add_child(logo)

    var title_column := VBoxContainer.new()
    title_column.alignment = BoxContainer.ALIGNMENT_CENTER
    title_column.add_child(_label("WILD UNKNOWN", 19, IVORY, true))
    title_column.add_child(_label("OPERATIONS / SURVEILLANCE NETWORK", 10, MUTED, true))
    header.add_child(title_column)

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(spacer)

    var shift := VBoxContainer.new()
    shift.alignment = BoxContainer.ALIGNMENT_CENTER
    shift.add_child(_label("SHIFT 01  /  FRIDAY", 11, AMBER, true))
    shift.add_child(_label("06:42  ·  DRY SEASON  ·  CLEAR", 12, IVORY))
    header.add_child(shift)

    var menu_button := _button("MAIN MENU", false)
    menu_button.custom_minimum_size = Vector2(145, 46)
    menu_button.pressed.connect(_return_to_menu)
    header.add_child(menu_button)

    var divider := HSeparator.new()
    divider.add_theme_color_override("separator", Color(0.64, 0.68, 0.54, 0.28))
    layout.add_child(divider)

    var body := HBoxContainer.new()
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 14)
    layout.add_child(body)
    body.add_child(_build_camera_sidebar())

    var center := VBoxContainer.new()
    center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center.size_flags_vertical = Control.SIZE_EXPAND_FILL
    center.add_theme_constant_override("separation", 10)
    body.add_child(center)

    var feed_heading := HBoxContainer.new()
    feed_heading.custom_minimum_size.y = 36
    center.add_child(feed_heading)
    var feed_title_column := VBoxContainer.new()
    feed_title_column.add_theme_constant_override("separation", 1)
    feed_heading.add_child(feed_title_column)
    camera_title = _label("CAM-01  /  WATERHOLE WEST", 15, IVORY, true)
    feed_title_column.add_child(camera_title)
    camera_subtitle = _label("SECTOR A1  ·  ZEBRA PLAINS  ·  RANGE 140 M", 9, MUTED, true)
    feed_title_column.add_child(camera_subtitle)
    var feed_spacer := Control.new()
    feed_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    feed_heading.add_child(feed_spacer)
    var live := _label("●  LIVE SIGNAL", 11, Color("#b3c68c"), true)
    live.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    feed_heading.add_child(live)

    var feed_shell := PanelContainer.new()
    feed_shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    feed_shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
    feed_shell.add_theme_stylebox_override("panel", _panel_style(Color("#080d09"), Color(0.72, 0.67, 0.49, 0.50), 10))
    center.add_child(feed_shell)
    var feed_margin := MarginContainer.new()
    feed_margin.add_theme_constant_override("margin_left", 5)
    feed_margin.add_theme_constant_override("margin_right", 5)
    feed_margin.add_theme_constant_override("margin_top", 5)
    feed_margin.add_theme_constant_override("margin_bottom", 5)
    feed_shell.add_child(feed_margin)
    feed = WildlifeCameraFeedScript.new()
    feed.custom_minimum_size = Vector2(0, 540)
    feed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    feed.size_flags_vertical = Control.SIZE_EXPAND_FILL
    feed_margin.add_child(feed)

    var mode_row := HBoxContainer.new()
    mode_row.add_theme_constant_override("separation", 8)
    center.add_child(mode_row)
    mode_row.add_child(_label("IMAGE MODE", 10, MUTED, true))
    var mode_spacer := Control.new()
    mode_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    mode_row.add_child(mode_spacer)
    for mode in ["COLOR", "IR MONO", "IR GREEN"]:
        var mode_button := _button(mode, mode == "COLOR")
        mode_button.custom_minimum_size = Vector2(120, 39)
        mode_button.pressed.connect(_on_mode_selected.bind(mode))
        mode_buttons[mode] = mode_button
        mode_row.add_child(mode_button)

    body.add_child(_build_telemetry_panel())

    var footer := HBoxContainer.new()
    footer.custom_minimum_size.y = 26
    layout.add_child(footer)
    footer.add_child(_label("● ALL 3 CAMERAS ONLINE", 10, Color("#a9bc86"), true))
    var footer_spacer := Control.new()
    footer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    footer.add_child(footer_spacer)
    footer.add_child(_label("FIELD NETWORK  /  RESERVE OPERATIONS", 10, MUTED, true))

func _build_camera_sidebar() -> Control:
    var panel := PanelContainer.new()
    panel.custom_minimum_size.x = 258
    panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel.add_theme_stylebox_override("panel", _panel_style(PANEL, Color(0.62, 0.67, 0.54, 0.24), 12))
    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 15)
    margin.add_theme_constant_override("margin_right", 15)
    margin.add_theme_constant_override("margin_top", 16)
    margin.add_theme_constant_override("margin_bottom", 13)
    panel.add_child(margin)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    margin.add_child(column)
    column.add_child(_label("CAMERA DIRECTORY", 11, AMBER, true))
    column.add_child(_label("SAVANNA SECTOR / 03 NODES", 9, MUTED))
    for id in ["CAM-01", "CAM-02", "CAM-03"]:
        var button := _button(id, false)
        button.custom_minimum_size = Vector2(0, 67)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.pressed.connect(_on_camera_selected.bind(id))
        camera_buttons[id] = button
        column.add_child(button)
        column.add_child(_label(CAMERA_INFO[id]["name"], 10, IVORY, true))
        column.add_child(_label(CAMERA_INFO[id]["sector"], 9, MUTED, true))

    var line := HSeparator.new()
    line.add_theme_color_override("separator", Color(0.68, 0.68, 0.56, 0.23))
    column.add_child(line)
    column.add_child(_label("INSTALLATION MAP", 10, AMBER, true))
    var map := _map_diagram()
    map.custom_minimum_size = Vector2(0, 180)
    column.add_child(map)
    var notes := _label("Fixed trail units positioned around the water point, acacia route, and northern ridge.", 10, MUTED)
    notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    column.add_child(notes)

    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_child(spacer)
    var field := _button("FIELD INSPECTION", true)
    field.custom_minimum_size.y = 51
    field.pressed.connect(_open_field)
    column.add_child(field)
    return panel

func _build_telemetry_panel() -> Control:
    var panel := PanelContainer.new()
    panel.custom_minimum_size.x = 300
    panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel.add_theme_stylebox_override("panel", _panel_style(PANEL, Color(0.62, 0.67, 0.54, 0.24), 12))
    var margin := MarginContainer.new()
    margin.add_theme_constant_override("margin_left", 17)
    margin.add_theme_constant_override("margin_right", 17)
    margin.add_theme_constant_override("margin_top", 17)
    margin.add_theme_constant_override("margin_bottom", 15)
    panel.add_child(margin)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 13)
    margin.add_child(column)
    column.add_child(_label("SYSTEM TELEMETRY", 11, AMBER, true))
    column.add_child(_label("CAMERA STATUS", 9, MUTED, true))
    column.add_child(_telemetry_row("POWER", "100%"))
    column.add_child(_telemetry_row("SIGNAL", "STABLE"))
    column.add_child(_telemetry_row("STORAGE", "68% FREE"))
    column.add_child(_telemetry_row("LAST SYNC", "06:41:52"))
    var line := HSeparator.new()
    line.add_theme_color_override("separator", Color(0.68, 0.68, 0.56, 0.23))
    column.add_child(line)
    column.add_child(_label("RECENT OBSERVATIONS", 10, AMBER, true))
    column.add_child(_event_card("06:38", "ZEBRA GROUP", "Four individuals near the western water point."))
    column.add_child(_event_card("06:21", "GIRAFFE MOVEMENT", "Two individuals entering the acacia corridor."))
    column.add_child(_event_card("05:57", "CAMERA NETWORK", "Night mode disabled at sunrise."))
    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_child(spacer)
    column.add_child(_label("NO UNRESOLVED INCIDENTS", 9, Color("#a9bc86"), true))
    return panel

func _map_diagram() -> Control:
    var map := Control.new()
    map.draw.connect(func():
        var rect := map.size
        var center := rect * 0.5
        map.draw_rect(Rect2(Vector2(7, 8), rect - Vector2(14, 16)), Color(0.12, 0.18, 0.12, 0.55), true)
        map.draw_line(Vector2(24, rect.y - 28), Vector2(rect.x - 24, 34), Color(0.61, 0.58, 0.39, 0.48), 2.0)
        map.draw_arc(center, 48.0, 0.0, TAU, 48, Color(0.61, 0.58, 0.39, 0.38), 1.2)
        var points := [Vector2(38, rect.y - 46), Vector2(rect.x - 46, 46), Vector2(center.x, 30)]
        for point in points:
            map.draw_circle(point, 8.0, Color("#d7a45c"))
            map.draw_circle(point, 3.0, Color("#111a13"))
    )
    return map

func _on_camera_selected(camera_id: String) -> void:
    _select_camera(camera_id)

func _on_mode_selected(mode: String) -> void:
    _set_mode(mode)

func _select_camera(camera_id: String) -> void:
    active_camera = camera_id
    if is_instance_valid(feed):
        feed.set_camera_profile(camera_id)
    var data: Dictionary = CAMERA_INFO[camera_id]
    if is_instance_valid(camera_title):
        camera_title.text = camera_id + "  /  " + data["name"]
    if is_instance_valid(camera_subtitle):
        camera_subtitle.text = data["sector"] + "  ·  RANGE " + data["range"]
    for id in camera_buttons.keys():
        var button: Button = camera_buttons[id]
        button.add_theme_stylebox_override("normal", _panel_style(Color(0.13, 0.18, 0.12, 0.95) if id == camera_id else Color(0.07, 0.10, 0.075, 0.75), Color(0.79, 0.65, 0.39, 0.72) if id == camera_id else Color(0.55, 0.62, 0.49, 0.20), 8))

func _set_mode(mode: String) -> void:
    active_mode = mode
    if is_instance_valid(feed):
        feed.set_signal_mode(mode)
    for key in mode_buttons.keys():
        var button: Button = mode_buttons[key]
        button.add_theme_stylebox_override("normal", _panel_style(Color(0.16, 0.20, 0.13, 1.0) if key == mode else Color(0.05, 0.08, 0.06, 0.86), Color(0.82, 0.67, 0.42, 0.74) if key == mode else Color(0.58, 0.65, 0.52, 0.20), 7))

func _telemetry_row(key: String, value: String) -> HBoxContainer:
    var row := HBoxContainer.new()
    row.add_child(_label(key, 10, MUTED, true))
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(spacer)
    row.add_child(_label(value, 10, IVORY, true))
    return row

func _event_card(time: String, title: String, description: String) -> VBoxContainer:
    var item := VBoxContainer.new()
    item.add_theme_constant_override("separation", 3)
    item.add_child(_label(time + "  /  " + title, 10, IVORY, true))
    var detail := _label(description, 9, MUTED)
    detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    item.add_child(detail)
    return item

func _button(text_value: String, primary: bool) -> Button:
    var button := Button.new()
    button.text = text_value
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_font_size_override("font_size", 11)
    button.add_theme_color_override("font_color", IVORY)
    button.add_theme_color_override("font_hover_color", Color.WHITE)
    button.add_theme_stylebox_override("normal", _panel_style(Color(0.13, 0.18, 0.12, 0.92) if primary else Color(0.07, 0.10, 0.075, 0.82), Color(0.79, 0.65, 0.39, 0.65) if primary else Color(0.55, 0.62, 0.49, 0.24), 8))
    button.add_theme_stylebox_override("hover", _panel_style(Color(0.18, 0.23, 0.15, 1), Color(0.85, 0.72, 0.48, 0.82), 8))
    button.add_theme_stylebox_override("pressed", _panel_style(Color(0.10, 0.14, 0.09, 1), AMBER, 8))
    return button

func _label(text_value: String, size: int, color: Color, strong: bool = false) -> Label:
    var label := Label.new()
    label.text = text_value
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    if strong:
        label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.15))
    return label

func _panel_style(color: Color, border: Color, radius: int) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(radius)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    return style

func _return_to_menu() -> void:
    get_tree().change_scene_to_file(MainMenuScene)

func _open_field() -> void:
    get_tree().change_scene_to_file(FieldScene)
