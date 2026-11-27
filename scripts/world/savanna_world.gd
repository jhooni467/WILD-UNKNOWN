extends Node3D
class_name SavannaWorld

var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed = 74291
    _build_environment()
    _build_ground()
    _build_waterhole()
    _build_field_station()
    _build_grass()
    _build_acacia_line()
    _build_camera_installations()
    _spawn_first_wildlife()

func _build_environment() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.16, 0.25, 0.28)
    sky_material.sky_horizon_color = Color(0.78, 0.61, 0.39)
    sky_material.ground_bottom_color = Color(0.13, 0.17, 0.12)
    sky_material.ground_horizon_color = Color(0.58, 0.48, 0.32)
    sky_material.sun_angle_max = 18.0
    sky.sky_material = sky_material
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.58, 0.62, 0.47)
    environment.ambient_light_energy = 0.78
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.tonemap_exposure = 1.05
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.66, 0.56, 0.40)
    environment.fog_density = 0.0018
    world_environment.environment = environment
    add_child(world_environment)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-34.0, -28.0, 0.0)
    sun.light_color = Color(1.0, 0.82, 0.62)
    sun.light_energy = 1.35
    sun.shadow_enabled = true
    sun.shadow_bias = 0.04
    add_child(sun)

func _build_ground() -> void:
    var surface := SurfaceTool.new()
    surface.begin(Mesh.PRIMITIVE_TRIANGLES)
    var segments := 62
    var half_size := 72.0
    var step_size := (half_size * 2.0) / float(segments)
    for z in range(segments):
        for x in range(segments):
            var x0 := -half_size + float(x) * step_size
            var x1 := x0 + step_size
            var z0 := -half_size + float(z) * step_size
            var z1 := z0 + step_size
            _add_ground_vertex(surface, Vector3(x0, _height_at(x0, z0), z0), x0, z0)
            _add_ground_vertex(surface, Vector3(x0, _height_at(x0, z1), z1), x0, z1)
            _add_ground_vertex(surface, Vector3(x1, _height_at(x1, z1), z1), x1, z1)
            _add_ground_vertex(surface, Vector3(x0, _height_at(x0, z0), z0), x0, z0)
            _add_ground_vertex(surface, Vector3(x1, _height_at(x1, z1), z1), x1, z1)
            _add_ground_vertex(surface, Vector3(x1, _height_at(x1, z0), z0), x1, z0)
    surface.generate_normals()
    var ground := MeshInstance3D.new()
    ground.name = "Terrain"
    ground.mesh = surface.commit()
    var ground_shader := Shader.new()
    ground_shader.code = """
shader_type spatial;
varying vec3 world_position;
float hash_noise(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float value_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash_noise(i);
    float b = hash_noise(i + vec2(1.0, 0.0));
    float c = hash_noise(i + vec2(0.0, 1.0));
    float d = hash_noise(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    float broad = value_noise(world_position.xz * 0.16);
    float grain = value_noise(world_position.xz * 2.6);
    float dry_variation = sin(world_position.x * 0.52 + sin(world_position.z * 0.31) * 2.0) * 0.025;
    vec3 soil = COLOR.rgb;
    soil = mix(soil, vec3(0.48, 0.39, 0.25), smoothstep(0.52, 0.82, broad) * 0.24);
    ALBEDO = soil * (0.88 + grain * 0.16) + vec3(dry_variation);
    ROUGHNESS = 0.98;
}
"""
    var ground_material := ShaderMaterial.new()
    ground_material.shader = ground_shader
    ground.material_override = ground_material
    ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(ground)

func _add_ground_vertex(surface: SurfaceTool, vertex: Vector3, x: float, z: float) -> void:
    var variation := sin(x * 0.12) * cos(z * 0.09) * 0.035
    var color := Color(0.39 + variation, 0.39 + variation, 0.22 + variation)
    if absf(x) < 28.0 and z > -2.0 and z < 34.0:
        color = color.lerp(Color(0.51, 0.45, 0.27), 0.18)
    surface.set_color(color)
    surface.set_uv(Vector2((x + 72.0) / 20.0, (z + 72.0) / 20.0))
    surface.add_vertex(vertex)

