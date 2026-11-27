extends Control
class_name VirtualJoystick

signal vector_changed(value: Vector2)

var active := false
var direction := Vector2.ZERO
var radius := 76.0

func _ready() -> void:
    custom_minimum_size = Vector2(190, 190)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, radius + 11.0, Color(0.02, 0.04, 0.025, 0.42))
    draw_arc(center, radius, 0.0, TAU, 64, Color(0.80, 0.77, 0.64, 0.48), 2.0)
    draw_circle(center, radius * 0.48, Color(0.77, 0.72, 0.56, 0.08))
    draw_circle(center + direction * radius * 0.62, 27.0, Color(0.83, 0.76, 0.59, 0.85))
    draw_arc(center + direction * radius * 0.62, 27.0, 0.0, TAU, 48, Color(0.95, 0.88, 0.72, 0.8), 2.0)

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            active = true
            _update_direction(_event_to_local(event.position))
        else:
            active = false
            direction = Vector2.ZERO
            vector_changed.emit(Vector2.ZERO)
            queue_redraw()
    elif event is InputEventScreenDrag and active:
        _update_direction(_event_to_local(event.position))

func _event_to_local(point: Vector2) -> Vector2:
    return get_global_transform_with_canvas().affine_inverse() * point

func _update_direction(position: Vector2) -> void:
    var offset := position - size * 0.5
    direction = offset.limit_length(radius) / radius
    vector_changed.emit(Vector2(direction.x, -direction.y))
    queue_redraw()
