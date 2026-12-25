extends Control
## Staged only into the isolated playtest package (org.moonburrow.sanctuary.playtest),
## never into the gift export. That package has its own app data, so nothing
## here can reach the main or QA apps' saves. On each launch the tester picks
## a sanctuary, each with its own save file. Two try the painted Atelier, which
## is provisional and only in this package; its saves may hold new pieces, so
## they are never opened with the game's own catalogue, nor the other way round:
## - Painted Atelier: a complete sanctuary whose Keepers were drawn before it.
## - Painted Atelier, new player.
## And two with the game's own art:
## - Fresh start: a brand-new player (the first-session experience).
## - Established: a complete original-game save (all eight friends) meeting the
##   Creative Sanctuary for the first time, as the gift recipient will.

const FRESH := "user://playtest-fresh.json"
const ESTABLISHED := "user://playtest-established.json"
const SEED := "res://playtest_runtime/established.json"
const LARGE := "user://playtest-large-catalog.json"
const TALE := "user://playtest-tale.json"
const PAINTED := "user://playtest-painted.json"
const PAINTED_NEW := "user://playtest-painted-new.json"
const PAINTED_SEED := "res://playtest_runtime/earlier_keepers.json"
# The painted Atelier is the live game since Dec 24, so these choices open its own catalogue.
const PAINTED_CATALOG := "res://content/keeper_portraits.json"

var app: Control
var chooser: VBoxContainer

func _ready() -> void:
	# The layout test builds the chooser headless; nothing else may run here.
	if not has_meta("layout_test") and (not OS.has_feature("moonburrow_playtest") or OS.is_debug_build()):
		push_error("The playtest entry runs only in the isolated playtest export")
		get_tree().quit(1)
		return
	MoonKeeperCatalog.shared = {}
	theme = MoonUI.theme()
	var backdrop := ColorRect.new()
	backdrop.color = MoonUI.INK
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var margin := MarginContainer.new()
	for side in ["left", "right"]: margin.add_theme_constant_override("margin_" + side, 28)
	margin.add_theme_constant_override("margin_top", 70)
	margin.add_theme_constant_override("margin_bottom", 40)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	scroll.add_child(margin)
	chooser = VBoxContainer.new()
	chooser.name = "PlaytestChooser"
	chooser.add_theme_constant_override("separation", 14)
	margin.add_child(chooser)
	chooser.add_child(MoonUI.label("Moonburrow playtest", 34, MoonUI.GOLD))
	chooser.add_child(MoonUI.label("Separate sanctuaries for trying the game. None touches the real Moonburrow app. Close the app to come back here.", 19))
	chooser.add_child(MoonUI.label("The painted Atelier", 24, MoonUI.GOLD))
	chooser.add_child(MoonUI.label("Trial artwork, not final. Every piece is painted now; nothing here is approved yet.", 17, Color("e7a3c0")))
	choice("Painted Atelier", "PlaytestPainted", PAINTED, open_painted.bind(PAINTED, PAINTED_SEED), "A finished sanctuary, with Keepers and outfits made before the new paintings.")
	choice("Painted Atelier, new player", "PlaytestPaintedNew", PAINTED_NEW, open_painted.bind(PAINTED_NEW, ""), "Draw your very first Keeper.")
	chooser.add_child(MoonUI.label("The game with its present art", 24, MoonUI.GOLD))
	choice("Fresh start", "PlaytestFresh", FRESH, open.bind(FRESH), "Play as a brand-new player, from the very first scene.")
	choice("Established sanctuary", "PlaytestEstablished", ESTABLISHED, open_established, "A finished original game, all eight friends home, meeting everything new for the first time.")
	var shown := chooser
	var more := VBoxContainer.new()
	more.name = "PlaytestMore"
	more.add_theme_constant_override("separation", 14)
	more.visible = false
	var unfold := MoonUI.button("Begin again, and developer checks", func() -> void: more.visible = not more.visible)
	unfold.name = "PlaytestUnfold"
	unfold.custom_minimum_size.y = 56
	shown.add_child(unfold)
	shown.add_child(more)
	chooser = more
	chooser.add_child(MoonUI.label("Begin one again (only inside this playtest app):", 17, Color("bfb0cc")))
	for entry in [["fresh", "Fresh", FRESH], ["established", "Established", ESTABLISHED], ["painted", "Painted", PAINTED], ["new painted", "PaintedNew", PAINTED_NEW]]:
		var again := MoonUI.button("Restart the %s sanctuary" % entry[0], func() -> void: pass)
		again.name = "PlaytestRestart" + entry[1]
		again.pressed.connect(restart.bind(entry[2], again))
		again.custom_minimum_size.y = 56
		again.disabled = not FileAccess.file_exists(entry[2])
		chooser.add_child(again)
	var rehearse := MoonUI.button("Art swap rehearsal", rehearsal)
	rehearse.name = "PlaytestRehearsal"
	rehearse.custom_minimum_size.y = 56
	chooser.add_child(rehearse)
	chooser.add_child(MoonUI.label("A developer check: every look drawn through a stand-in repaint. Saves nothing.", 17, Color("bfb0cc")))
	var large := MoonUI.button("Large catalogue rehearsal (×10)", large_catalog)
	large.name = "PlaytestLargeCatalog"
	large.custom_minimum_size.y = 56
	chooser.add_child(large)
	var tale := MoonUI.button("Tale rehearsal · Button's table" + (" · continue" if FileAccess.file_exists(TALE) and not tale_finished(TALE) else ""), tale_rehearsal)
	tale.name = "PlaytestTale"
	tale.custom_minimum_size.y = 56
	chooser.add_child(tale)
	chooser.add_child(MoonUI.label("Developer checks. Large catalogue: ten times the Keeper pieces, four times the colours, in memory. Tale: Button's whole tale, treats ready, until finished. Each uses its own copy of the established sanctuary.", 17, Color("bfb0cc")))
	chooser = shown

