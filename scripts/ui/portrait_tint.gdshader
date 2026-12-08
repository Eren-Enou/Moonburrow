shader_type canvas_item;
uniform vec4 primary_color : source_color = vec4(1.0);
uniform vec4 secondary_color : source_color = vec4(1.0);
uniform int pattern_mode = 0;
varying vec4 actor_modulate;
void vertex() {
	actor_modulate = COLOR;
}
void fragment() {
	vec4 source = texture(TEXTURE, UV);
	float mask = 0.0;
	if (pattern_mode == 1) mask = smoothstep(0.495, 0.505, UV.x);
	if (pattern_mode == 2) mask = (smoothstep(0.32, 0.33, UV.x) - smoothstep(0.39, 0.40, UV.x)) + (smoothstep(0.65, 0.66, UV.x) - smoothstep(0.69, 0.70, UV.x));
	if (pattern_mode == 3) mask = smoothstep(0.12, 0.88, UV.y);
	vec4 tint = mix(primary_color, secondary_color, mask);
	COLOR = vec4(source.rgb * tint.rgb, source.a) * actor_modulate;
}
