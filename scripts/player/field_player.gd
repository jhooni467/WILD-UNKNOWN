extends CharacterBody3D
class_name FieldPlayer

signal interaction_target_changed(title: String, detail: String, available: bool)
signal interaction_requested(action_id: String, target: Area3D)

var camera: Camera3D
var interaction_ray: RayCast3D
var move_vector := Vector2.ZERO
var pitch: float = -0.04
var look_sensitivity: float = 0.0024
var zoomed: bool = false
var current_target: Area3D

func _ready() -> void:
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.62, 0)
	camera.fov = 72.0
	add_child(camera)
	camera.make_current()

	interaction_ray = RayCast3D.new()
	interaction_ray.target_position = Vector3(0, 0, -4.2)
	interaction_ray.collision_mask = 2
	interaction_ray.collide_with_areas = true
	interaction_ray.collide_with_bodies = false
	interaction_ray.enabled = true
	camera.add_child(interaction_ray)

	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(_delta: float) -> void:
	if not is_instance_valid(interaction_ray):
		return
	interaction_ray.force_raycast_update()
	var next_target: Area3D
	var collider := interaction_ray.get_collider()
	if collider is Area3D and collider.is_in_group("world_interactable"):
		next_target = collider as Area3D
	if next_target == current_target:
		return
	current_target = next_target
	if is_instance_valid(current_target):
		interaction_target_changed.emit(
			str(current_target.get_meta("prompt_title", "Interactuar")),
			str(current_target.get_meta("prompt_detail", "Usa el botón para interactuar.")),
			true
		)
	else:
		interaction_target_changed.emit("", "", false)

func set_move_vector(value: Vector2) -> void:
	move_vector = value.limit_length(1.0)

func apply_look(relative: Vector2) -> void:
	rotation.y -= relative.x * look_sensitivity
	pitch = clampf(pitch - relative.y * look_sensitivity, -1.15, 1.05)
	camera.rotation.x = pitch

func set_zoom(enabled: bool) -> void:
	zoomed = enabled
	camera.fov = 38.0 if zoomed else 72.0

func try_interact() -> void:
	if not is_instance_valid(current_target):
		return
	var action_id := str(current_target.get_meta("action_id", ""))
	if action_id.is_empty():
		return
	interaction_requested.emit(action_id, current_target)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		apply_look(event.relative)
	elif event is InputEventMouseButton and event.pressed and not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_E:
			try_interact()

func _physics_process(delta: float) -> void:
	var keyboard := Vector2.ZERO
	keyboard.x = (1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0)
	keyboard.y = (1.0 if Input.is_key_pressed(KEY_W) else 0.0) - (1.0 if Input.is_key_pressed(KEY_S) else 0.0)
	var axis := move_vector if move_vector.length() > 0.05 else keyboard
	axis = axis.limit_length(1.0)
	var direction := (global_transform.basis * Vector3(axis.x, 0.0, -axis.y)).normalized()
	velocity.x = direction.x * 3.6
	velocity.z = direction.z * 3.6
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = -0.15
	move_and_slide()