func choice(text: String, node_name: String, path: String, action: Callable, about: String) -> void:
	var button := MoonUI.button(text + (" · continue" if FileAccess.file_exists(path) else ""), action)
	button.name = node_name
	chooser.add_child(button)
	chooser.add_child(MoonUI.label(about, 17, Color("d8cce4")))

func open_established() -> void:
	if not FileAccess.file_exists(ESTABLISHED):
		var seed := FileAccess.get_file_as_string(SEED)
		if seed.is_empty():
			push_error("Playtest seed is missing")
			return
		var file := FileAccess.open(ESTABLISHED, FileAccess.WRITE)
		file.store_string(seed)
		file.close()
	open(ESTABLISHED)

func open(path: String) -> void:
	print("PLAYTEST_OPEN ", path.get_file())
	for child in get_children(): child.queue_free()
	app = preload("res://scenes/main.tscn").instantiate()
	app.save_path = path
	add_child(app)

# The provisional painted Atelier: the candidate catalogue, for this run only,
# in its own save. Closing the app is the way back, as everywhere here.
func open_painted(path: String, seed_path: String) -> void:
	var candidate: Variant = JSON.parse_string(FileAccess.get_file_as_string(PAINTED_CATALOG))
	if not candidate is Dictionary:
		push_error("The painted Atelier is missing from this build")
		return
	if not seed_path.is_empty() and not FileAccess.file_exists(path):
		var seed := FileAccess.get_file_as_string(seed_path)
		if seed.is_empty():
			push_error("Playtest seed is missing")
			return
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(seed)
		file.close()
	MoonKeeperCatalog.shared = candidate
	open(path)
	# Every screenshot says what it is.
	var mark := CanvasLayer.new()
	mark.name = "TrialArt"
	mark.layer = 100
	add_child(mark)
	var words := MoonUI.label("trial art", 13, Color("e7a3c0aa"))
	words.autowrap_mode = TextServer.AUTOWRAP_OFF
	words.position = Vector2(12, 2)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_child(words)

