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
# A portrait shown for its own sake (the viewer, a saved picture) may use the
# pack's larger copies of its layers, where a pack has them and the portrait
# is drawn large enough to show the difference. Everywhere else, and on
# smaller screens, the ordinary files are used.
var detailed := false
# Screen pixels per ordinary texture pixel from which the copy is worth its
# memory. A 720-pixel-wide screen's viewer is at about 1.4.
const ENLARGED := 1.6
# Where a layer's larger copy is, or "" when the pack has none.
var large_source: Callable = large_copy
# False loads the copies at once (a picture being saved); true shows the
# ordinary layers first and sharpens them as the copies arrive.
var patient := true
var awaited: Array = []
# Slots to draw ("base" and "makeup" included), or empty for everything. Used
# for close-ups of one choice; the recipe itself is always complete.
var shown: Array = []

static func large_copy(path: String) -> String:
	var copy := path.get_base_dir().path_join("large").path_join(path.get_file())
	return copy if ResourceLoader.exists(copy) else ""

# How much the drawn portrait enlarges an ordinary layer of this size.
func enlargement(texture: Texture2D) -> float:
	if texture == null or texture.get_height() == 0: return 0.0
	var units := canvas.size.y * absf(canvas.get_global_transform().get_scale().y) if is_inside_tree() else canvas.size.y
	# A picture being saved is drawn at its own size, away from the screen.
	var on_screen := is_inside_tree() and not get_viewport() is SubViewport
	var pixels := absf(get_viewport().get_screen_transform().get_scale().y) if on_screen else 1.0
	return units * pixels / texture.get_height()

func sharpen() -> void:
	if not detailed or appearance.is_empty() or not is_inside_tree(): return
	for image in canvas.get_children():
		if image.has_meta("large") or enlargement(image.texture) < ENLARGED: continue
		var copy: String = large_source.call(str(image.get_meta("source_art")))
		if copy.is_empty(): continue
		image.set_meta("large", copy)
		if not patient: image.texture = load(copy)
		elif ResourceLoader.load_threaded_request(copy) == OK: awaited.append([copy, image])
	set_process(not awaited.is_empty())

# All together, so a half-sharpened face is never shown.
func _process(_delta: float) -> void:
	for waiting in awaited:
		if ResourceLoader.load_threaded_get_status(waiting[0]) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
	collect()

func collect() -> void:
	for waiting in awaited:
		var copy := ResourceLoader.load_threaded_get(waiting[0]) as Texture2D
		if copy != null and is_instance_valid(waiting[1]): waiting[1].texture = copy
	awaited.clear()
	set_process(false)

# Closing the viewer early still collects what was asked for; otherwise the
# loader would keep a whole Keeper's large layers in memory.
func _exit_tree() -> void:
	collect()

func _ready() -> void:
	set_process(not awaited.is_empty())
	# A size given before joining the tree sends no `resized`.
	layout()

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
	canvas.clip_contents = false
	for child in canvas.get_children():
		canvas.remove_child(child)
		child.queue_free()
	for contribution in registry.layers(appearance):
		if not shown.is_empty() and contribution.slot not in shown: continue
		var image: TextureRect
		if contribution.has("cosmetic"):
			image = TextureRect.new()
			image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			image = MoonUI.image(contribution.art, Vector2.ZERO)
		image.stretch_mode = TextureRect.STRETCH_SCALE
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if contribution.has("fit"): place(image, contribution.fit)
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

# A layer drawn somewhere other than exactly over the whole frame: where its
# picture's corners go, as [left, top, width, height] in the frame's own units.
# What ends up outside the frame is cut off, as it would be in a painting.
func place(image: TextureRect, fit: Array) -> void:
	var frame: Array = registry.entry("bases", appearance.base).canvas
	image.anchor_left = float(fit[0]) / frame[0]
	image.anchor_top = float(fit[1]) / frame[1]
	image.anchor_right = float(fit[0] + fit[2]) / frame[0]
	image.anchor_bottom = float(fit[1] + fit[3]) / frame[1]
	image.set_meta("fit", fit)
	canvas.clip_contents = true

func layout() -> void:
	if appearance.is_empty(): return
	var frame: Array = registry.entry("bases", appearance.base).canvas
	var factor := minf(size.x / float(frame[0]), size.y / float(frame[1]))
	canvas.size = Vector2(frame[0], frame[1]) * factor
	canvas.position = (size - canvas.size) * 0.5
	sharpen()
