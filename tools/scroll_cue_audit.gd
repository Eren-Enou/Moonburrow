extends SceneTree

# Draws the real app at a given phone's shape and pixel count, with the PC's
# graphics card, and saves a picture of each main screen plus measurements.
# Run it through tools/viewport_review.py, which keeps the window off screen.
# Review evidence only: it is not the phone (no Android, other GPU and colour).
#   ... --script tools/viewport_review.gd -- WIDTH HEIGHT OUT_DIR [CUTOUT_PIXELS [SCREEN,...]]
# The app never sees these numbers as anything but its window size.

const SAVE := "user://viewport-review.json"
const SEED := "res://tests/fixtures/android_complete_v1.json"

var app: Control
var logical: Vector2
var pixels: Vector2i
var out: String
var only: Array = []
var report := {"screens": {}}

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 8) -> void:
	for index in frames: await process_frame

func run() -> void:
	var args := OS.get_cmdline_user_args()
	pixels = Vector2i(int(args[0]), int(args[1]))
	out = args[2]
	var cutout := int(args[3]) if args.size() > 3 else 0
	if cutout > 0: MoonSafeArea.trial = Rect2i(0, cutout, pixels.x, pixels.y - cutout)
	if args.size() > 4 and not args[4].is_empty(): only = Array(args[4].split(","))
	report["cutout_pixels"] = cutout
	# The project's own stretch rule (canvas_items, expand), from its settings.
	var base := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
	var factor := minf(pixels.x / base.x, pixels.y / base.y)
	logical = Vector2(pixels) / factor
	report["pixels"] = [pixels.x, pixels.y]
	report["logical"] = [snappedf(logical.x, 0.1), snappedf(logical.y, 0.1)]
	report["pixels_per_unit"] = snappedf(factor, 0.001)
	report["renderer"] = RenderingServer.get_video_adapter_name()
	# A real window, as on a phone: a SubViewport softens panel edges and leaves
	# seams in translucent ones, which the phone does not do.
	root.borderless = true
	root.size = pixels
	await settle()
	if root.size != pixels or Vector2i(root.get_visible_rect().size.round()) != Vector2i(logical.round()):
		push_error("The window is %s, showing %s; wanted %s and %s" % [root.size, root.get_visible_rect().size, pixels, logical])
		quit(1)
		return
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".v1-original"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string(FileAccess.get_file_as_string(SEED))
	file.close()
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	prepare()
	await screens()
	var summary := FileAccess.open(out.path_join("report.json"), FileAccess.WRITE)
	summary.store_string(JSON.stringify(report, "  "))
	summary.close()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.3).timeout
	quit()

# A lived-in sanctuary: every friend, every place, Keepers, tales under way.
func prepare() -> void:
	app.close_overlay()
	var value: Dictionary = app.state.value
	value.settings.reduced_motion = true
	for key in ["music", "ambience", "sfx"]: value.settings[key] = 0.0
	app.audio.apply_settings(value.settings)
	value.tutorial = 6
	value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	for id in ["clover_biscuit", "dreamcap_tea", "ember_truffle", "midnight_macaron"]: value.offerings[id] = 1
	for place in app.wandering.data.locations:
		for entry in place.points:
			if entry.id not in value.wander.found: value.wander.found.append(entry.id)
	var looks: Array = app.atelier.keepers.data.review_looks
	app.atelier.save_keeper("", "Rosalind", "Reads by candlelight.", looks[0].appearance, -1, {"title": "Keeper of the moon window", "pronouns": "she/her"})
	app.atelier.save_keeper("", "Moss", "", looks[1].appearance)
	app.atelier.hang_portrait(keeper(), str(app.store.frames[0].id))
	app.tales.record().done["hex_spell"] = {"picks": {}}
	app.tales.record().active["button_table"] = {"stage": "the_table", "picks": {"treat": "dreamcap_tea", "on_the_table": "dreamcap_tea"}}

# A sketchbook with a few pages in it, and a Keeper with three looks.
func lived_in_sketchbook() -> void:
	var book: MoonSketchbook = app.sketchbook
	if not book.pages().is_empty(): return
	var looks: Array = app.atelier.keepers.data.review_looks
	for index in 4: app.atelier.save_keeper("", ["Fern", "Ottilie of the Upper Stair", "Juniper", "Pim"][index], "", looks[(index + 2) % looks.size()].appearance)
	var ids: Array = app.state.value.atelier.keeper_designs.map(func(record: Dictionary) -> String: return str(record.id))
	book.new_page("Two who met on the path", "two_who_met")
	for id in [ids[0], ids[3]]: book.toggle(0, id)
	book.new_page("Everyone with a hat", "")
	for id in ids: book.toggle(1, id)
	book.new_page("Someone Hex would recruit", "after_hex")
	book.toggle(2, ids[1])
	book.set_finished(2, true)
	for index in 3: book.keep_look(ids[0], looks[(index * 2) % looks.size()].appearance, ["Everyday", "For the long winter", ""][index])

