extends Control
class_name LookArea

signal look_delta(value: Vector2)

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenDrag:
        look_delta.emit(event.relative)
    elif event is InputEventMouseMotion and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
        if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            look_delta.emit(event.relative)