func _height_at(x: float, z: float) -> float:
    var natural_height := sin(x * 0.048) * 0.68 + cos(z * 0.052) * 0.58 + sin((x + z) * 0.024) * 0.48
    var pond_height := sin(-2.0 * 0.048) * 0.68 + cos(4.0 * 0.052) * 0.58 + sin(2.0 * 0.024) * 0.48
    var distance_to_pond := Vector2(x + 2.0, z - 4.0).length()
    var blend := clampf((distance_to_pond - 7.0) / 9.0, 0.0, 1.0)
    blend = blend * blend * (3.0 - 2.0 * blend)
    return lerpf(pond_height, natural_height, blend)

func ground_height(x: float, z: float) -> float:
    return _height_at(x, z)

func _build_waterhole() -> void:
    var water_level := _height_at(-2.0, 4.0)
    var shore := MeshInstance3D.new()
    var shore_mesh := CylinderMesh.new()
    shore_mesh.top_radius = 7.9
    shore_mesh.bottom_radius = 8.3
    shore_mesh.height = 0.18
    shore.mesh = shore_mesh
    shore.position = Vector3(-2.0, water_level - 0.03, 4.0)
    shore.scale = Vector3(1.0, 0.35, 0.70)
    shore.material_override = _material(Color(0.48, 0.39, 0.24))
    add_child(shore)

    var water := MeshInstance3D.new()
    var water_mesh := CylinderMesh.new()
    water_mesh.top_radius = 6.9
    water_mesh.bottom_radius = 7.0
    water_mesh.height = 0.12
    water.mesh = water_mesh
    water.position = Vector3(-2.0, water_level + 0.035, 4.0)
    water.scale = Vector3(1.0, 0.28, 0.70)
    var water_material := ShaderMaterial.new()
    water_material.shader = load("res://shaders/water_surface.gdshader")
    water.material_override = water_material
    add_child(water)

    var reed_material := _material(Color(0.42, 0.43, 0.24))
    for i in range(22):
        var angle := TAU * float(i) / 22.0
        var reed := MeshInstance3D.new()
        var reed_mesh := CylinderMesh.new()
        reed_mesh.top_radius = 0.015
        reed_mesh.bottom_radius = 0.035
        reed_mesh.height = rng.randf_range(0.55, 1.15)
        reed.mesh = reed_mesh
        reed.position = Vector3(-2.0 + cos(angle) * 8.0, water_level + 0.48, 4.0 + sin(angle) * 5.6)
        reed.rotation.z = rng.randf_range(-0.12, 0.12)
        reed.material_override = reed_material
        reed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(reed)

func _build_grass() -> void:
    var blade_builder := SurfaceTool.new()
    blade_builder.begin(Mesh.PRIMITIVE_TRIANGLES)
    blade_builder.set_color(Color(0.69, 0.64, 0.38))
    blade_builder.add_vertex(Vector3(-0.09, 0.0, 0.0))
    blade_builder.add_vertex(Vector3(0.09, 0.0, 0.0))
    blade_builder.add_vertex(Vector3(0.015, 0.78, 0.0))
    blade_builder.set_color(Color(0.54, 0.57, 0.31))
    blade_builder.add_vertex(Vector3(0.0, 0.0, -0.06))
    blade_builder.add_vertex(Vector3(0.0, 0.0, 0.06))
    blade_builder.add_vertex(Vector3(0.0, 0.66, 0.0))
    blade_builder.generate_normals()
    var blade_mesh := blade_builder.commit()
    var blade_material := ShaderMaterial.new()
    blade_material.shader = load("res://shaders/grass_wind.gdshader")
    blade_mesh.surface_set_material(0, blade_material)

    var multi_mesh := MultiMesh.new()
    multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
    multi_mesh.mesh = blade_mesh
    multi_mesh.instance_count = 560
    for i in range(multi_mesh.instance_count):
        var x := rng.randf_range(-58.0, 58.0)
        var z := rng.randf_range(-50.0, 58.0)
        if Vector2(x + 2.0, z - 4.0).length() < 10.0:
            x += 14.0
        if absf(x) < 8.0 and z > 39.0 and z < 56.0:
            continue
        var scale_value := rng.randf_range(0.55, 1.35)
        var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * scale_value)
        multi_mesh.set_instance_transform(i, Transform3D(basis, Vector3(x, _height_at(x, z) + 0.02, z)))
    var grass := MultiMeshInstance3D.new()
    grass.multimesh = multi_mesh
    grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(grass)