# Tale check on the phone: the established sanctuary (all eight friends, so
# every cameo shows), copied afresh into its own save, with Button's tale
# not yet begun and at least one of each treat ready, so the whole tale can
# be read and any treat shared without Craft. An unfinished rehearsal continues where it was left (to check restoration
# after closing the app); a finished one begins again.
func tale_rehearsal() -> void:
	print("PLAYTEST_TALE")
	if FileAccess.file_exists(TALE) and not tale_finished(TALE):
		open(TALE)
		return
	var seed := FileAccess.get_file_as_string(SEED)
	if seed.is_empty():
		push_error("Playtest seed is missing")
		return
	var file := FileAccess.open(TALE, FileAccess.WRITE)
	file.store_string(seed)
	file.close()
	open(TALE)
	for frame in 3:
		await get_tree().process_frame
	ready_tale(app.state)
	app.store.save(app.state)
	app.show_page("Journal", true)

static func ready_tale(state: MoonState) -> void:
	for id in ["clover_biscuit", "dreamcap_tea", "ember_truffle", "midnight_macaron"]:
		state.value.offerings[id] = maxi(1, int(state.value.offerings.get(id, 0)))
	if state.value.has("tales"):
		for part in ["active", "done"]: state.value.tales.get(part, {}).erase("button_table")

static func tale_finished(path: String) -> bool:
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not saved is Dictionary: return true
	return saved.get("tales", {}).get("done", {}).has("button_table")

# Scale measurement on the phone (M4): the established sanctuary, copied
# afresh into its own save, with an in-memory catalogue of ten copies of
# every Keeper piece (shipped layer files reused) and four of every colour.
# Content files are untouched; close the app to return to the shipped one.
func large_catalog() -> void:
	print("PLAYTEST_LARGE_CATALOG")
	var seed := FileAccess.get_file_as_string(SEED)
	if seed.is_empty():
		push_error("Playtest seed is missing")
		return
	MoonKeeperCatalog.shared = synthetic_catalog(10, 4)
	var file := FileAccess.open(LARGE, FileAccess.WRITE)
	file.store_string(seed)
	file.close()
	open(LARGE)

# The same fixture as tests/large_catalog_fixture.gd (only this entry script
# is staged into the playtest build); playtest_entry_test keeps them equal.
static func synthetic_catalog(factor: int, palette_factor: int) -> Dictionary:
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits.json"))
	var result: Dictionary = source.duplicate(true)
	for copy in range(1, factor):
		for part in source.parts:
			var twin: Dictionary = part.duplicate(true)
			twin.id = "%s_x%02d" % [part.id, copy]
			twin.name = "%s %d" % [part.name, copy + 1]
			twin.starter = true
			twin.entitlement = ""
			result.parts.append(twin)
	for copy in range(1, palette_factor):
		for key in source.palettes.keys():
			if key.ends_with("_skin"): continue
			var rgba: Array = source.palettes[key].duplicate()
			for i in 3: rgba[i] = clampf(rgba[i] * (1.0 - 0.04 * copy), 0.0, 1.0)
			result.palettes["%s_x%02d" % [key, copy]] = rgba
	return result

