class_name MoonKeeperThumbs
extends Node

# Small pictures of the choices in the Keeper editor: this Keeper, close up,
# wearing one option. Drawn by the game's own renderer, one at a time, so any
# art pack works without prepared thumbnails and only one option's full layers
# are in memory at once. Each picture starts blank and fills in when ready.
# The sketchbook's small portraits are drawn here too: a page of painted
# Keepers, each with all their layers, is more than a phone should hold.

const FRAME := Vector2(512, 640)
# Logical size of one picture, at most; narrow screens show it smaller.
const PICTURE := Vector2(200, 160)
# And of a whole portrait, as the sketchbook shows it.
const PORTRAIT := Vector2(240, 300)
const BACKDROP := Color("2c2438")
const MAX_KEPT := 48

const FACE := ["base", "ears", "eyes", "brows", "nose", "mouth", "markings", "facial_shading"]
static var HEAD: Array = FACE + ["rear_hair", "front_hair", "fringe"]
# What part of the portrait frame each choice is about, and which of the
# Keeper's own pieces are drawn around it.
const EYES := Rect2(151, 200, 210, 167)
const MOUTH := Rect2(171, 305, 170, 135)
const WHOLE_FACE := Rect2(76, 190, 360, 286)
static var VIEWS := {
	"base": [WHOLE_FACE, FACE], "size": [Rect2(116, 190, 280, 223), FACE],
	"eyes": [EYES, FACE], "brows": [Rect2(151, 170, 210, 167), FACE], "nose": [Rect2(171, 255, 170, 135), FACE],
	"mouth": [MOUTH, FACE], "ears": [WHOLE_FACE, FACE], "markings": [Rect2(131, 230, 250, 199), FACE],
	"facial_shading": [WHOLE_FACE, FACE],
	"rear_hair": [Rect2(-40, 45, 592, 471), FACE + ["rear_hair"]], "front_hair": [Rect2(6, 60, 500, 398), HEAD], "fringe": [Rect2(56, 70, 400, 318), HEAD],
	"clothing": [Rect2(56, 322, 400, 318), ["base", "clothing"]],
	"head_feature": [Rect2(56, 20, 400, 318), HEAD + ["head_feature"]], "hair_clip": [Rect2(216, 110, 220, 175), HEAD + ["hair_clip"]],
	"glasses": [Rect2(126, 190, 260, 207), FACE + ["glasses"]], "earrings": [Rect2(96, 250, 320, 255), FACE + ["earrings"]],
	"piercing": [Rect2(171, 255, 170, 135), FACE + ["piercing"]],
	"choker": [Rect2(136, 400, 240, 191), ["base", "clothing", "choker"]], "necklace": [Rect2(136, 430, 240, 191), ["base", "clothing", "necklace"]],
	"background": [Rect2(0, 0, 512, 407), ["background"]],
	# Everything they wear, head and shoulders ([] is every piece).
	"look": [Rect2(-44, 60, 600, 480), []],
	"portrait": [Rect2(Vector2.ZERO, FRAME), []],
	"shadow": [EYES, FACE + ["makeup"]], "liner": [EYES, FACE + ["makeup"]], "lashes": [EYES, FACE + ["makeup"]],
	"blush": [Rect2(131, 230, 250, 199), FACE + ["makeup"]], "lipstick": [MOUTH, FACE + ["makeup"]]}

var registry := MoonKeeperCatalog.new()
var kept := {}       # key -> finished texture, oldest first
var waiting := {}    # key -> {texture, appearance, view}, in page order
var stage: SubViewport
var current := ""
var files: Array = []    # held while the current picture is drawn
var frames := 0
var blank: Texture2D   # shown by every picture until its own is drawn

func _ready() -> void:
	set_process(not waiting.is_empty())

# Call before building a page: pictures it does not ask for again are dropped.
func begin() -> void:
	for key in waiting.keys():
		if key != current: waiting.erase(key)

# The sketchbook's own portraits stay, so that coming back shows everyone.
func forget() -> void:
	waiting.clear()
	for key in kept.keys():
		if not is_portrait(key): kept.erase(key)
	finish()

static func is_portrait(key: String) -> bool:
	return key.begins_with("[\"portrait\"")

func holds(view: String, slot: String) -> bool:
	return VIEWS[view][1].is_empty() or slot in VIEWS[view][1]

# A picture of `appearance` as `view` shows it, now or as soon as it is drawn.
# The recipe is kept until then, so pass a copy nobody will change.
func picture(appearance: Dictionary, view: String) -> Texture2D:
	var size := Vector2i(((PORTRAIT if view == "portrait" else PICTURE) * density()).round())
	var key := key_of(appearance, view, size)
	if kept.has(key):
		var found: Texture2D = kept[key]
		kept.erase(key)
		kept[key] = found
		return found
	if waiting.has(key): return waiting[key].texture
	if blank == null or Vector2i(blank.get_size()) != size:
		var empty := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGB8)
		empty.fill(BACKDROP)
		waiting_mark(empty)
		blank = ImageTexture.create_from_image(empty)
	# One choice of hair asks for every picture on the page again: a picture
	# gets memory of its own only when there is something to put in it.
	var texture := AtlasTexture.new()
	texture.atlas = blank
	waiting[key] = {"texture": texture, "appearance": appearance, "view": view, "size": size}
	set_process(true)
	return texture