func keeper() -> String:
	return str(app.state.value.atelier.keeper_designs[0].id)

func screens() -> void:
	await beginnings()
	await shot("home_exchange", func() -> void:
		app.companions.welcomed = true
		app.show_page("Home")
		await settle(4)
		app.play_exchange(app.content.get_node("Room"), app.household.data.moments.filter(func(entry: Dictionary) -> bool: return entry.id == "cushion_count")[0], 0))
	await shot("home_treasure", func() -> void:
		app.show_page("Home")
		await settle(4)
		app.treasure_touched("star_garland"))
	for page in ["Home", "Wander", "Forage", "Craft", "Grimoire", "Decor", "Journal", "Collections", "Atelier"]:
		await shot(page.to_lower(), func() -> void: app.show_page(page))
	for part in ["room", "treasures", "lights"]:
		await shot("decor_" + part, func() -> void: app.sanctuary_view.open_section(part))
	await shot("decor_try", func() -> void:
		app.state.value.owned_decor.erase("moss_cushion")
		app.sanctuary_view.try_treasure("moss_cushion", ""))
	await shot("decor_kept", func() -> void:
		var out: Dictionary = app.state.value.placements.duplicate()
		app.sanctuary.keep_arrangement("Moonlit dream")
		app.state.value.placements = {"wall": "crescent_mirror", "rug": "midnight_rug", "shelf": "crystal_ball", "cushion": "velvet_cushion", "lighting": "star_lantern"}
		app.state.value["atmosphere"] = "candlelit"
		app.sanctuary.keep_arrangement("Midnight, by candle")
		app.state.value.placements = out
		app.state.value["atmosphere"] = "moonlit"
		app.sanctuary_view.open_section("room")
		await settle(6)
		app.scroll.scroll_vertical = 100000)
	await shot("decor_compare", func() -> void: app.sanctuary_view.compare(1, true))
	var kept: Array = app.state.value.wander.notes
	app.state.value.wander.notes = ["button_supper", "button_cushions", "hex_scorch", "wisp_books", "selene_pool"]
	app.state.value.journal.done = ["cosy_corner", "lived_in"]
	await shot("journal_memories", func() -> void: app.journal_view.open_memories())
	await shot("journal_memories_below", func() -> void:
		app.journal_view.open_memories()
		await settle(8)
		app.scroll.scroll_vertical = 620)
	await shot("memory_album", func() -> void: app.memories_view.album("moonwater"))
	await shot("memory_find", func() -> void: app.memories_view.look_back("meadow_signpost", app.memories_view.album.bind("meadow")))
	await shot("memory_story", func() -> void: app.wander_view.show_story())
	await shot("memory_tale", func() -> void:
		var mask := {}
		for category in MoonTales.scene_def("velvet_mask").categories: mask[category.id] = MoonTales.default_selection(category)
		app.tales.record().done["velvet_masquerade"] = {"picks": {}, "scenes": {"velvet_mask": mask}}
		app.tales_view.remember("velvet_masquerade"))
	app.tales.record().done.erase("velvet_masquerade")
	app.state.value.wander.notes = kept
	app.state.value.journal.done = []
	for place in app.wandering.data.locations:
		await shot("place_" + str(place.id), func() -> void: app.wander_view.visit(str(place.id)))
	for place in app.wandering.data.locations:
		if place.id != "moonwater": continue
		await shot("find", func() -> void:
			app.wander_view.visit("moonwater")
			app.wander_view.look(str(place.points.back().id)))
	await shot("familiar_page", func() -> void: app.show_profile("button"))
	await shot("keeper_view", func() -> void: app.atelier_view.keeper_view.view(keeper()))
	await shot("sketchbook_pages", func() -> void:
		lived_in_sketchbook()
		app.sketchbook_view.show_pages())
	await shot("sketchbook_page", func() -> void: app.sketchbook_view.show_page(0))
	await shot("sketchbook_choose", func() -> void: app.sketchbook_view.choose_keepers(0))
	await shot("sketchbook_ideas", func() -> void: app.sketchbook_view.show_ideas())
	await shot("keeper_view_looks", func() -> void: app.atelier_view.keeper_view.view(keeper()))
	await shot("keeper_look", func() -> void: app.sketchbook_view.show_look(keeper(), 1, Callable()))
	await shot("company_place", func() -> void:
		app.company_view.sit("morel", app.show_profile.bind("morel"))
		await settle()
		app.company_view.touched())
	await shot("company_home", func() -> void:
		app.company_view.where = ""
		app.company_view.draw())
	await shot("telling_start", func() -> void: app.tales_view.tell_again("hex_spell", app.close_overlay))
	await shot("tale_table", func() -> void:
		app.tales.arrange("button_table", "tea", "celestial")
		app.tales_view.arrange("button_table"))
	await button_tale()
	await shot("tale_cauldron", func() -> void: app.tales_view.practise_with("hex_spell"))
	await shot("tale_cauldron_cast", func() -> void:
		app.tales_view.practise_with("hex_spell")
		app.tales.arrange("hex_spell", "ingredient", "clover")
		app.tales.arrange("hex_spell", "word", "sung")
		app.tales_view.cast_spell("hex_spell")
		await settle(6)
		(app.overlay.find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer).scroll_vertical = 100000)
	# Hex's workbench: nothing yet, something happening, and the page it made.
	app.tales.record().done["hex_spell"] = {"picks": {}, "discoveries": {"singing_stone": {"beside": ["flame", "moss"], "phenomenon": "hearthbloom", "method": "call", "name": "The Extremely Intentional Accident"}}}
	await shot("tale_workbench", func() -> void: app.tales_view.practise_with("hex_spell"))
	await shot("tale_workbench_observed", func() -> void:
		app.tales_view.practise_with("hex_spell")
		(app.overlay.find_child("ObserveStone", true, false) as Button).pressed.emit())
	await shot("tale_notebook", func() -> void: app.tales_view.remember("hex_spell"))
	app.tales.record().done["hex_spell"] = {"picks": {}}
	await shot("settings", func() -> void: app.show_settings())
	await shot("first_keeper", func() -> void: app.show_first_keeper())
	var view: MoonKeeperView = app.atelier_view.keeper_view
	await shot("keeper_editor", func() -> void: view.open_keeper(keeper()))
	await shot("keeper_colours", func() -> void:
		view.category("Colors")
		view.choose_channel("cloth_primary")
		view.choose_color("cloth_primary", app.atelier.keepers.data.palettes.teal)
		view.choose_color("cloth_primary", app.atelier.keepers.data.palettes.moss))
	await shot("keeper_compare", func() -> void: view.compare())
	await shot("keeper_surprise", func() -> void: view.offer_surprises())
	view.leave("Home")
	for index in 7: app.atelier.save_keeper("", "Keeper %d" % (index + 3), "", view.surprised(app.atelier.keepers.default_appearance()))
	await shot("keeper_library", func() -> void: app.show_page("Atelier"))
	await shot("keeper_library_details", func() -> void: view.show_library("details"))
	view.library_mode = ""
	# Every place in the sketchbook taken, and all of them asked to a party.
	var few: Array = app.state.value.atelier.keeper_designs.duplicate(true)
	var active: Dictionary = app.tales.record().active.duplicate(true)
	for index in range(few.size(), MoonSaveStore.MAX_KEEPERS): app.state.value.atelier.keeper_designs.append(few[index % few.size()].merged({"id": "%032x" % (index + 1)}, true))
	await shot("keeper_library_full", func() -> void: app.show_page("Atelier"))
	app.tales.record().active["velvet_masquerade"] = {"stage": "guest", "picks": {}}
	await shot("tale_guest", func() -> void: app.tales_view.open("velvet_masquerade"))
	app.tales.record().active = active
	app.state.value.atelier.keeper_designs = few

