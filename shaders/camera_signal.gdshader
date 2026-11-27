shader_type canvas_item;

uniform float ir_mode : hint_range(0.0, 1.0) = 0.0;
uniform float green_mode : hint_range(0.0, 1.0) = 0.0;
uniform float scanline_strength : hint_range(0.0, 0.15) = 0.035;

void fragment() {
    vec4 source = texture(TEXTURE, UV);
    float luminance = dot(source.rgb, vec3(0.2126, 0.7152, 0.0722));
    vec3 monochrome = vec3(luminance * 0.92);
    vec3 phosphor = vec3(luminance * 0.16, luminance * 0.88, luminance * 0.34);
    vec3 night_image = mix(monochrome, phosphor, green_mode);
    float scanline = 1.0 - scanline_strength * (0.5 + 0.5 * sin(UV.y * 900.0));
    vec3 color_image = mix(source.rgb, night_image, ir_mode) * scanline;
    float vignette = 1.0 - smoothstep(0.18, 0.98, distance(UV, vec2(0.5)));
    color_image *= mix(0.88, 1.0, vignette);
    COLOR = vec4(color_image, source.a);
}
