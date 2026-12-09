extends "res://docs/art-review/keeper-pilot-v3/b3f-production/mask_review.gd"

# Art-only implementation of the already established app cosmetics contract.
# No application/save code is changed. Every material is resolved separately:
# the same PNG may be a base mouth and a differently tinted cosmetic pass.
class CosmeticsCatalog:
	extends MoonKeeperCatalog

	func style_for(kind: String, id: String) -> Dictionary:
		for style in data.get("cosmetics", {}).get(kind, {}).get("styles", []):
			if style.id == id: return style
		return {}

	func valid_appearance(value: Variant, entitlements: Array, preview: bool = false) -> bool:
		if not super.valid_appearance(value, entitlements, preview): return false
		if value.has("review_skin_aware") and not value.review_skin_aware is bool: return false
		var cosmetics: Variant = value.get("cosmetics", {})
		if not cosmetics is Dictionary: return false
		for kind in cosmetics:
			if not data.get("cosmetics", {}).has(kind): return false
			var choice: Variant = cosmetics[kind]
			if not choice is Dictionary or not choice.get("style") is String: return false
			if style_for(kind, choice.style).is_empty() or not valid_color(choice.get("color")): return false
			var amount: Variant = choice.get("amount")
			if not (amount is float or amount is int) or not is_finite(float(amount)) or amount < 0 or amount > 1: return false
		return true

	func layers(appearance: Dictionary) -> Array[Dictionary]:
		var result := super.layers(appearance)
		for layer in result:
			if appearance.get("review_skin_aware", false) and layer.has("adaptive_art"):
				layer.art = layer.adaptive_art
				layer.channel = "skin"
				layer.tint = "ramp"
			if layer.has("eye_variants"): layer.art = layer.eye_variants.get(appearance.parts.eyes, layer.art)
			if layer.has("opacity_control"): layer["amount"] = appearance.get("cosmetic_intensity", {}).get(layer.opacity_control, 1.0)
		for kind in appearance.get("cosmetics", {}):
			var choice: Dictionary = appearance.cosmetics[kind]
			if float(choice.amount) <= 0: continue
			var definition: Dictionary = data.cosmetics[kind]
			var style := style_for(kind, choice.style)
			var art: String = style.get("art", "")
			if kind == "lipstick":
				art = style.get("masks", {}).get(appearance.parts.mouth, "")
			elif style.has("eyes") and appearance.parts.eyes not in style.eyes:
				continue
			elif style.has("art_by_eyes"):
				art = style.art_by_eyes.get(appearance.parts.eyes, "")
			if art.is_empty(): continue
			result.append({"art":art, "channel":"", "order":definition.order, "hair_pattern":false, "tint":definition.tint, "cosmetic_color":choice.color, "amount":choice.amount, "cosmetic_kind":kind})
		result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.order < b.order)
		return result

var material_cache := {}
var imported_inputs := false
var active_art := ""
var active_scale := 1.0

func _initialize() -> void:
	registry = CosmeticsCatalog.new()
	super._initialize()

func pixels(path: String, scale: float, frame: Vector2i) -> Image:
	if not imported_inputs: return super.pixels(path, scale, frame)
	var key := "imported:" + path + "@" + str(scale)
	if cache.has(key): return cache[key]
	var texture := load(path) as Texture2D
	assert(texture != null)
	var image := texture.get_image()
	image.convert(Image.FORMAT_RGBA8)
	image.resize(int(frame.x * scale), int(frame.y * scale), Image.INTERPOLATE_LANCZOS)
	cache[key] = image
	return image