# The first minutes and the first friend, on a save that has neither; the
# lived-in sanctuary is put back afterwards.
func beginnings() -> void:
	var lived: Dictionary = app.state.value
	app.state.value = MoonState.new().value
	app.state.value.settings = lived.settings.duplicate()
	# The title and its invitation, as a first launch opens.
	await shot("intro", func() -> void:
		app.show_page("Home")
		app.show_intro())
	await shot("new_home", func() -> void: app.show_page("Home"))
	await shot("new_forage", func() -> void: app.show_page("Forage"))
	app.state.value.familiars = ["button"]
	app.state.value.tutorial = 6
	app.state.value.board[0] = "fungal_2"
	for index in range(3, 9): app.state.value.board[index] = "fungal_1"
	await shot("early_home", func() -> void: app.show_page("Home"))
	await shot("early_forage", func() -> void: app.show_page("Forage"))
	await shot("early_craft", func() -> void: app.show_page("Craft"))
	app.state.value = lived

# Button's whole tale, played through: for the artists and for the phone's eye.
func button_tale() -> void:
	const ID := "button_table"
	var view: MoonTalesView = app.tales_view
	var kept: Dictionary = app.tales.record().active[ID].duplicate(true)
	app.tales.record().active.erase(ID)
	await shot("button_1_offer", func() -> void: view.open(ID))
	app.tales.start(ID)
	await shot("button_1_invitation", func() -> void: view.open(ID))
	app.tales.answer(ID, "join", "love")
	app.tales.advance(ID, "")
	await shot("button_2_recipe", func() -> void: view.open(ID))
	app.tales.advance(ID, "midnight_macaron")
	await shot("button_2_share", journal_card.bind(ID))
	app.tales.advance(ID, "midnight_macaron")
	for part in [["cloth", "rose_velvet"], ["tea", "wildflower"], ["centre", "lantern"]]: app.tales.arrange(ID, part[0], part[1])
	await shot("button_3_cupboard", func() -> void: view.open(ID))
	await shot("button_3_choosing", func() -> void:
		view.choose_part(ID, "cloth", "moss_linen", "")
		view.choose_part(ID, "centre", "flowers", ""))
	await shot("button_3_choosing_other", func() -> void:
		view.choose_part(ID, "cloth", "midnight_blue", "")
		view.choose_part(ID, "tea", "celestial", "")
		view.choose_part(ID, "centre", "fallen_star", ""))
	await shot("button_3_card", journal_card.bind(ID))
	app.tales.advance(ID, "")
	await shot("button_4_moment", func() -> void: view.converse(ID, 2))
	await shot("button_4_quiet", func() -> void: view.answer_beat(ID, 2, "quiet"))
	await shot("button_5_ending", func() -> void: view.advance(ID, ""))
	if not only.is_empty() and "button_5_ending" not in only: app.tales.advance(ID, "")
	app.tales.record().done.erase(ID)
	app.tales.record().active[ID] = {"stage": "moment", "picks": {"on_the_table": "midnight_macaron", "together": "quiet"}}
	await shot("button_5_ending_table", func() -> void:
		view.advance(ID, "")
		await settle(4)
		var below := app.overlay.find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer
		below.scroll_vertical = 100000)
	await shot("button_6_memory", func() -> void: view.remember(ID))
	app.tales.record().done.erase(ID)
	app.tales.record().active[ID] = kept