# A faint crescent: this one is on its way, not missing.
static func waiting_mark(image: Image) -> void:
	var middle := Vector2(image.get_size()) * 0.5
	var radius := minf(middle.x, middle.y) * 0.22
	var colour := BACKDROP.lerp(Color("bfb0cc"), 0.45)
	for y in range(int(middle.y - radius) - 1, int(middle.y + radius) + 2):
		for x in range(int(middle.x - radius) - 1, int(middle.x + radius) + 2):
			var at := Vector2(x + 0.5, y + 0.5)
			var within := clampf(radius - at.distance_to(middle) + 0.5, 0.0, 1.0) * clampf(at.distance_to(middle + Vector2(radius * 0.45, -radius * 0.2)) - radius * 0.85 + 0.5, 0.0, 1.0)
			if within > 0.0: image.set_pixel(x, y, BACKDROP.lerp(colour, within))

func density() -> float:
	return clampf(get_viewport().get_screen_transform().get_scale().x, 1.0, 2.0) if is_inside_tree() else 1.0

# The pieces in view and the colours, so choosing an outfit does not redraw
# the noses. Worked out for every choice on every page, so it stays cheap.
func key_of(appearance: Dictionary, view: String, size: Vector2i) -> String:
	var seen: Array = [view, size.x, appearance.base, appearance.hair_pattern, appearance.colors]
	for slot in VIEWS[view][1] if not VIEWS[view][1].is_empty() else registry.data.slots.keys() + ["makeup"]:
		if slot == "makeup": seen.append(appearance.get("cosmetics", {}))
		else: seen.append(appearance.parts.get(slot, ""))
	return JSON.stringify(seen)

# Headless runs have nothing to draw with; pictures stay blank there.
func can_draw() -> bool:
	return DisplayServer.get_name() != "headless"

func _process(_delta: float) -> void:
	if waiting.is_empty() or not can_draw():
		set_process(false)
		return
	if current.is_empty():
		# Scrolled past before its turn came: nobody shows it any more.
		var next: String = waiting.keys()[0]
		if unwanted(waiting[next].texture): waiting.erase(next)
		else: start(next)
	elif stage.get_child_count() == 0:
		for path in files:
			if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
		compose()
	else:
		frames += 1
		if frames < 2: return
		var entry: Dictionary = waiting.get(current, {})
		var image := stage.get_texture().get_image()
		if not entry.is_empty() and image != null and not image.is_empty():
			image.convert(Image.FORMAT_RGB8)
			image.resize(entry.size.x, entry.size.y, Image.INTERPOLATE_LANCZOS)
			entry.texture.atlas = ImageTexture.create_from_image(image)
			kept[current] = entry.texture
			if kept.size() > MAX_KEPT: kept.erase(kept.keys()[0])
		waiting.erase(current)
		finish()

# Held by nothing but the queue and the two halves of this call. The test
# would notice if an engine update counted differently.
static func unwanted(texture: Texture2D) -> bool:
	return texture.get_reference_count() <= 3

func start(key: String) -> void:
	if stage == null:
		stage = SubViewport.new()
		stage.disable_3d = true
		stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(stage)
	current = key
	var entry: Dictionary = waiting[key]
	for layer in registry.layers(entry.appearance):
		if not holds(entry.view, layer.slot): continue
		for path in [layer.art, MoonKeeperCatalog.dye_mask_path(layer, entry.appearance.hair_pattern)]:
			if path in files or not ResourceLoader.exists(path): continue
			if ResourceLoader.load_threaded_request(path) == OK: files.append(path)

# Twice the size needed, then reduced: the layers have no smaller versions of
# their own and would shimmer if shrunk directly.
func compose() -> void:
	var textures: Array = files.map(func(path: String) -> Resource: return ResourceLoader.load_threaded_get(path))
	files.clear()
	var entry: Dictionary = waiting.get(current, {})
	if entry.is_empty():
		finish()
		return
	var crop: Rect2 = VIEWS[entry.view][0]
	stage.size = entry.size * 2
	var backdrop := ColorRect.new()
	backdrop.color = BACKDROP
	backdrop.size = Vector2(stage.size)
	stage.add_child(backdrop)
	var portrait := MoonKeeperPortrait.new()
	portrait.registry = registry
	portrait.shown = VIEWS[entry.view][1]
	var factor: float = stage.size.x / crop.size.x
	portrait.size = FRAME * factor
	portrait.position = -crop.position * factor
	portrait.set_appearance(entry.appearance)
	stage.add_child(portrait)
	stage.render_target_update_mode = SubViewport.UPDATE_ONCE
	frames = 0
	textures.clear()

func finish() -> void:
	for path in files: ResourceLoader.load_threaded_get(path)
	files.clear()
	current = ""
	if stage == null: return
	stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for child in stage.get_children():
		stage.remove_child(child)
		child.queue_free()

func _exit_tree() -> void:
	finish()