func portrait(appearance: Dictionary, scale: float) -> Image:
	selected_masks.clear()
	var layers := registry.layers(appearance)
	for layer in layers:
		if layer.get("hair_pattern", false) and appearance.hair_pattern != "solid":
			if layer.get("dye_masks", {}).has(appearance.hair_pattern): selected_masks[layer.art] = layer.dye_masks[appearance.hair_pattern]
	var frame: Array = registry.entry("bases", appearance.base).canvas
	var canvas := Image.create_empty(int(frame[0]*scale), int(frame[1]*scale), false, Image.FORMAT_RGBA8)
	for contribution in layers:
		var key := str([contribution, appearance.colors, appearance.hair_pattern, scale, imported_inputs])
		var material: Image
		if material_cache.has(key):
			material = material_cache[key]
		else:
			material = raster(contribution.art, scale, Vector2i(int(frame[0]),int(frame[1])))
			if contribution.has("cosmetic_color"):
				material = tinted(material, color_of(contribution.cosmetic_color), Color.WHITE, 0, contribution.tint == "ramp")
			elif contribution.channel != "":
				var mode: int = registry.data.hair_patterns.find(appearance.hair_pattern) if contribution.hair_pattern else 0
				var secondary := color_of(appearance.colors.hair_secondary) if contribution.hair_pattern else Color.WHITE
				material = tinted(material, color_of(appearance.colors[contribution.channel]), secondary, mode, contribution.get("tint", "multiply") == "ramp")
			var amount := float(contribution.get("amount", 1.0))
			if amount < 1.0:
				var bytes := material.get_data()
				for i in material.get_width()*material.get_height(): bytes[i*4+3] = int(bytes[i*4+3]*amount)
				material = Image.create_from_data(material.get_width(),material.get_height(),false,Image.FORMAT_RGBA8,bytes)
			material_cache[key] = material
		canvas.blend_rect(material,Rect2i(Vector2i.ZERO,material.get_size()),Vector2i.ZERO)
	return canvas

func run() -> void:
	var args := OS.get_cmdline_user_args()
	registry.data = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
	var looks: Array = registry.data[args[2]]
	var scale := float(args[3])
	var columns := int(args[4])
	var mode := args[5]
	imported_inputs = args.size() > 6 and args[6] == "imported"
	var crop := Rect2i(210,420,604,240) if mode == "eyes" else Rect2i(245,420,534,470)
	if mode == "full": crop = Rect2i(0,0,1024,1280)
	var size := Vector2i(int(crop.size.x*scale/2),int(crop.size.y*scale/2))
	var at := Vector2i(int(crop.position.x*scale/2),int(crop.position.y*scale/2))
	var sheet := Image.create_empty(columns*(size.x+12)+12,int(ceil(looks.size()/float(columns)))*(size.y+12)+12,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("211a29"))
	for i in looks.size():
		assert(registry.valid_appearance(looks[i].appearance,[],true),looks[i].name)
		var picture := portrait(looks[i].appearance,scale)
		if mode == "full":
			var folder := args[0].get_basename()+"-individual"
			DirAccess.make_dir_recursive_absolute(folder)
			picture.save_png(folder+"/"+str(i+1).pad_zeros(2)+".png")
		sheet.blend_rect(picture.get_region(Rect2i(at,size)),Rect2i(Vector2i.ZERO,size),Vector2i(12+(i%columns)*(size.x+12),12+(i/columns)*(size.y+12)))
		print("B3H STYLE TILE: ",i+1,"/",looks.size()," ",looks[i].name)
	var error := sheet.save_png(args[0])
	var evidence := FileAccess.open(args[0]+".proof.json",FileAccess.WRITE)
	evidence.store_string(JSON.stringify({"count":looks.size(),"section":args[2],"cell":[size.x,size.y],"source_crop":[crop.position.x,crop.position.y,crop.size.x,crop.size.y],"inputs":"imported Texture2D.get_image" if imported_inputs else "source PNG", "scope":"Shared CPU raster/tint/blend plus isolated app-contract input adapter; not live/GPU/device acceptance"},"  "))
	print("B3H STYLES: ",looks.size()," ",mode," composites; error ",error)
	quit(0 if error == OK else 1)
