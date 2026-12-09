shader_type canvas_item;
uniform vec4 primary_color : source_color = vec4(1.0);
uniform vec4 secondary_color : source_color = vec4(1.0);
uniform int pattern_mode = 0;
// Optional authored dye mask for this hairstyle and pattern: red is a numerical
// weight (0 = primary, 1 = secondary), so no source_color hint (no sRGB
// conversion). Used only for a non-solid pattern; otherwise the UV formulas.
uniform sampler2D dye_mask : hint_default_black, filter_linear;
uniform bool use_dye_mask = false;
// 0 multiply (vector layers: white = the chosen color).
// 1 ramp (painted grayscale: black = deep shade, mid-gray = the chosen color,
//   white = highlight), so dark colors keep their painted highlights.
uniform int tint_mode = 0;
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
	if (use_dye_mask && pattern_mode != 0) mask = clamp(texture(dye_mask, UV).r, 0.0, 1.0);
	vec4 tint = mix(primary_color, secondary_color, mask);
	vec3 rgb = source.rgb * tint.rgb;
	if (tint_mode == 1) {
		float value = dot(source.rgb, vec3(0.299, 0.587, 0.114));
		vec3 shadow = tint.rgb * vec3(0.32, 0.28, 0.42);
		vec3 light = mix(tint.rgb, vec3(1.0), 0.6);
		rgb = value < 0.5 ? mix(shadow, tint.rgb, value * 2.0) : mix(tint.rgb, light, (value - 0.5) * 2.0);
	}
	COLOR = vec4(rgb, source.a) * actor_modulate;
}