func _build_acacia_line() -> void:
    var positions: Array[Vector3] = [
        Vector3(-25, 0, -20), Vector3(-14, 0, -30), Vector3(6, 0, -27),
        Vector3(22, 0, -24), Vector3(33, 0, -7), Vector3(27, 0, 17),
        Vector3(13, 0, 29), Vector3(-19, 0, 25), Vector3(-34, 0, 8),
        Vector3(-31, 0, -5), Vector3(2, 0, -41),
        Vector3(7, 0, -13), Vector3(20, 0, -7), Vector3(21, 0, 3)
    ]
    for tree_position in positions:
        tree_position.y = _height_at(tree_position.x, tree_position.z)
        _create_acacia(tree_position, rng.randf_range(0.82, 1.22))

    for i in range(18):
        var bush := MeshInstance3D.new()
        var mesh := SphereMesh.new()
        mesh.radius = 0.85
        mesh.height = 1.2
        bush.mesh = mesh
        var x := rng.randf_range(-48.0, 48.0)
        var z := rng.randf_range(-42.0, 46.0)
        if absf(x) < 8.0 and z > 39.0 and z < 56.0:
            continue
        bush.position = Vector3(x, _height_at(x, z) + 0.44, z)
        bush.scale = Vector3(rng.randf_range(0.8, 1.5), 0.55, rng.randf_range(0.8, 1.4))
        bush.material_override = _material(Color(0.24, 0.31, 0.18))
        bush.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(bush)

func _create_acacia(origin: Vector3, scale_value: float) -> void:
    var tree := Node3D.new()
    tree.position = origin
    tree.scale = Vector3.ONE * scale_value
    add_child(tree)
    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.19
    trunk_mesh.bottom_radius = 0.48
    trunk_mesh.height = 6.2
    trunk.mesh = trunk_mesh
    trunk.position.y = 3.05
    trunk.material_override = _material(Color(0.23, 0.18, 0.12))
    tree.add_child(trunk)
    var branch_material := _material(Color(0.27, 0.20, 0.12))
    _add_branch(tree, Vector3(0, 4.0, 0), Vector3(-2.2, 5.4, 0.1), branch_material)
    _add_branch(tree, Vector3(0, 4.2, 0), Vector3(2.3, 5.4, -0.2), branch_material)
    _add_branch(tree, Vector3(0, 4.2, 0), Vector3(0.1, 5.6, 2.0), branch_material)
    var canopy_material := _material(Color(0.28, 0.36, 0.20))
    var canopy_centers: Array[Vector3] = [
        Vector3(-1.8, 5.7, 0.0), Vector3(0.0, 6.0, 0.1),
        Vector3(1.8, 5.7, -0.1), Vector3(0.0, 5.5, 1.5)
    ]
    for center in canopy_centers:
        var canopy := MeshInstance3D.new()
        var canopy_mesh := SphereMesh.new()
        canopy_mesh.radius = 2.35
        canopy_mesh.height = 1.25
        canopy.mesh = canopy_mesh
        canopy.position = center
        canopy.scale = Vector3(1.15, 0.80, 0.92)
        canopy.material_override = canopy_material
        tree.add_child(canopy)

