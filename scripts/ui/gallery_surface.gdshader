shader_type canvas_item;

// A saved Keeper hung in a painted arch (Selene's gallery; Codex's approved
// recipe, art 886127f docs/art-review/phase-v-2026-12-21/selene/manifest.json).
// TEXTURE is the Keeper as drawn by the Atelier, filling the opening. Over the
// painted wall beneath it: `portrait` of the Keeper and the rest of the wall's
// own pigment; a faint warm cast from the upper left and a cool one from the
// lower right; confined to the arch's mask, softened by `soften` painting pixels.
// Outside the mask, and wherever the Keeper is transparent, the wall shows as painted.
uniform sampler2D wall : filter_linear, repeat_disable;
uniform sampler2D mask : filter_linear, repeat_disable;
// The opening in the painting, as fractions of it: x, y, width, height.
uniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);
// The painting's size in its own pixels, for `soften`.
uniform vec2 canvas = vec2(1.0);
uniform float portrait : hint_range(0.0, 1.0) = 0.92;
uniform vec3 warm = vec3(0.0);
uniform vec3 cool = vec3(0.0);
uniform float soften = 0.0;

void fragment() {
	vec2 at = region.xy + UV * region.zw;
	vec4 keeper = texture(TEXTURE, UV);
	vec3 under = texture(wall, at).rgb;
	vec3 colour = mix(under, keeper.rgb, keeper.a * portrait);
	float along = clamp((UV.x + UV.y) * 0.5, 0.0, 1.0);
	colour += (warm * (1.0 - along) + cool * along) / 255.0 * keeper.a;
	vec2 step = vec2(soften) / canvas;
	float inside = texture(mask, at).r * 0.4;
	inside += texture(mask, at + vec2(step.x, 0.0)).r * 0.15;
	inside += texture(mask, at - vec2(step.x, 0.0)).r * 0.15;
	inside += texture(mask, at + vec2(0.0, step.y)).r * 0.15;
	inside += texture(mask, at - vec2(0.0, step.y)).r * 0.15;
	// The wall is already in `colour` wherever the Keeper is not.
	COLOR = vec4(clamp(colour, 0.0, 1.0), inside);
}
