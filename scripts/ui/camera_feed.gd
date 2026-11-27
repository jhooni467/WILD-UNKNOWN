extends Control
class_name WildlifeCameraFeed

const SavannaWorld = preload("res://scripts/world/savanna_world.gd")

var feed_viewport: SubViewport
var feed_camera: Camera3D
var image: TextureRect
var signal_material: ShaderMaterial
var camera_name_label: Label
var mode_label: Label

const CAMERA_PROFILES := {
	"CAM-01": {"position": Vector3(-18.0, 6.0, -15.0), "target": Vector3(-1.0, 1.8, 3.0), "name":"CHARCA OESTE"},
	"CAM-02": {"position": Vector3(19.0, 7.0, -12.0), "target": Vector3(9.0, 3.1, -4.0), "name":"CORREDOR DE ACACIAS"},
	"CAM-03": {"position": Vector3(0.0, 11.0, 34.0), "target": Vector3(0.0, 2.0, -5.0), "name":"LOMA NORTE"}
}

func _ready() -> void:
	clip_contents = true
	feed_viewport = SubViewport.new()
	feed_viewport.size = Vector2i(1280, 720)
	feed_viewport.own_world_3d = true
	feed_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(feed_viewport)

	feed_viewport.add_child(SavannaWorld.new())
	feed_camera = Camera3D.new()
	feed_camera.fov = 48.0
	feed_viewport.add_child(feed_camera)
	feed_camera.make_current()

	image = TextureRect.new()
	image.texture = feed_viewport.get_texture()
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_SCALE
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	signal_material = ShaderMaterial.new()
	signal_material.shader = load("res://shaders/camera_signal.gdshader")
	image.material = signal_material
	add_child(image)

	_build_feed_overlay()
	set_camera_profile("CAM-01")
	set_signal_mode("COLOR")

func _build_feed_overlay() -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)

	var left_plate := _plate(Vector2(18, 18), Vector2(390, 54))
	overlay.add_child(left_plate)
	camera_name_label = _overlay_label("CAM-01  ·  CHARCA OESTE", 16)
	camera_name_label.position = Vector2(33, 33)
	overlay.add_child(camera_name_label)

	var recording_plate := _plate(Vector2.ZERO, Vector2(200, 54))
	recording_plate.anchor_left = 1.0
	recording_plate.anchor_right = 1.0
	recording_plate.offset_left = -218
	recording_plate.offset_right = -18
	recording_plate.offset_top = 18
	recording_plate.offset_bottom = 72
	overlay.add_child(recording_plate)
	var recording := _overlay_label("●  EN VIVO  ·  06:42", 15)
	recording.anchor_left = 1.0
	recording.anchor_right = 1.0
	recording.offset_left = -210
	recording.offset_right = -25
	recording.offset_top = 34
	recording.offset_bottom = 57
	recording.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay.add_child(recording)

	var mode_plate := _plate(Vector2.ZERO, Vector2(220, 42))
	mode_plate.anchor_left = 1.0
	mode_plate.anchor_top = 1.0
	mode_plate.anchor_right = 1.0
	mode_plate.anchor_bottom = 1.0
	mode_plate.offset_left = -238
	mode_plate.offset_right = -18
	mode_plate.offset_top = -60
	mode_plate.offset_bottom = -18
	overlay.add_child(mode_plate)
	mode_label = _overlay_label("DÍA  ·  COLOR", 14)
	mode_label.anchor_left = 1.0
	mode_label.anchor_top = 1.0
	mode_label.anchor_right = 1.0
	mode_label.anchor_bottom = 1.0
	mode_label.offset_left = -232
	mode_label.offset_right = -24
	mode_label.offset_top = -49
	mode_label.offset_bottom = -23
	mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay.add_child(mode_label)

	var footer := _overlay_label("UNIDAD DE CÁMARA  ·  SECTOR A", 14)
	footer.anchor_top = 1.0
	footer.anchor_bottom = 1.0
	footer.offset_left = 20
	footer.offset_top = -42
	footer.offset_bottom = -18
	overlay.add_child(footer)

func _plate(position: Vector2, plate_size: Vector2) -> ColorRect:
	var plate := ColorRect.new()
	plate.position = position
	plate.size = plate_size
	plate.color = Color(0.015, 0.025, 0.018, 0.76)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return plate

func _overlay_label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f2eddf"))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("outline_size", 3)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func set_camera_profile(camera_id: String) -> void:
	if not CAMERA_PROFILES.has(camera_id) or not is_instance_valid(feed_camera):
		return
	var profile: Dictionary = CAMERA_PROFILES[camera_id]
	feed_camera.position = profile["position"]
	feed_camera.look_at(profile["target"], Vector3.UP)
	GameState.current_camera_id = camera_id
	if is_instance_valid(camera_name_label):
		camera_name_label.text = camera_id + "  ·  " + profile["name"]

func set_signal_mode(mode: String) -> void:
	if not is_instance_valid(signal_material):
		return
	GameState.signal_mode = mode
	signal_material.set_shader_parameter("ir_mode", 0.0 if mode == "COLOR" else 1.0)
	signal_material.set_shader_parameter("green_mode", 1.0 if mode == "IR GREEN" else 0.0)
	if is_instance_valid(mode_label):
		mode_label.text = "DÍA  ·  COLOR" if mode == "COLOR" else ("NOCHE  ·  INFRARROJO" if mode == "IR MONO" else "NOCHE  ·  VISIÓN VERDE")