# The art integration rehearsal on the phone's own renderer: every wardrobe
# look, in unusual colours, through a stand-in repaint that keeps every ID
# and re-orders each piece's layers, then the two error cases. Reads
# shipped content only and writes nothing.
func rehearsal() -> void:
	print("PLAYTEST_REHEARSAL")
	for child in get_children(): child.queue_free()
	var backdrop := ColorRect.new()
	backdrop.color = MoonUI.INK
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var scroll := ScrollContainer.new()
	scroll.name = "RehearsalScroll"
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right"]: margin.add_theme_constant_override("margin_" + side, 24)
	margin.add_theme_constant_override("margin_top", 60)
	margin.add_theme_constant_override("margin_bottom", 60)
	scroll.add_child(margin)
	var column := VBoxContainer.new()
	column.name = "Rehearsal"
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)
	column.add_child(MoonUI.label("Art swap rehearsal", 30, MoonUI.GOLD))
	var back := MoonUI.button("Back to the chooser", get_tree().reload_current_scene)
	back.custom_minimum_size.y = 56
	column.add_child(back)
	var live: Dictionary = MoonKeeperCatalog.shared_data().duplicate(true)
	var painted: Dictionary = live.duplicate(true)
	for part in painted.parts: part.layers.reverse()
	var gaps := MoonKeeperPackCheck.new().check_replacement(live, painted)
	var verdict := MoonUI.label("Replacement check: " + ("no gaps." if gaps.is_empty() else "; ".join(gaps)), 18, Color("b9cbb9") if gaps.is_empty() else Color("e7a3c0"))
	verdict.name = "RehearsalVerdict"
	column.add_child(verdict)
	dye_masks(column)
	makeup(column)
	column.add_child(MoonUI.label("Each look below is drawn through the stand-in, in colours nobody would choose, so a piece that loses its colour or order shows at once.", 17, Color("d8cce4")))
	var grid := GridContainer.new()
	grid.name = "RehearsalLooks"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	column.add_child(grid)
	var wardrobe := MoonWardrobe.new(MoonState.new(), MoonCatalog.new())
	var registry := MoonKeeperCatalog.new()
	registry.data = painted
	for item in wardrobe.data.looks:
		var recipe: Dictionary = wardrobe.apply(registry.default_appearance(), item)
		for channel in wardrobe.data.outfit_channels: recipe.colors[channel] = [0.14, 0.72, 0.58, 1.0] if channel.ends_with("primary") else [0.85, 0.32, 0.5, 1.0]
		sample(grid, str(item.name), painted, recipe)
	column.add_child(MoonUI.label("How errors look", 24, MoonUI.GOLD))
	var errors := GridContainer.new()
	errors.name = "RehearsalErrors"
	errors.columns = 2
	column.add_child(errors)
	var broken: Dictionary = registry.default_appearance()
	broken.parts["clothing"] = "no_such_piece"
	sample(errors, "Undrawable recipe: the default Keeper", painted, broken)
	var missing: Dictionary = painted.duplicate(true)
	var piece: Dictionary = missing.parts.filter(func(part: Dictionary) -> bool: return part.slot == "clothing")[0]
	piece.layers[0].art = "res://assets/keepers/missing-in-rehearsal.png"
	var wearing: Dictionary = registry.default_appearance()
	wearing.parts["clothing"] = piece.id
	sample(errors, "Missing file: the emblem shows", missing, wearing)

# Hairstyle dye masks on this phone's GPU. A generated in-memory mask (three
# bands: weight 0, 0.5, 1) on every hair-pattern layer; primary pure red,
# secondary pure blue. Left hair red, middle an even purple, right blue means
# the weights arrive as numbers. A sRGB conversion would make the middle red.
func dye_masks(column: VBoxContainer) -> void:
	column.add_child(MoonUI.label("Dye masks", 24, MoonUI.GOLD))
	var bands := Image.create(96, 120, false, Image.FORMAT_RGBA8)
	bands.fill_rect(Rect2i(0, 0, 32, 120), Color8(0, 0, 0))
	bands.fill_rect(Rect2i(32, 0, 32, 120), Color8(128, 128, 128))
	bands.fill_rect(Rect2i(64, 0, 32, 120), Color8(255, 255, 255))
	var mask := ImageTexture.create_from_image(bands)
	var masked: Dictionary = MoonKeeperCatalog.shared_data().duplicate(true)
	for part in masked.parts:
		for layer in part.layers:
			if layer.hair_pattern: layer["dye_masks"] = {"split": "res://rehearsal/bands.png"}
	# The painted hair brings masks of its own (live since Dec 24): the unmasked
	# sample has them taken away, so it still shows what no mask does.
	var plain: Dictionary = MoonKeeperCatalog.shared_data().duplicate(true)
	for part in plain.parts:
		for layer in part.layers: layer.erase("dye_masks")
	var grid := GridContainer.new()
	grid.name = "RehearsalDye"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	column.add_child(grid)
	var registry := MoonKeeperCatalog.new()
	for entry in [["Mask · split", masked, "split"], ["No mask · split", plain, "split"], ["Solid", masked, "solid"]]:
		var recipe: Dictionary = registry.default_appearance()
		recipe.hair_pattern = entry[2]
		recipe.colors.hair_primary = [1.0, 0.0, 0.0, 1.0]
		recipe.colors.hair_secondary = [0.0, 0.0, 1.0, 1.0]
		sample(grid, entry[0], entry[1], recipe, func(_path: String) -> Texture2D: return mask)
	column.add_child(MoonUI.label("Left of each hair red, right blue; with a mask the middle is an even purple.", 16, Color("d8cce4")))

