extends CharacterBody3D
class_name FieldPlayer

var camera: Camera3D
var move_vector := Vector2.ZERO
var pitch: float = -0.08
var look_sensitivity: float = 0.0024
var zoomed: bool = false

func _ready() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0, 1.62, 0)
    camera.fov = 72.0
    add_child(camera)
    camera.make_current()
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func set_move_vector(value: Vector2) -> void:
    move_vector = value.limit_length(1.0)

func apply_look(relative: Vector2) -> void:
    rotation.y -= relative.x * look_sensitivity
    pitch = clampf(pitch - relative.y * look_sensitivity, -1.15, 1.05)
    camera.rotation.x = pitch

func set_zoom(enabled: bool) -> void:
    zoomed = enabled
    camera.fov = 38.0 if zoomed else 72.0

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        apply_look(event.relative)
    elif event is InputEventMouseButton and event.pressed and not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
    var keyboard := Vector2.ZERO
    keyboard.x = (1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0)
    keyboard.y = (1.0 if Input.is_key_pressed(KEY_W) else 0.0) - (1.0 if Input.is_key_pressed(KEY_S) else 0.0)
    var axis := move_vector if move_vector.length() > 0.05 else keyboard
    axis = axis.limit_length(1.0)
    var direction := (global_transform.basis * Vector3(axis.x, 0.0, -axis.y)).normalized()
    velocity.x = direction.x * 4.1
    velocity.z = direction.z * 4.1
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    else:
        velocity.y = -0.15
    move_and_slide()
