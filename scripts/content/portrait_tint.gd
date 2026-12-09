class_name MoonPortraitTint
extends RefCounted

# The CPU twin of scripts/ui/portrait_tint.gdshader, used by the headless
# review renderer and by tests. Keep the two formulas identical.

static func pattern_mask(mode: int, u: float, v: float) -> float:
	match mode:
		1: return smoothstep(0.495, 0.505, u)
		2: return (smoothstep(0.32, 0.33, u) - smoothstep(0.39, 0.40, u)) + (smoothstep(0.65, 0.66, u) - smoothstep(0.69, 0.70, u))
		3: return smoothstep(0.12, 0.88, v)
	return 0.0

# One pixel: the dye weight picks the tint, then the original grayscale value
# is shaded with it (ramp) or multiplied by it. Alpha is never touched.
static func shade(value_rgb: Color, primary: Color, secondary: Color, weight: float, ramp: bool) -> Color:
	var tint := primary.lerp(secondary, clampf(weight, 0.0, 1.0))
	if ramp:
		var value := 0.299 * value_rgb.r + 0.587 * value_rgb.g + 0.114 * value_rgb.b
		var shadow := Color(tint.r * 0.32, tint.g * 0.28, tint.b * 0.42)
		var light := tint.lerp(Color.WHITE, 0.6)
		var result := shadow.lerp(tint, value * 2.0) if value < 0.5 else tint.lerp(light, (value - 0.5) * 2.0)
		return Color(result.r, result.g, result.b, value_rgb.a)
	return Color(value_rgb.r * tint.r, value_rgb.g * tint.g, value_rgb.b * tint.b, value_rgb.a)

# A whole layer. mode is the saved pattern's index (0 solid). A mask, when
# given, is the same size as the layer and replaces the UV formula.
static func tinted(source: Image, primary: Color, secondary: Color, mode: int, ramp := false, mask: Image = null) -> Image:
	var width := source.get_width()
	var height := source.get_height()
	var bytes := source.get_data()
	var weights := mask.get_data() if mask != null else PackedByteArray()
	var out := bytes.duplicate()
	for y in height:
		var v := (y + 0.5) / height
		for x in width:
			var i := (y * width + x) * 4
			if bytes[i + 3] == 0: continue
			var weight := 0.0
			if mode != 0: weight = pattern_mask(mode, (x + 0.5) / width, v) if mask == null else weights[i] / 255.0
			var tint := primary.lerp(secondary, clampf(weight, 0.0, 1.0))
			if ramp:
				# Same integer arithmetic as before masks existed, so review
				# sheets without masks stay byte-identical.
				var value := (0.299 * bytes[i] + 0.587 * bytes[i + 1] + 0.114 * bytes[i + 2]) / 255.0
				var shadow := Color(tint.r * 0.32, tint.g * 0.28, tint.b * 0.42)
				var light := tint.lerp(Color.WHITE, 0.6)
				var shaded := shadow.lerp(tint, value * 2.0) if value < 0.5 else tint.lerp(light, (value - 0.5) * 2.0)
				out[i] = int(shaded.r * 255)
				out[i + 1] = int(shaded.g * 255)
				out[i + 2] = int(shaded.b * 255)
			else:
				out[i] = int(bytes[i] * tint.r)
				out[i + 1] = int(bytes[i + 1] * tint.g)
				out[i + 2] = int(bytes[i + 2] * tint.b)
	return Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, out)

# Makeup amount: the layer's alpha scaled by amount (0..1), exactly as the
# portrait's modulate.a does on the GPU. Amount 0 leaves nothing to blend.
static func faded(source: Image, amount: float) -> Image:
	var bytes := source.get_data()
	var factor := clampf(amount, 0.0, 1.0)
	for i in range(3, bytes.size(), 4):
		bytes[i] = int(round(bytes[i] * factor))
	return Image.create_from_data(source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8, bytes)