func _add_branch(parent: Node3D, start: Vector3, finish: Vector3, material: Material) -> void:
    var branch := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.07
    mesh.bottom_radius = 0.15
    mesh.height = start.distance_to(finish)
    branch.mesh = mesh
    branch.position = (start + finish) * 0.5
    branch.basis = Basis(Quaternion(Vector3.UP, (finish - start).normalized()))
    branch.material_override = material
    parent.add_child(branch)

func _build_camera_installations() -> void:
    _create_trail_camera(Vector3(-18.0, _height_at(-18.0, -15.0), -15.0), Vector3(0.0, 2.0, 2.0))
    _create_trail_camera(Vector3(19.0, _height_at(19.0, -12.0), -12.0), Vector3(9.0, 3.0, -3.0))
    _create_trail_camera(Vector3(0.0, _height_at(0.0, 34.0), 34.0), Vector3(0.0, 2.0, -4.0))

func _create_trail_camera(origin: Vector3, target: Vector3) -> void:
    var mount := Node3D.new()
    mount.position = origin
    add_child(mount)
    var pole := MeshInstance3D.new()
    var pole_mesh := CylinderMesh.new()
    pole_mesh.top_radius = 0.055
    pole_mesh.bottom_radius = 0.09
    pole_mesh.height = 4.4
    pole.mesh = pole_mesh
    pole.position.y = 2.2
    pole.material_override = _material(Color(0.20, 0.23, 0.19))
    mount.add_child(pole)
    var housing := MeshInstance3D.new()
    var housing_mesh := BoxMesh.new()
    housing_mesh.size = Vector3(0.65, 0.42, 0.76)
    housing.mesh = housing_mesh
    housing.position = Vector3(0, 4.35, 0)
    housing.material_override = _material(Color(0.12, 0.16, 0.13))
    housing.look_at(target, Vector3.UP)
    mount.add_child(housing)
    var lens := MeshInstance3D.new()
    var lens_mesh := CylinderMesh.new()
    lens_mesh.top_radius = 0.12
    lens_mesh.bottom_radius = 0.12
    lens_mesh.height = 0.12
    lens.mesh = lens_mesh
    lens.position = Vector3(0, 4.35, -0.40)
    lens.rotation_degrees.x = 90.0
    lens.material_override = _material(Color(0.68, 0.49, 0.24), 0.2)
    mount.add_child(lens)

func _spawn_first_wildlife() -> void:
    var placements: Array[Dictionary] = [
        {"species":"giraffe", "position":Vector3(10.0, 0.0, -8.0), "id":"GIR-001"},
        {"species":"giraffe", "position":Vector3(15.0, 0.0, -2.0), "id":"GIR-002"},
        {"species":"zebra", "position":Vector3(-8.0, 0.0, 0.0), "id":"ZEB-001"},
        {"species":"zebra", "position":Vector3(-13.0, 0.0, -5.5), "id":"ZEB-002"},
        {"species":"zebra", "position":Vector3(-6.0, 0.0, -11.0), "id":"ZEB-003"},
        {"species":"zebra", "position":Vector3(-1.0, 0.0, 8.0), "id":"ZEB-004"}
    ]
    for item in placements:
        var animal: WildlifeAnimal = WildlifeAnimal.new()
        animal.species = item["species"]
        animal.animal_id = item["id"]
        var animal_position: Vector3 = item["position"]
        animal_position.y = _height_at(animal_position.x, animal_position.z)
        animal.position = animal_position
        animal.rotation.y = rng.randf_range(-0.7, 0.7)
        add_child(animal)


