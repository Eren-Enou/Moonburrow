shader_type canvas_item;
uniform vec4 primary_color : source_color = vec4(1.0);
uniform vec4 secondary_color : source_color = vec4(1.0);
uniform bool split_coat = false;
varying vec4 actor_modulate;
void vertex() {
	actor_modulate = COLOR;
}
void fragment() {
	vec4 fur = texture(TEXTURE, UV);
	vec4 tint = mix(primary_color, secondary_color, split_coat ? smoothstep(0.495, 0.505, UV.x) : 0.0);
	COLOR = vec4(fur.rgb * tint.rgb, fur.a) * actor_modulate;
}
