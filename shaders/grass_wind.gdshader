shader_type spatial;
render_mode cull_disabled, diffuse_burley;

void vertex() {
    float phase = TIME * 1.35 + MODEL_MATRIX[3].x * 0.21 + MODEL_MATRIX[3].z * 0.16;
    VERTEX.x += sin(phase) * VERTEX.y * 0.12;
    VERTEX.z += cos(phase * 0.82) * VERTEX.y * 0.035;
}

void fragment() {
    float light_shift = 0.94 + 0.06 * sin(TIME * 0.7 + UV.x * 4.0);
    ALBEDO = COLOR.rgb * light_shift;
    ROUGHNESS = 0.96;
}
