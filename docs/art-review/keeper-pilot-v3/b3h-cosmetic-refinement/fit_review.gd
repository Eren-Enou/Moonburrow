extends "res://docs/art-review/keeper-pilot-v3/b3f-production/mask_review.gd"

# Art-only proposed eye-variant and opacity input adapter. Shared layer order,
# rasterization, paint ramp, dye behavior and alpha composition are inherited.
# No live renderer/save/UI change; artistic approval remains outstanding.
class EyeFitCatalog:
	extends MoonKeeperCatalog

	func valid_appearance(value: Variant, entitlements: Array, preview: bool = false) -> bool:
		if not super.valid_appearance(value, entitlements, preview): return false
		var strengths: Variant = value.get("cosmetic_intensity", {})
		if value.has("review_skin_aware") and not value.review_skin_aware is bool: return false
		if not strengths is Dictionary: return false
		for key in strengths:
			if key not in ["makeup_liner", "makeup_shadow", "makeup_lashes", "makeup_blush", "facial_shading"]: return false
			var amount: Variant = strengths[key]
			if not (amount is float or amount is int) or not is_finite(float(amount)) or amount < 0 or amount > 1: return false
		for id in value.parts.values():
			for layer in entry("parts", id).layers:
				if layer.has("eye_variants") and not layer.eye_variants.has(value.parts.eyes): return false
		return true

	func layers(appearance: Dictionary) -> Array[Dictionary]:
		var result := super.layers(appearance)
		for layer in result:
			if appearance.get("review_skin_aware", false) and layer.has("adaptive_art"):
				layer.art = layer.adaptive_art
				layer.channel = "skin"
				layer.tint = "ramp"
			if layer.has("eye_variants"):
				layer.art = layer.eye_variants[appearance.parts.eyes]
			if layer.has("opacity_control"):
				layer["review_opacity"] = appearance.get("cosmetic_intensity", {}).get(layer.opacity_control, 1.0)
		return result

var opacity_by_art := {}
var tint_cache := {}
var alpha_cache := {}
var current_art := ""
var current_scale := 1.0
var current_opacity := 1.0
var crop_mode := "eyes"

func _initialize() -> void:
	registry = EyeFitCatalog.new()
	super._initialize()

func portrait(appearance: Dictionary, scale: float) -> Image:
	opacity_by_art.clear()
	for layer in registry.layers(appearance):
		opacity_by_art[layer.art] = float(layer.get("review_opacity", 1.0))
	return super.portrait(appearance, scale)

func raster(path: String, scale: float, frame := Vector2i(512, 640)) -> Image:
	current_art = path
	current_scale = scale
	current_opacity = opacity_by_art.get(path, 1.0)
	var im := super.raster(path, scale, frame)
	if current_opacity >= 1.0: return im
	var key := path + "@" + str(scale) + "@" + str(current_opacity)
	if alpha_cache.has(key): return alpha_cache[key]
	var bytes := im.get_data()
	for i in im.get_width() * im.get_height():
		bytes[i * 4 + 3] = int(bytes[i * 4 + 3] * current_opacity)
	var faded := Image.create_from_data(im.get_width(), im.get_height(), false, Image.FORMAT_RGBA8, bytes)
	alpha_cache[key] = faded
	return faded

func tinted(source: Image, primary: Color, secondary: Color, mode: int, ramp := false) -> Image:
	var key := str([current_art, current_scale, current_opacity, current_mask, primary, secondary, mode, ramp])
	if tint_cache.has(key): return tint_cache[key]
	var result := super.tinted(source, primary, secondary, mode, ramp)
	tint_cache[key] = result
	return result

func run() -> void:
	var args := OS.get_cmdline_user_args()
	# OUTPUT catalog section scale columns [eyes|face|full]
	registry.data = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
	var looks: Array = registry.data[args[2]]
	var scale := float(args[3])
	var columns := int(args[4])
	var mode := args[5] if args.size() > 5 else "eyes"
	var crop := Rect2i(270, 465, 484, 165) if mode == "eyes" else Rect2i(270, 435, 484, 430)
	if mode == "full": crop = Rect2i(0, 0, 1024, 1280)
	var at := Vector2i(roundi(crop.position.x * scale / 2.0), roundi(crop.position.y * scale / 2.0))
	var size := Vector2i(int(crop.size.x * scale / 2.0), int(crop.size.y * scale / 2.0))
	var rows := int(ceil(looks.size() / float(columns)))
	var sheet := Image.create_empty(columns * (size.x + 12) + 12, rows * (size.y + 12) + 12, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("211a29"))
	for i in looks.size():
		var picture := portrait(looks[i].appearance, scale)
		var tile := picture.get_region(Rect2i(at, size))
		sheet.blend_rect(tile, Rect2i(Vector2i.ZERO, size), Vector2i(12 + (i % columns) * (size.x + 12), 12 + (i / columns) * (size.y + 12)))
	var error := sheet.save_png(args[0])
	var evidence := FileAccess.open(args[0] + ".proof.json", FileAccess.WRITE)
	evidence.store_string(JSON.stringify({"count": looks.size(), "section": args[2], "crop_source": [crop.position.x, crop.position.y, crop.size.x, crop.size.y], "cell": [size.x, size.y], "used_masks": used_masks, "scope": "Actual shared CPU composition + art-only eye-variant/opacity adapter; no live/GPU/device approval"}, "  "))
	print("B3H REVIEW: ", looks.size(), " ", mode, " composites; cell ", size, "; error ", error)
	quit(0 if error == OK else 1)