# Synthetic makeup for rehearsing the cosmetics contract before any painted
# makeup is approved: mid-grey shapes (ramp: mid-grey = the chosen colour) at
# the bust's eye, cheek and mouth anchors. Liner fits only soft and almond
# eyes; lipstick has masks for the smile and calm mouths only. Tests share it.
static func synthetic_makeup(catalog: Dictionary) -> Dictionary:
	var result := catalog.duplicate(true)
	result["cosmetics"] = {
		"shadow": {"name": "Eyeshadow", "order": 68, "default_color": [0.55, 0.42, 0.7, 1.0], "styles": [{"id": "soft_wash", "name": "Soft wash", "art": "synthetic://shadow"}]},
		"blush": {"name": "Blush", "order": 63, "default_color": [0.86, 0.45, 0.5, 1.0], "styles": [{"id": "rosy", "name": "Rosy", "art": "synthetic://blush"}]},
		"liner": {"name": "Liner", "order": 72.5, "default_color": [0.12, 0.1, 0.16, 1.0], "styles": [{"id": "wing", "name": "Wing", "art": "synthetic://liner", "eyes": ["eyes_soft", "eyes_almond"]}]},
		"lashes": {"name": "Lashes", "order": 73, "default_color": [0.1, 0.08, 0.12, 1.0], "styles": [{"id": "flutter", "name": "Flutter", "art": "synthetic://lashes"}]},
		"lipstick": {"name": "Lipstick", "order": 84.5, "default_color": [0.62, 0.16, 0.3, 1.0], "styles": [{"id": "satin", "name": "Satin", "masks": {"mouth_smile": "synthetic://lips", "mouth_calm": "synthetic://lips"}}]},
	}
	return result

static func synthetic_makeup_image(path: String) -> Image:
	var image := Image.create_empty(512, 640, false, Image.FORMAT_RGBA8)
	var spots: Array = {"synthetic://shadow": [[211, 261, 26, 8], [301, 261, 26, 8]], "synthetic://blush": [[195, 326, 22, 13], [317, 326, 22, 13]],
		"synthetic://liner": [[211, 279, 24, 2], [301, 279, 24, 2]], "synthetic://lashes": [[211, 267, 24, 2], [301, 267, 24, 2]], "synthetic://lips": [[256, 361, 18, 6]]}.get(path, [])
	for spot in spots:
		for y in range(spot[1] - spot[3], spot[1] + spot[3] + 1):
			for x in range(spot[0] - spot[2], spot[0] + spot[2] + 1):
				var d := pow((x - spot[0]) / float(spot[2]), 2) + pow((y - spot[1]) / float(spot[3]), 2)
				if d <= 1.0: image.set_pixel(x, y, Color8(128, 128, 128, int(255 * clampf((1.0 - d) * 2.0, 0.0, 1.0))))
	return image

