extends Control
class_name WildlifeCameraFeed

const SavannaWorld = preload("res://scripts/world/savanna_world.gd")

var feed_viewport: SubViewport
var feed_camera: Camera3D
var image: TextureRect
var signal_material: ShaderMaterial

const CAMERA_PROFILES := {
    "CAM-01": {"position": Vector3(-18.0, 6.0, -15.0), "target": Vector3(-1.0, 1.8, 3.0)},
    "CAM-02": {"position": Vector3(19.0, 7.0, -12.0), "target": Vector3(9.0, 3.1, -4.0)},
    "CAM-03": {"position": Vector3(0.0, 11.0, 34.0), "target": Vector3(0.0, 2.0, -5.0)}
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

    set_camera_profile("CAM-01")
    set_signal_mode("COLOR")

func set_camera_profile(camera_id: String) -> void:
    if not CAMERA_PROFILES.has(camera_id) or not is_instance_valid(feed_camera):
        return
    var profile: Dictionary = CAMERA_PROFILES[camera_id]
    feed_camera.position = profile["position"]
    feed_camera.look_at(profile["target"], Vector3.UP)
    GameState.current_camera_id = camera_id

func set_signal_mode(mode: String) -> void:
    if not is_instance_valid(signal_material):
        return
    GameState.signal_mode = mode
    signal_material.set_shader_parameter("ir_mode", 0.0 if mode == "COLOR" else 1.0)
    signal_material.set_shader_parameter("green_mode", 1.0 if mode == "IR GREEN" else 0.0)
