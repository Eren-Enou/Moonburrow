extends "res://tools/keeper_review_raster.gd"

# Art-owned CPU proof of HAIR_DYE_INTERFACE.md. The shipping renderer, shader,
# saves and shared source compositor are unchanged. Composition/ramp remain the
# shared implementation; only the proposed tint weight input is extended.
var selected_masks := {}
var current_mask := ""
var used_masks := {}

func portrait(appearance: Dictionary, scale: float) -> Image:
	selected_masks.clear()
	for layer in registry.layers(appearance):
		if layer.get("hair_pattern", false) and appearance.hair_pattern != "solid":
			var masks: Dictionary = layer.get("dye_masks", {})
			if masks.has(appearance.hair_pattern): selected_masks[layer.art] = masks[appearance.hair_pattern]
	return super.portrait(appearance, scale)

func pixels(path: String, scale: float, frame: Vector2i) -> Image:
	return super.raster(path, scale, frame)

func raster(path: String, scale: float, frame := Vector2i(512, 640)) -> Image:
	current_mask = selected_masks.get(path, "")
	return pixels(path, scale, frame)

func tinted(source: Image, primary: Color, secondary: Color, mode: int, ramp := false) -> Image:
	if mode == 0 or current_mask.is_empty(): return super.tinted(source, primary, secondary, mode, ramp)
	var mask := pixels(current_mask, source.get_width() / 512.0, Vector2i(512, 640))
	# Non-integral review scales truncate width/height independently. Deriving
	# scale from width can produce one fewer mask row; fit to EXACT source size.
	if mask.get_size() != source.get_size():
		mask = mask.duplicate()
		mask.resize(source.get_width(), source.get_height(), Image.INTERPOLATE_LANCZOS)
	used_masks[current_mask] = [mask.get_width(), mask.get_height()]
	var first := super.tinted(source, primary, Color.WHITE, 0, ramp)
	var second := super.tinted(source, secondary, Color.WHITE, 0, ramp)
	var a := first.get_data()
	var b := second.get_data()
	var weights := mask.get_data()
	for i in source.get_width() * source.get_height():
		if a[i * 4 + 3] == 0: continue
		var weight := weights[i * 4] / 255.0
		for channel in 3:
			var at := i * 4 + channel
			a[at] = int(lerpf(a[at], b[at], weight))
	return Image.create_from_data(source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8, a)

func run() -> void:
	super.run()
	var args := OS.get_cmdline_user_args()
	var file := FileAccess.open(args[0] + ".mask-proof.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"used_masks": used_masks,
		"scope": "Proposed-mask CPU proof; unchanged shared composition/ramp; not live renderer/GPU/export/Android evidence"}, "  "))
