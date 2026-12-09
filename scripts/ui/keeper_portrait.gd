class_name MoonKeeperPortrait
extends Control

var registry := MoonKeeperCatalog.new()
var canvas: Control
# How a dye-mask path becomes a texture. The playtest rehearsal can supply
# generated masks here so it writes nothing; the game uses imported files.
var mask_source: Callable = MoonUI.texture
# How makeup art becomes a texture. Synthetic rehearsal styles (paths that
# start with synthetic://) are supplied here; the game uses imported files.
var cosmetic_source: Callable = MoonUI.texture
# Set only by the playtest makeup rehearsal and tests: how synthetic://
# makeup is drawn. The shipped catalogue never names a synthetic path.
static var synthetic_textures: Callable
var appearance: Dictionary = {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas = Control.new()
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	resized.connect(layout)

func set_appearance(recipe: Dictionary) -> void:
	# A recipe the catalogue cannot draw (for example after an art swap went
	# wrong) shows the default Keeper, marked, rather than a blank or stale
	# frame. Missing layer files already fall back to a visible emblem.
	var fallback := not registry.valid_appearance(recipe, [], true)
	if fallback:
		push_warning("Keeper portrait cannot draw this recipe; showing the default")
		recipe = registry.default_appearance()
	set_meta("fallback", fallback)
	appearance = recipe.duplicate(true)
	for child in canvas.get_children():
		canvas.remove_child(child)
		child.queue_free()
	for contribution in registry.layers(appearance):
		var image: TextureRect
		if contribution.has("cosmetic"):
			image = TextureRect.new()
			image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			image = MoonUI.image(contribution.art, Vector2.ZERO)
		image.stretch_mode = TextureRect.STRETCH_SCALE
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.set_meta("source_art", contribution.art)
		image.set_meta("color_channel", contribution.channel)
		image.set_meta("layer_order", contribution.order)
		if contribution.has("cosmetic"):
			# One registered source per style: tinted by the chosen colour,
			# faded by the chosen amount. Nothing is baked into saved data.
			var art: String = contribution.art
			image.texture = synthetic_textures.call(art) if art.begins_with("synthetic://") and synthetic_textures.is_valid() else cosmetic_source.call(art)
			image.set_meta("cosmetic", contribution.cosmetic)
			var pigment := ShaderMaterial.new()
			pigment.shader = preload("res://scripts/ui/portrait_tint.gdshader")
			var rgba: Array = contribution.color
			pigment.set_shader_parameter("primary_color", Color(rgba[0], rgba[1], rgba[2], rgba[3]))
			pigment.set_shader_parameter("tint_mode", 1 if contribution.tint == "ramp" else 0)
			image.material = pigment
			image.modulate.a = contribution.amount
		elif contribution.channel != "":
			var tint := ShaderMaterial.new()
			tint.shader = preload("res://scripts/ui/portrait_tint.gdshader")
			var color: Array = appearance.colors[contribution.channel]
			tint.set_shader_parameter("primary_color", Color(color[0], color[1], color[2], color[3]))
			if contribution.get("tint", "multiply") == "ramp": tint.set_shader_parameter("tint_mode", 1)
			if contribution.hair_pattern:
				var secondary: Array = appearance.colors.hair_secondary
				tint.set_shader_parameter("secondary_color", Color(secondary[0], secondary[1], secondary[2], secondary[3]))
				tint.set_shader_parameter("pattern_mode", registry.data.hair_patterns.find(appearance.hair_pattern))
				var mask_path := MoonKeeperCatalog.dye_mask_path(contribution, appearance.hair_pattern)
				if not mask_path.is_empty():
					tint.set_shader_parameter("dye_mask", mask_source.call(mask_path))
					tint.set_shader_parameter("use_dye_mask", true)
					image.set_meta("dye_mask", mask_path)
			image.material = tint
		canvas.add_child(image)
	layout()

func layout() -> void:
	if appearance.is_empty(): return
	var frame: Array = registry.entry("bases", appearance.base).canvas
	var factor := minf(size.x / float(frame[0]), size.y / float(frame[1]))
	canvas.size = Vector2(frame[0], frame[1]) * factor
	canvas.position = (size - canvas.size) * 0.5
