extends Control

const SavannaWorld = preload("res://scripts/world/savanna_world.gd")
const SurveillanceScene = "res://scenes/ui/surveillance.tscn"
const FieldScene = "res://scenes/world/savanna_field.tscn"

const IVORY := Color("#e4dcc7")
const MUTED := Color("#a9ae94")
const AMBER := Color("#d7a45c")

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
    shade.color = Color(0.015, 0.027, 0.018, 0.54)
    add_child(shade)

    var gradient := ColorRect.new()
    gradient.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    gradient.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var shader := Shader.new()
    shader.code = """
shader_type canvas_item;
void fragment() {
    float left = 1.0 - smoothstep(0.0, 0.72, UV.x);
    float bottom = smoothstep(0.50, 1.0, UV.y);
    float vignette = 1.0 - smoothstep(0.20, 0.98, distance(UV, vec2(0.52, 0.50)));
    vec3 tone = vec3(0.018, 0.035, 0.024);
    float alpha = clamp(0.34 + left * 0.48 + bottom * 0.15 + (1.0 - vignette) * 0.12, 0.0, 0.88);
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
    margin.add_theme_constant_override("margin_left", 64)
    margin.add_theme_constant_override("margin_right", 64)
    margin.add_theme_constant_override("margin_top", 44)
    margin.add_theme_constant_override("margin_bottom", 34)
    add_child(margin)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 22)
    margin.add_child(layout)

    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 94
    header.add_theme_constant_override("separation", 18)
    layout.add_child(header)

    var logo := TextureRect.new()
    logo.texture = load("res://assets/branding/wild_unknown_logo.svg")
    logo.custom_minimum_size = Vector2(82, 82)
    logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    header.add_child(logo)

    var brand := VBoxContainer.new()
    brand.alignment = BoxContainer.ALIGNMENT_CENTER
    brand.add_theme_constant_override("separation", 2)
    header.add_child(brand)
    brand.add_child(_label("WILD UNKNOWN", 34, IVORY, true))
    brand.add_child(_label("WILDLIFE OBSERVATION & RESEARCH COMPLEX", 11, MUTED, true))

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(spacer)
    var status := _label("FIELD NETWORK  /  ONLINE", 12, Color("#b8c7a1"), true)
    status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(status)

    var content := HBoxContainer.new()
    content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation", 64)
    layout.add_child(content)

    var left := VBoxContainer.new()
    left.custom_minimum_size.x = 555
    left.size_flags_vertical = Control.SIZE_EXPAND_FILL
    left.alignment = BoxContainer.ALIGNMENT_CENTER
    left.add_theme_constant_override("separation", 18)
    content.add_child(left)

    left.add_child(_label("RESERVE OPERATIONS  /  SHIFT 01", 12, AMBER, true))
    var headline := _label("A living reserve.\nAn unknown presence.", 43, IVORY, true)
    headline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    left.add_child(headline)
    var description := _label("Monitor the wildlife. Learn its routines. Keep a record of what does not belong.", 17, Color("#c7c5b1"))
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    left.add_child(description)

    var buttons := VBoxContainer.new()
    buttons.add_theme_constant_override("separation", 11)
    buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    left.add_child(buttons)
    buttons.add_child(_menu_button("CONTINUE SHIFT", "Open the operations room", "res://assets/icons/camera.svg", true, _open_surveillance))
    buttons.add_child(_menu_button("FIELD OBSERVATION", "Enter the savanna sector", "res://assets/icons/field.svg", false, _open_field))
    buttons.add_child(_menu_button("FIELD ARCHIVE", "Review collected observations", "res://assets/icons/archive.svg", false, _open_archive))

    var right := PanelContainer.new()
    right.custom_minimum_size = Vector2(430, 0)
    right.size_flags_vertical = Control.SIZE_SHRINK_CENTER
    right.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.055, 0.039, 0.82), Color(0.68, 0.62, 0.45, 0.38), 18))
    content.add_child(right)
    var inset := MarginContainer.new()
    inset.add_theme_constant_override("margin_left", 25)
    inset.add_theme_constant_override("margin_right", 25)
    inset.add_theme_constant_override("margin_top", 24)
    inset.add_theme_constant_override("margin_bottom", 24)
    right.add_child(inset)
    var card := VBoxContainer.new()
    card.add_theme_constant_override("separation", 15)
    inset.add_child(card)
    card.add_child(_label("CURRENTLY MONITORED", 11, AMBER, true))
    card.add_child(_label("SECTOR A / THE ACACIA BASIN", 21, IVORY, true))
    card.add_child(_label("Savanna · East reserve", 13, MUTED))
    var divider := HSeparator.new()
    divider.add_theme_color_override("separator", Color(0.72, 0.68, 0.54, 0.30))
    card.add_child(divider)
    var stats := HBoxContainer.new()
    stats.add_theme_constant_override("separation", 20)
    card.add_child(stats)
    stats.add_child(_stat("06:42", "LOCAL TIME"))
    stats.add_child(_stat("DRY", "SEASON"))
    stats.add_child(_stat("CLEAR", "WEATHER"))
    card.add_child(_label("FIRST SPECIES IN THIS SECTOR", 10, AMBER, true))
    card.add_child(_species_row("GIRAFFE", "GIR-001 / GIR-002", "res://assets/icons/field.svg"))
    card.add_child(_species_row("PLAINS ZEBRA", "ZEB-001 — ZEB-004", "res://assets/icons/archive.svg"))
    card.add_child(_label("3 CAMERA INSTALLATIONS  ·  SIGNAL STABLE", 10, MUTED, true))

    var footer := HBoxContainer.new()
    layout.add_child(footer)
    footer.add_child(_label("WILD UNKNOWN  /  VISUAL FOUNDATION 0.1", 10, Color("#909783"), true))
    var footer_spacer := Control.new()
    footer_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    footer.add_child(footer_spacer)
    footer.add_child(_label("LANDSCAPE PRESENTATION  ·  FULL SCREEN", 10, Color("#909783"), true))

func _menu_button(text: String, detail: String, icon_path: String, primary: bool, action: Callable) -> Button:
    var button := Button.new()
    button.custom_minimum_size = Vector2(0, 73)
    button.alignment = HORIZONTAL_ALIGNMENT_LEFT
    button.focus_mode = Control.FOCUS_NONE
    button.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.12, 0.08, 0.91) if primary else Color(0.04, 0.065, 0.047, 0.76), Color(0.79, 0.65, 0.39, 0.75) if primary else Color(0.73, 0.73, 0.61, 0.20), 9))
    button.add_theme_stylebox_override("hover", _panel_style(Color(0.14, 0.18, 0.11, 0.95), Color(0.85, 0.72, 0.48, 0.86), 9))
    button.add_theme_stylebox_override("pressed", _panel_style(Color(0.10, 0.14, 0.09, 1), AMBER, 9))
    button.add_theme_color_override("font_color", IVORY)
    button.add_theme_color_override("font_hover_color", Color.WHITE)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 17)
    row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    button.add_child(row)
    var icon := TextureRect.new()
    icon.texture = load(icon_path)
    icon.custom_minimum_size = Vector2(32, 32)
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    row.add_child(icon)
    var text_column := VBoxContainer.new()
    text_column.alignment = BoxContainer.ALIGNMENT_CENTER
    text_column.add_theme_constant_override("separation", 2)
    row.add_child(text_column)
    text_column.add_child(_label(text, 15, IVORY, true))
    text_column.add_child(_label(detail, 10, MUTED))
    var arrow := _label("↗", 20, AMBER, true)
    arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    arrow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    row.add_child(arrow)
    button.pressed.connect(action)
    return button

func _stat(value: String, caption: String) -> VBoxContainer:
    var column := VBoxContainer.new()
    column.add_child(_label(value, 19, IVORY, true))
    column.add_child(_label(caption, 9, MUTED, true))
    return column

func _species_row(name: String, detail: String, icon_path: String) -> HBoxContainer:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 12)
    var icon := TextureRect.new()
    icon.texture = load(icon_path)
    icon.custom_minimum_size = Vector2(30, 30)
    icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    row.add_child(icon)
    var labels := VBoxContainer.new()
    labels.add_child(_label(name, 13, IVORY, true))
    labels.add_child(_label(detail, 10, MUTED))
    row.add_child(labels)
    return row

func _label(text_value: String, size: int, color: Color, strong: bool = false) -> Label:
    var label := Label.new()
    label.text = text_value
    label.add_theme_font_size_override("font_size", size)
    label.add_theme_color_override("font_color", color)
    if strong:
        label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.16))
    return label

func _panel_style(color: Color, border: Color, radius: int) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.border_color = border
    style.set_border_width_all(1)
    style.set_corner_radius_all(radius)
    style.shadow_color = Color(0, 0, 0, 0.26)
    style.shadow_size = 12
    style.content_margin_left = 17
    style.content_margin_right = 17
    style.content_margin_top = 11
    style.content_margin_bottom = 11
    return style

func _open_surveillance() -> void:
    get_tree().change_scene_to_file(SurveillanceScene)

func _open_field() -> void:
    get_tree().change_scene_to_file(FieldScene)

func _open_archive() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "FIELD ARCHIVE"
    dialog.dialog_text = "No observations have been archived yet.\nStart a shift and document the first sightings."
    add_child(dialog)
    dialog.popup_centered()