func _build_field_station() -> void:
    var base_height := _height_at(0.0, 48.0)
    var station := Node3D.new()
    station.name = "SectorAFieldStation"
    station.position = Vector3(0.0, base_height, 48.0)
    add_child(station)

    var floor_material := _material(Color(0.34, 0.31, 0.23))
    var wall_material := _material(Color(0.24, 0.29, 0.22))
    var trim_material := _material(Color(0.13, 0.18, 0.14))
    var metal_material := _material(Color(0.20, 0.23, 0.21), 0.68)
    var wood_material := _material(Color(0.31, 0.25, 0.17))
    var glass_material := StandardMaterial3D.new()
    glass_material.albedo_color = Color(0.12, 0.20, 0.19, 0.72)
    glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glass_material.roughness = 0.24

    _station_box(station, "Floor", Vector3(0, 0.12, 0), Vector3(12.0, 0.24, 10.0), floor_material, true)
    _station_box(station, "WestWall", Vector3(-5.8, 1.82, 0), Vector3(0.38, 3.4, 10.0), wall_material, true)
    _station_box(station, "EastWall", Vector3(5.8, 1.82, 0), Vector3(0.38, 3.4, 10.0), wall_material, true)
    _station_box(station, "RearWall", Vector3(0, 1.82, 4.82), Vector3(12.0, 3.4, 0.38), wall_material, true)
    _station_box(station, "FrontWallWest", Vector3(-4.25, 1.82, -4.82), Vector3(3.1, 3.4, 0.38), wall_material, true)
    _station_box(station, "FrontWallEast", Vector3(4.25, 1.82, -4.82), Vector3(3.1, 3.4, 0.38), wall_material, true)
    _station_box(station, "FrontLintel", Vector3(0, 3.18, -4.82), Vector3(2.2, 0.68, 0.38), trim_material, true)
    _station_box(station, "Roof", Vector3(0, 3.58, 0), Vector3(12.5, 0.32, 10.5), trim_material, true)

    _station_box(station, "WestWindow", Vector3(-5.57, 2.05, -1.15), Vector3(0.055, 1.12, 2.25), glass_material, false)
    _station_box(station, "EastWindow", Vector3(5.57, 2.05, -1.15), Vector3(0.055, 1.12, 2.25), glass_material, false)
    _station_box(station, "WestWindowSill", Vector3(-5.49, 1.42, -1.15), Vector3(0.28, 0.12, 2.45), wood_material, false)
    _station_box(station, "EastWindowSill", Vector3(5.49, 1.42, -1.15), Vector3(0.28, 0.12, 2.45), wood_material, false)

    _station_box(station, "EntrancePostWest", Vector3(-1.2, 1.55, -5.12), Vector3(0.16, 3.0, 0.18), trim_material, true)
    _station_box(station, "EntrancePostEast", Vector3(1.2, 1.55, -5.12), Vector3(0.16, 3.0, 0.18), trim_material, true)
    _station_box(station, "EntranceAwning", Vector3(0, 3.12, -5.75), Vector3(3.1, 0.18, 1.55), trim_material, true)

    # Work desk and field equipment.
    _station_box(station, "BriefingDeskTop", Vector3(-2.65, 0.92, -2.55), Vector3(2.25, 0.16, 1.08), wood_material, true)
    for x_offset in [-3.55, -1.75]:
        for z_offset in [-2.95, -2.15]:
            _station_box(station, "DeskLeg", Vector3(x_offset, 0.48, z_offset), Vector3(0.12, 0.92, 0.12), metal_material, true)
    _station_box(station, "Clipboard", Vector3(-2.65, 1.035, -2.58), Vector3(0.68, 0.045, 0.82), _material(Color(0.66, 0.55, 0.36)), false)
    _station_box(station, "ClipboardClip", Vector3(-2.65, 1.07, -2.18), Vector3(0.18, 0.035, 0.08), metal_material, false)

    _station_box(station, "TerminalDeskTop", Vector3(2.45, 0.92, -2.55), Vector3(2.35, 0.16, 1.08), wood_material, true)
    for x_offset in [1.55, 3.35]:
        for z_offset in [-2.95, -2.15]:
            _station_box(station, "TerminalDeskLeg", Vector3(x_offset, 0.48, z_offset), Vector3(0.12, 0.92, 0.12), metal_material, true)
    _station_box(station, "MonitorHousing", Vector3(2.48, 1.55, -2.85), Vector3(1.14, 0.70, 0.14), trim_material, false)
    _station_box(station, "MonitorScreen", Vector3(2.48, 1.56, -2.765), Vector3(0.98, 0.53, 0.025), _material(Color(0.20, 0.34, 0.24), 0.32), false)
    _station_box(station, "MonitorStand", Vector3(2.48, 1.17, -2.82), Vector3(0.20, 0.28, 0.18), metal_material, false)

    _station_box(station, "RadioShelf", Vector3(-5.12, 1.72, 1.15), Vector3(0.9, 0.15, 1.7), wood_material, true)
    _station_box(station, "RadioHousing", Vector3(-4.95, 2.03, 1.15), Vector3(0.48, 0.32, 0.62), metal_material, false)
    _station_box(station, "RadioDisplay", Vector3(-4.70, 2.06, 1.15), Vector3(0.025, 0.14, 0.29), _material(Color(0.48, 0.59, 0.35), 0.28), false)
    _station_box(station, "SupplyCabinet", Vector3(4.85, 1.36, 3.0), Vector3(1.35, 2.65, 1.1), trim_material, true)
    _station_box(station, "CabinetDoor", Vector3(4.15, 1.36, 3.0), Vector3(0.035, 2.42, 0.90), wood_material, false)
    
    var interior_light := OmniLight3D.new()
    interior_light.position = Vector3(0, 3.05, 0.2)
    interior_light.light_color = Color(1.0, 0.78, 0.53)
    interior_light.light_energy = 0.85
    interior_light.omni_range = 11.0
    station.add_child(interior_light)

    _station_interactable(station, "briefing", "Parte de turno", "Leer las indicaciones de la ronda", Vector3(-2.65, 1.30, -2.5), Vector3(1.3, 0.9, 1.4))
    _station_interactable(station, "terminal", "Terminal de cámaras", "Consultar las cámaras del sector", Vector3(2.45, 1.58, -2.7), Vector3(1.5, 1.35, 1.1))
    _station_interactable(station, "radio", "Radio de campo", "Escuchar el canal de la reserva", Vector3(-4.65, 2.05, 1.15), Vector3(1.1, 1.2, 1.3))

    # A small physical water-check station marks the first field task.
    var water_height := _height_at(-11.0, 4.0)
    _station_box(self, "WaterPointPost", Vector3(-11.0, water_height + 0.72, 4.0), Vector3(0.42, 1.44, 0.42), trim_material, true)
    _station_box(self, "WaterPointGauge", Vector3(-10.72, water_height + 1.05, 4.0), Vector3(0.10, 0.48, 0.34), _material(Color(0.66, 0.54, 0.32)), false)
    _station_interactable(self, "water_point", "Punto de agua", "Revisar el nivel de la charca", Vector3(-10.55, water_height + 0.90, 4.0), Vector3(1.4, 2.0, 1.4))

func _station_box(parent: Node3D, node_name: String, position: Vector3, box_size: Vector3, material: Material, collidable: bool) -> void:
    var visual := MeshInstance3D.new()
    visual.name = node_name
    var mesh := BoxMesh.new()
    mesh.size = box_size
    visual.mesh = mesh
    visual.position = position
    visual.material_override = material
    visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    parent.add_child(visual)
    if collidable:
        var body := StaticBody3D.new()
        body.name = node_name + "Collision"
        body.position = position
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = box_size
        collision.shape = shape
        body.add_child(collision)
        parent.add_child(body)

func _station_interactable(parent: Node3D, action_id: String, title: String, detail: String, position: Vector3, area_size: Vector3) -> void:
    var area := Area3D.new()
    area.name = "Interact_" + action_id
    area.position = position
    area.collision_layer = 2
    area.collision_mask = 0
    area.add_to_group("world_interactable")
    area.set_meta("action_id", action_id)
    area.set_meta("prompt_title", title)
    area.set_meta("prompt_detail", detail)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = area_size
    collision.shape = shape
    area.add_child(collision)
    parent.add_child(area)

func _material(color: Color, roughness: float = 0.92) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = roughness
    return material
