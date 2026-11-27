extends Node3D
class_name WildlifeAnimal

var species: String = "giraffe"
var animal_id: String = "WILD-000"
var _clock: float = 0.0
var _legs: Array[MeshInstance3D] = []
var _head: Node3D
var _body: MeshInstance3D

func _ready() -> void:
    if species == "zebra":
        _build_zebra()
    else:
        _build_giraffe()
    _create_observation_target()

func _create_observation_target() -> void:
    var area := Area3D.new()
    area.name = "ObservationTarget"
    area.collision_layer = 2
    area.collision_mask = 0
    area.add_to_group("world_interactable")
    area.set_meta("action_id", "observe_animal")
    area.set_meta("animal_id", animal_id)
    area.set_meta("species", species)
    area.set_meta("prompt_title", "Observar " + ("jirafa" if species == "giraffe" else "cebra"))
    area.set_meta("prompt_detail", animal_id + " · Registrar comportamiento")
    area.position = Vector3(0, 2.0 if species == "giraffe" else 1.35, 0)
    var collision := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 2.15 if species == "giraffe" else 1.55
    collision.shape = sphere
    area.add_child(collision)
    add_child(area)

func _process(delta: float) -> void:
    _clock += delta
    if _body:
        _body.position.y = (1.38 if species == "zebra" else 1.72) + sin(_clock * 1.4) * 0.025
    for index in range(_legs.size()):
        _legs[index].rotation.x = sin(_clock * 1.7 + float(index) * 1.4) * 0.025
    if _head:
        _head.rotation.z = sin(_clock * 0.8) * 0.018

func _build_giraffe() -> void:
    var coat := _mat(Color(0.79, 0.57, 0.28))
    var dark := _mat(Color(0.31, 0.19, 0.10))
    var cream := _mat(Color(0.91, 0.78, 0.53))
    var black := _mat(Color(0.07, 0.07, 0.06))
    _body = _ellipsoid(self, Vector3(0, 1.72, 0), Vector3(1.22, 0.70, 0.57), coat)
    _ellipsoid(self, Vector3(0, 2.90, 0.30), Vector3(0.30, 1.17, 0.31), coat)
    _head = Node3D.new()
    _head.position = Vector3(0, 4.15, 0.42)
    add_child(_head)
    _ellipsoid(_head, Vector3.ZERO, Vector3(0.36, 0.32, 0.43), coat)
    _ellipsoid(_head, Vector3(0, -0.15, 0.30), Vector3(0.28, 0.18, 0.31), cream)
    for side in [-1.0, 1.0]:
        _ellipsoid(_head, Vector3(side * 0.33, 0.10, -0.02), Vector3(0.16, 0.08, 0.15), coat)
        _cylinder(_head, Vector3(side * 0.18, 0.35, -0.03), Vector3(side * 0.19, 0.60, -0.03), 0.055, dark)
        _ellipsoid(_head, Vector3(side * 0.19, 0.62, -0.03), Vector3(0.09, 0.09, 0.09), dark)
        _ellipsoid(_head, Vector3(side * 0.22, 0.03, 0.34), Vector3(0.045, 0.05, 0.035), black)
    for side in [-1.0, 1.0]:
        for index in range(7):
            var x := -0.88 + float(index) * 0.27
            var y := 1.45 + sin(float(index) * 2.1) * 0.20
            _ellipsoid(self, Vector3(x, y, side * 0.53), Vector3(0.13, 0.14, 0.035), dark)
        for index in range(4):
            var y_neck := 2.35 + float(index) * 0.38
            _ellipsoid(self, Vector3(side * (0.23 - float(index) * 0.015), y_neck, 0.52), Vector3(0.085, 0.12, 0.035), dark)
    _build_legs(coat, 0.15, 1.18)
    _cylinder(self, Vector3(0, 1.60, -0.64), Vector3(0.04, 0.96, -1.15), 0.045, coat)
    _ellipsoid(self, Vector3(0.04, 0.88, -1.17), Vector3(0.10, 0.18, 0.12), dark)

