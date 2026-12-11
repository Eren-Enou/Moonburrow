extends "res://tools/keeper_review_raster.gd"

# Pictures to paint new Keeper pieces on, made from the painted Atelier
# (content/keeper_portraits_painted.json) by the headless review renderer:
# no window, the game's own layer rules, exactly 1024×1280 (the source size
# every layer must have). See docs/KEEPER_ART_REQUESTS.md.
#   godot --headless --audio-driver Dummy --path . --script tools/keeper_paint_templates.gd -- OUT_DIR
# Writes
#   paint_<what>.png  the Oval head without that kind of piece, on flat grey:
#                     paint the new piece on top, in place, at this size
#   heads.png         the four heads' outlines over one another: hair must
#                     cover all of them
#   placement.png     the pieces being replaced, as they sit today (small)

const BACKDROP := Color(0.5, 0.5, 0.5)
const SKIN := [0.86, 0.7, 0.6, 1.0]
const HEAD_COLOURS := [Color("ffffff"), Color("ffcc33"), Color("33ddff"), Color("ff55aa")]
# Each template draws everything but what is to be painted.
const TEMPLATES := {
	"hair": ["rear_hair", "front_hair", "fringe", "background"],
	"clothing": ["clothing", "rear_hair", "front_hair", "fringe", "background"],
	"ears": ["ears", "rear_hair", "front_hair", "fringe", "background"],
	"brows": ["brows", "rear_hair", "front_hair", "fringe", "background"],
	"mouth": ["mouth", "rear_hair", "front_hair", "fringe", "background"]}
const REPLACED := ["celestial_drape", "mosswild_collar", "back_prism", "back_moss", "ears_elf", "mouth_fangs", "rear_curls", "front_parted"]

func run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	registry.data = JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits_painted.json"))
	var look: Dictionary = registry.default_appearance()
	look.colors.skin = SKIN
	look.parts.clothing = "hearth_sweater"
	var slots: Array = ["base"] + registry.data.slots.keys()
	for name in TEMPLATES:
		var shown: Array = slots.filter(func(slot: String) -> bool: return slot not in TEMPLATES[name])
		save(flat(portrait(look, 2.0, shown)), out.path_join("paint_%s.png" % name))
	save(heads(), out.path_join("heads.png"))
	var sheet := Image.create_empty(4 * 256, 2 * 320, false, Image.FORMAT_RGBA8)
	for index in REPLACED.size():
		var worn: Dictionary = look.duplicate(true)
		var piece: Dictionary = registry.entry("parts", REPLACED[index])
		# Hair hides ears and collars, so only the hair pieces wear hair.
		worn.parts.erase("rear_hair")
		worn.parts[piece.slot] = piece.id
		if piece.slot == "front_hair": worn.parts.rear_hair = "hair_ribbon_waves"
		var cell := portrait(worn, 0.5)
		sheet.blend_rect(cell, Rect2i(Vector2i.ZERO, cell.get_size()), Vector2i((index % 4) * 256, (index / 4) * 320))
	save(flat(sheet), out.path_join("placement.png"))
	quit(0)

func flat(image: Image) -> Image:
	var result := Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	result.fill(BACKDROP)
	result.blend_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i.ZERO)
	return result

# Each head's skin, outlined in its own colour, over the grey frame. Names
# in the order of HEAD_COLOURS: Oval, Rounded, Heart, Tapered.
func heads() -> Image:
	var result := Image.create_empty(1024, 1280, false, Image.FORMAT_RGBA8)
	result.fill(BACKDROP)
	for index in registry.data.bases.size():
		var base: Dictionary = registry.data.bases[index]
		var skin := Image.load_from_file(base.layers.filter(func(layer: Dictionary) -> bool: return layer.order == 50)[0].art)
		skin.convert(Image.FORMAT_RGBA8)
		for y in range(1, 1279):
			for x in range(1, 1023):
				var inside := skin.get_pixel(x, y).a > 0.5
				if inside and (skin.get_pixel(x - 1, y).a <= 0.5 or skin.get_pixel(x + 1, y).a <= 0.5 or skin.get_pixel(x, y - 1).a <= 0.5 or skin.get_pixel(x, y + 1).a <= 0.5):
					for d in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: result.set_pixelv(Vector2i(x, y) + d, HEAD_COLOURS[index])
	return result

func save(image: Image, path: String) -> void:
	image.convert(Image.FORMAT_RGB8)
	print("TEMPLATE ", path, " ", image.get_size(), " error ", image.save_png(path))