func journal_card(id: String) -> void:
	app.show_page("Journal")
	await settle(4)
	var card: Control = app.content.find_child("Tale_" + id, true, false)
	if card != null: app.scroll.scroll_vertical += int(card.get_global_rect().position.y - app.scroll.get_global_rect().position.y)

func shot(id: String, show: Callable) -> void:
	if not only.is_empty() and id not in only: return
	app.close_overlay()
	show.call()
	await settle(14)
	var picture := root.get_texture().get_image()
	if picture == null or picture.is_empty():
		push_error("Nothing was drawn; run this with a real renderer (tools/viewport_review.py)")
		return
	picture.convert(Image.FORMAT_RGB8)
	picture.save_png(out.path_join(id + ".png"))
	report.screens[id] = {"cue": await cue_audit(id)}
	print("SHOT ", id)

# Every scroll cue on screen: what it covers, and whether scrolling to the
# end takes it away and shows each covered control whole.
func cue_audit(id: String) -> Array:
	var found: Array = []
	for cue in app.find_children("MoreBelow", "Control", true, false):
		if not cue.is_visible_in_tree(): continue
		var page: ScrollContainer = cue.page
		var band: Rect2 = cue.get_global_rect()
		var covered: Array = []
		for node in page.find_children("*", "Control", true, false):
			if not node.is_visible_in_tree() or not (node is Button or node is Label or node is LineEdit or node is TextureButton): continue
			var r: Rect2 = node.get_global_rect()
			if r.size.y > 1 and r.intersects(band) and r.intersects(page.get_global_rect()): covered.append(node)
		var entry := {"page": str(page.get_path()).get_file(), "covered": covered.map(func(n: Node) -> String: return "%s:%s" % [n.get_class(), (n.text.left(24) if "text" in n else n.name)]), "takes_touches": cue.mouse_filter != Control.MOUSE_FILTER_IGNORE}
		page.scroll_vertical = 1000000
		await settle(6)
		var area: Rect2 = page.get_global_rect()
		entry["hidden_at_end"] = not cue.visible
		var hidden: Array = []
		for node in covered:
			if not is_instance_valid(node) or not node.is_visible_in_tree(): continue
			page.scroll_vertical = 0
			await settle(2)
			# Scroll as a finger would, until it sits near the top of the page.
			page.scroll_vertical = int(node.get_global_rect().position.y - area.position.y - 12.0)
			await settle(3)
			var r: Rect2 = node.get_global_rect()
			var clear: bool = not cue.visible or r.end.y <= cue.get_global_rect().position.y + 0.5
			if not (area.grow(0.5).encloses(r) and clear): hidden.append("%s %s" % [node.name, str(r)])
		entry["not_revealed"] = hidden
		var picture := root.get_texture().get_image()
		if picture != null and not picture.is_empty():
			picture.convert(Image.FORMAT_RGB8)
			picture.save_png(out.path_join(id + "__end.png"))
		page.scroll_vertical = 0
		await settle(4)
		found.append(entry)
		print("CUE ", id, " ", JSON.stringify(entry))
	return found