static func synthetic_makeup_texture(path: String) -> Texture2D:
	return ImageTexture.create_from_image(synthetic_makeup_image(path))

# Makeup on this phone's GPU, through synthetic stand-ins (no painted makeup
# is approved yet): each kind tinted and faded at runtime from one source.
func makeup(column: VBoxContainer) -> void:
	column.add_child(MoonUI.label("Makeup", 24, MoonUI.GOLD))
	MoonKeeperPortrait.synthetic_textures = synthetic_makeup_texture
	var data := synthetic_makeup(MoonKeeperCatalog.shared_data())
	var grid := GridContainer.new()
	grid.name = "RehearsalMakeup"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	column.add_child(grid)
	var registry := MoonKeeperCatalog.new()
	registry.data = data
	var colours := {"shadow": [0.1, 0.75, 0.9, 1.0], "blush": [1.0, 0.2, 0.5, 1.0], "liner": [0.05, 0.05, 0.05, 1.0], "lashes": [0.9, 0.85, 0.1, 1.0], "lipstick": [0.85, 0.0, 0.1, 1.0]}
	var styles := {"shadow": "soft_wash", "blush": "rosy", "liner": "wing", "lashes": "flutter", "lipstick": "satin"}
	for entry in [["None (the legacy face)", 0.0, "eyes_soft", "mouth_smile"], ["All five · full", 1.0, "eyes_soft", "mouth_smile"], ["All five · light", 0.35, "eyes_soft", "mouth_smile"], ["Round eyes, fangs: no liner, no lipstick", 1.0, "eyes_round", "mouth_fangs"]]:
		var recipe: Dictionary = registry.default_appearance()
		recipe.parts.eyes = entry[2]
		recipe.parts.mouth = entry[3]
		if entry[1] > 0.0:
			recipe["cosmetics"] = {}
			for kind in styles: recipe.cosmetics[kind] = {"style": styles[kind], "color": colours[kind], "amount": entry[1]}
		sample(grid, entry[0], data, recipe)
	column.add_child(MoonUI.label("Full: cyan lids, pink cheeks, black liner, yellow lashes, red lips. Light is the same, fainter. The last keeps shadow, blush and lashes only.", 16, Color("d8cce4")))

func sample(grid: GridContainer, title: String, data: Dictionary, recipe: Dictionary, masks: Callable = Callable()) -> void:
	var cell := VBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(cell)
	var view := MoonKeeperPortrait.new()
	view.registry.data = data
	if masks.is_valid(): view.mask_source = masks
	view.custom_minimum_size = Vector2(0, 280)
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.add_child(view)
	view.set_appearance(recipe)
	cell.add_child(MoonUI.label(title, 16, Color("d8cce4")))

# Only ever this package's own playtest files. The first tap only asks; a
# second tap on the same button erases that one sanctuary.
func restart(path: String, button: Button) -> void:
	assert(path in [FRESH, ESTABLISHED, PAINTED, PAINTED_NEW])
	if not button.get_meta("armed", false):
		button.set_meta("armed", true)
		button.text = "Tap again to erase it"
		return
	var removed := clear_profile(path.get_file(), "user://")
	print("PLAYTEST_RESTART ", path.get_file(), " ", removed.size())
	if is_inside_tree() and get_tree().current_scene != null:
		# Once the tap is over: the button being pressed goes with the scene.
		get_tree().reload_current_scene.call_deferred()

# Removes one profile's save and its sidecars (.bak, .tmp, .vN-original,
# .damaged-*), which all start with "<file>."; nothing else in the folder.
static func clear_profile(file: String, folder_path: String) -> PackedStringArray:
	var removed := PackedStringArray()
	var folder := DirAccess.open(folder_path)
	if folder == null: return removed
	for name in folder.get_files():
		if name == file or name.begins_with(file + "."):
			if folder.remove(name) == OK: removed.append(name)
	return removed