func _build_zebra() -> void:
    var stripe_material := _zebra_material()
    var white := _mat(Color(0.91, 0.88, 0.78))
    var black := _mat(Color(0.07, 0.08, 0.07))
    _body = _ellipsoid(self, Vector3(0, 1.38, 0), Vector3(1.17, 0.67, 0.57), stripe_material)
    _head = Node3D.new()
    _head.position = Vector3(0.0, 2.35, 0.47)
    add_child(_head)
    _ellipsoid(_head, Vector3.ZERO, Vector3(0.32, 0.34, 0.38), stripe_material)
    _ellipsoid(_head, Vector3(0, -0.18, 0.32), Vector3(0.25, 0.17, 0.34), white)
    for side in [-1.0, 1.0]:
        _ellipsoid(_head, Vector3(side * 0.20, 0.40, 0.0), Vector3(0.09, 0.28, 0.10), black)
        _ellipsoid(_head, Vector3(side * 0.26, 0.03, 0.29), Vector3(0.045, 0.05, 0.03), black)
    _ellipsoid(self, Vector3(0, 2.16, 0.28), Vector3(0.18, 0.55, 0.22), stripe_material)
    _build_legs(stripe_material, 0.12, 0.95)
    var mane := MeshInstance3D.new()
    var mane_mesh := BoxMesh.new()
    mane_mesh.size = Vector3(0.18, 0.75, 0.13)
    mane.mesh = mane_mesh
    mane.position = Vector3(0, 2.55, 0.24)
    mane.material_override = black
    add_child(mane)
    _cylinder(self, Vector3(0, 1.45, -0.58), Vector3(0, 0.78, -1.08), 0.035, black)
    _ellipsoid(self, Vector3(0, 0.73, -1.08), Vector3(0.08, 0.16, 0.10), black)

func _build_legs(material: Material, radius: float, leg_height: float) -> void:
    var offsets: Array[Vector2] = [
        Vector2(-0.78, -0.35), Vector2(0.78, -0.35),
        Vector2(-0.78, 0.35), Vector2(0.78, 0.35)
    ]
    for offset in offsets:
        var leg := MeshInstance3D.new()
        var mesh := CylinderMesh.new()
        mesh.top_radius = radius * 0.86
        mesh.bottom_radius = radius
        mesh.height = leg_height
        leg.mesh = mesh
        leg.position = Vector3(offset.x, leg_height * 0.52, offset.y)
        leg.material_override = material
        add_child(leg)
        _legs.append(leg)
        _ellipsoid(self, Vector3(offset.x, 0.12, offset.y + 0.02), Vector3(radius * 1.25, 0.13, radius * 1.45), _mat(Color(0.15, 0.14, 0.12)))

func _ellipsoid(parent: Node3D, position: Vector3, scale_value: Vector3, material: Material) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 1.0
    mesh.height = 2.0
    instance.mesh = mesh
    instance.position = position
    instance.scale = scale_value
    instance.material_override = material
    instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    parent.add_child(instance)
    return instance

func _cylinder(parent: Node3D, start: Vector3, finish: Vector3, radius: float, material: Material) -> MeshInstance3D:
    var instance := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius * 0.82
    mesh.bottom_radius = radius
    mesh.height = start.distance_to(finish)
    instance.mesh = mesh
    instance.position = (start + finish) * 0.5
    instance.basis = Basis(Quaternion(Vector3.UP, (finish - start).normalized()))
    instance.material_override = material
    parent.add_child(instance)
    return instance

func _mat(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.88
    return material

func _zebra_material() -> ShaderMaterial:
    var shader := Shader.new()
    shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
varying vec3 model_pos;
void vertex() {
    model_pos = VERTEX;
}
void fragment() {
    float wave = sin(model_pos.x * 18.0 + sin(model_pos.y * 8.0) * 1.15 + sin(model_pos.z * 7.0) * 0.8);
    float stripe = smoothstep(-0.12, 0.12, wave);
    vec3 cream = vec3(0.92, 0.89, 0.79);
    vec3 charcoal = vec3(0.075, 0.083, 0.075);
    ALBEDO = mix(cream, charcoal, stripe);
    ROUGHNESS = 0.92;
}
"""
    var material := ShaderMaterial.new()
    material.shader = shader
    return material