# How far each piece of art is stretched: screen pixels per texture pixel.
# Above 1 the art is being enlarged and looks soft; far below 1 it wastes
# memory. Worst use of each file.
func art_scale() -> Dictionary:
	var factor: float = float(report.pixels_per_unit)
	var found := {}
	for node in app.find_children("*", "Control", true, false):
		if not (node is TextureRect or node is TextureButton) or not node.is_visible_in_tree(): continue
		var texture: Texture2D = node.texture if node is TextureRect else node.texture_normal
		if texture == null or not node.get_global_rect().intersects(Rect2(Vector2.ZERO, logical)): continue
		var source := texture.get_size()
		var drawn: Vector2 = node.size * node.get_global_transform().get_scale()
		var ratio := Vector2(drawn.x / source.x, drawn.y / source.y)
		var mode: int = node.stretch_mode
		var fit := maxf(ratio.x, ratio.y)
		if node is TextureRect and mode in [TextureRect.STRETCH_KEEP_ASPECT, TextureRect.STRETCH_KEEP_ASPECT_CENTERED]: fit = minf(ratio.x, ratio.y)
		if node is TextureButton and mode in [TextureButton.STRETCH_KEEP_ASPECT, TextureButton.STRETCH_KEEP_ASPECT_CENTERED]: fit = minf(ratio.x, ratio.y)
		var path: String = texture.resource_path
		if texture is AtlasTexture: path = (texture as AtlasTexture).atlas.resource_path
		if path.is_empty(): continue
		var shown := snappedf(fit * factor, 0.01)
		if not found.has(path) or shown > found[path].enlarged: found[path] = {"enlarged": shown, "texture": [source.x, source.y]}
	return found

# Anything past the side edges, and text smaller than 11 units of type.
func problems() -> Array:
	var found: Array = []
	for node in app.find_children("*", "Control", true, false):
		if not node.is_visible_in_tree(): continue
		var area: Rect2 = node.get_global_rect()
		if node is Label or node is Button or node is TextureRect:
			if area.size.x > 1 and (area.position.x < -1 or area.end.x > logical.x + 1): found.append("past the side: %s %s" % [node.name, str(area)])
	return found

# Share of the picture that is true black, nearly black and dark.
func light(picture: Image) -> Dictionary:
	var small: Image = picture.duplicate()
	small.resize(180, int(180.0 * picture.get_height() / picture.get_width()), Image.INTERPOLATE_LANCZOS)
	var black := 0
	var near := 0
	var dark := 0
	var total := small.get_width() * small.get_height()
	for y in small.get_height():
		for x in small.get_width():
			var value := small.get_pixel(x, y).get_luminance()
			if value < 0.004: black += 1
			if value < 0.04: near += 1
			if value < 0.12: dark += 1
	return {"black": snappedf(100.0 * black / total, 0.1), "under_4_percent": snappedf(100.0 * near / total, 0.1), "under_12_percent": snappedf(100.0 * dark / total, 0.1)}
