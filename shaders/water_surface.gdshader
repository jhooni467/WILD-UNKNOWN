shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

varying vec3 world_position;

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    float wave_a = sin(world_position.x * 1.55 + TIME * 0.60);
    float wave_b = cos(world_position.z * 1.90 - TIME * 0.75);
    float ripple = (wave_a + wave_b) * 0.5;
    float glint = smoothstep(0.64, 0.96, ripple);
    vec3 deep_water = vec3(0.10, 0.21, 0.19);
    vec3 reflected_sky = vec3(0.34, 0.43, 0.36);
    ALBEDO = mix(deep_water, reflected_sky, glint * 0.58);
    ROUGHNESS = 0.20;
    METALLIC = 0.12;
}
