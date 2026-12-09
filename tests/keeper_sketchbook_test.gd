extends SceneTree

# Saved Keeper portraits: schema v3 migration from genuine v1/v2 sources,
# independent records, drafts, earned reusable cosmetic, framed display and
# the connected editor/Sketchbook UI. Host evidence only: no phone, art or
# enjoyment acceptance is implied.

class FailingStore extends MoonSaveStore:
	func save(_state: MoonState) -> bool:
		return false

var checks := 0
var failures := 0
var app: Control

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func frame() -> void:
	await process_frame
	await process_frame

func capture(label: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.tools/keeper-" + label + ".png")

func clean(path: String) -> void:
	for suffix in ["", ".bak", ".tmp", ".v1-original", ".v2-original", ".atelier-draft", ".atelier-draft.tmp", ".keeper-draft", ".keeper-draft.tmp"]:
		DirAccess.remove_absolute(path + suffix)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	domain_checks()
	migration_checks()
	await ui_checks()
	print("KEEPER SKETCHBOOK: %d checks; %d failures; host evidence only, no phone/art acceptance" % [checks, failures])
	quit(1 if failures else 0)

func domain_checks() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-keeper-domain.json"
	clean(path)
	var original := FileAccess.get_file_as_string("res://tests/fixtures/android_complete_v1.json")
	FileAccess.open(path, FileAccess.WRITE).store_string(original)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	var domain := MoonAtelier.new(state, store)
	var keepers := domain.keepers
	check(state.value.version == MoonState.VERSION and state.value.atelier.keeper_designs.is_empty() and state.value.atelier.portrait_displays.is_empty(), "Complete v1 gains an empty Keeper library and no frames")
	var looks: Array = keepers.data.review_looks
	var a_look: Dictionary = looks[0].appearance
	var b_look: Dictionary = looks[2].appearance
	var a := domain.save_keeper("", "Ink ☾", "Likes rain.\nPaints at night.", a_look)
	check(a.ok and FileAccess.get_file_as_string(path + ".v1-original") == original, "First Keeper commit retains exact v1 source bytes")
	var b := domain.save_keeper("", "Hearth", "", b_look)
	check(b.ok and a.id != b.id and state.value.atelier.keeper_designs.size() == 2, "Two independent Keeper instances")
	check(state.value.atelier.designs.is_empty(), "Keepers never enter the animal design library")
	var copy := domain.keeper(a.id)
	copy.appearance.colors.hair_primary = [1.0, 0.0, 0.0, 1.0]
	copy.notes = "changed"
	check(domain.keeper(a.id).notes == "Likes rain.\nPaints at night." and domain.keeper(a.id).appearance == a_look, "Returned records are deep copies")
	var dup := domain.duplicate_keeper(a.id)
	check(dup.ok and domain.keeper(dup.id).name == "Ink ☾ (copy)" and domain.keeper(dup.id).notes == domain.keeper(a.id).notes, "Duplicate copies name, notes and appearance")
	var edited: Dictionary = domain.keeper(dup.id).appearance
	edited.hair_pattern = "solid"
	check(domain.save_keeper(dup.id, "Ink twin", "", edited, 1).ok and domain.keeper(a.id).appearance.hair_pattern == a_look.hair_pattern, "Editing a duplicate leaves the original untouched")
	var before := state.value.duplicate(true)
	check(not domain.save_keeper(dup.id, "Stale", "", a_look, 1).ok and state.value == before, "Stale revision is refused without overwriting")
	check(not domain.save_keeper("", "x".repeat(41), "", a_look).ok and state.value == before, "Overlong name refused")
	check(not domain.save_keeper("", "Two\nlines", "", a_look).ok and state.value == before, "Multi-line name refused")
	check(not domain.save_keeper("", "Long notes", "n".repeat(281), a_look).ok and state.value == before, "Overlong notes refused")
	check(not domain.save_keeper("", "Many lines", "\n".repeat(12), a_look).ok and state.value == before, "Too many note lines refused")
	check(not domain.save_keeper("ffffffffffffffffffffffffffffffff", "Ghost", "", a_look).ok and state.value == before, "Unknown Keeper ID refused")
	# Earned reusable cosmetic: shared moon_pendant entitlement.
	var keepsake: Dictionary = a_look.duplicate(true)
	keepsake.parts.necklace = "keeper_keepsake"
	check(not domain.save_keeper(a.id, "Ink ☾", "", keepsake).ok and state.value == before, "Locked keepsake can be previewed but not saved")
	state.value.inventory["botanical_2"] = 1
	state.value.inventory["mineral_2"] = 1
	check(domain.craft("moon_pendant").ok and state.value.inventory.botanical_2 == 0 and state.value.inventory.mineral_2 == 0, "Existing pantry crafting earns the keepsake once")
	var spent: Dictionary = state.value.inventory.duplicate(true)
	var dust: int = int(state.value.dust)
	for id in [a.id, b.id]:
		var look: Dictionary = domain.keeper(id).appearance
		look.parts.necklace = "keeper_keepsake"
		check(domain.save_keeper(id, domain.keeper(id).name, domain.keeper(id).notes, look).ok, "Earned keepsake equips on another Keeper")
	check(state.value.inventory == spent and int(state.value.dust) == dust, "Equipping the earned keepsake costs nothing")
	var animal: Dictionary = domain.registry.default_appearance()
	animal.parts.neck = "moon_pendant"
	check(domain.save_design("", "Pendant bun", animal).ok, "The same entitlement still dresses familiars")
	# Framed display and safe deletion.
	check(not domain.hang_portrait(a.id, "nowhere").ok, "Unknown frame refused")
	check(domain.hang_portrait(a.id, "burrow_portrait").ok and state.value.atelier.portrait_displays.burrow_portrait == a.id, "Keeper hangs in the sanctuary frame")
	check(state.value.placements == JSON.parse_string(original).placements, "Hanging a portrait leaves decor placements untouched")
	var failing := MoonAtelier.new(state, FailingStore.new(catalog, path))
	before = state.value.duplicate(true)
	check(not failing.delete_keeper(a.id).ok and state.value == before, "Failed delete keeps Keeper and frame")
	check(not failing.save_keeper(a.id, "Lost", "", a_look).ok and state.value == before, "Failed edit keeps committed Keeper")
	check(not failing.hang_portrait("", "burrow_portrait").ok and state.value == before, "Failed take-down keeps frame")
	var linked: Dictionary = domain.keeper(a.id).appearance
	linked.parts.background = "back_moss"
	check(domain.save_keeper(a.id, "Ink ☾", "", linked).ok and state.value.atelier.portrait_displays.burrow_portrait == a.id, "Committed edit keeps the frame linked to the same Keeper")
	check(domain.delete_keeper(a.id).ok and state.value.atelier.portrait_displays.is_empty() and domain.keeper(b.id).appearance.parts.necklace == "keeper_keepsake", "Delete empties only its frame; ownership and others stay")
	check("moon_pendant" in state.value.atelier.unlocked, "Deleting a Keeper never revokes ownership")
	# Validators.
	check(store.valid(state.value), "Committed v3 state validates")
	var bad := state.value.duplicate(true)
	bad.atelier.portrait_displays.burrow_portrait = "0123456789abcdef0123456789abcdef"
	check(not store.valid(bad), "Dangling portrait display rejected")
	bad = state.value.duplicate(true)
	bad.atelier.portrait_displays.attic = b.id
	check(not store.valid(bad), "Unknown frame rejected")
	bad = state.value.duplicate(true)
	bad.atelier.keeper_designs.append(bad.atelier.keeper_designs[0].duplicate(true))
	check(not store.valid(bad), "Duplicate Keeper instance rejected")
	bad = state.value.duplicate(true)
	bad.atelier.keeper_designs[0].notes = null
	check(not store.valid(bad), "Missing notes field rejected")
	bad = state.value.duplicate(true)
	bad.atelier.unlocked = []
	bad.atelier.designs = []
	check(not store.valid(bad), "Unowned Keeper keepsake rejected")
	for key in ["keeper_designs", "portrait_displays"]:
		bad = state.value.duplicate(true)
		bad.atelier.erase(key)
		check(not store.valid(bad), "Missing v3 section rejected: " + key)
	check(FileAccess.get_file_as_string(path + ".v1-original") == original, "Exact v1 backup survives many v3 writes")
	check(store.load_state().value == JSON.parse_string(JSON.stringify(state.value)), "Keepers, notes and frames survive reload")
	# Drafts keep separate profiles and files.
	var keeper_draft := MoonAtelierDraft.new(domain, path + ".keeper-draft", "keeper")
	keeper_draft.open(b.id)
	keeper_draft.value.notes = "draft note"
	check(keeper_draft.flush() and keeper_draft.dirty(), "Keeper draft writes its own file")
	var animal_reader := MoonAtelierDraft.new(domain, path + ".keeper-draft")
	check(not animal_reader.recover(), "An animal draft reader refuses a Keeper draft")
	var keeper_reader := MoonAtelierDraft.new(domain, path + ".keeper-draft", "keeper")
	check(keeper_reader.recover() and keeper_reader.value.notes == "draft note" and keeper_reader.value.id == b.id, "Keeper draft recovers notes and identity")
	var future: Dictionary = JSON.parse_string(JSON.stringify(state.value))
	future.version = MoonState.VERSION + 1
	FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(future))
	var future_store := MoonSaveStore.new(catalog, path)
	future_store.load_state()
	check(not future_store.writable, "A newer schema is protected rather than downgraded")
	clean(path)

func migration_checks() -> void:
	var catalog := MoonCatalog.new()
	var text := FileAccess.get_file_as_string("res://tests/fixtures/native_animal_atelier_v2.json")
	var source: Dictionary = JSON.parse_string(text)
	var path := "user://test-keeper-v2.json"
	clean(path)
	FileAccess.open(path, FileAccess.WRITE).store_string(text)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	check(store.writable and state.value.version == MoonState.VERSION, "Actual native v2 loads into v3")
	check(FileAccess.get_file_as_string(path) == text, "Loading v2 does not rewrite it")
	check(state.value.atelier.designs == source.atelier.designs and state.value.atelier.displays == source.atelier.displays, "Animal designs and guest links survive unchanged")
	var domain := MoonAtelier.new(state, store)
	check(domain.save_keeper("", "First Keeper", "", domain.keepers.default_appearance()).ok, "First Keeper commits on a migrated v2 save")
	check(FileAccess.get_file_as_string(path + ".v2-original") == text and not FileAccess.file_exists(path + ".v1-original"), "Exact immutable .v2-original, no invented v1 backup")
	check(FileAccess.get_file_as_string(path + ".bak") == text, "Rolling backup holds the previous v2 bytes")
	var reloaded := MoonSaveStore.new(catalog, path).load_state()
	check(reloaded.value.atelier.keeper_designs.size() == 1 and reloaded.value.atelier.designs.size() == source.atelier.designs.size(), "Both libraries reload independently")
	# A conflicting existing .v2-original must fail closed.
	clean(path)
	FileAccess.open(path, FileAccess.WRITE).store_string(text)
	FileAccess.open(path + ".v2-original", FileAccess.WRITE).store_string("different bytes")
	var blocked_store := MoonSaveStore.new(catalog, path)
	var blocked := blocked_store.load_state()
	var before := blocked.value.duplicate(true)
	check(not MoonAtelier.new(blocked, blocked_store).save_keeper("", "No loss", "", MoonKeeperCatalog.new().default_appearance()).ok and FileAccess.get_file_as_string(path) == text and blocked.value == before, "Conflicting v2 backup fails closed")
	clean(path)

func ui_checks() -> void:
	root.size = Vector2i(540, 960)
	var path := "user://test-keeper-ui.json"
	clean(path)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	root.add_child(app)
	app.close_overlay()
	await frame()
	app.show_page("Atelier")
	await frame()
	check(app.find_child("CreateKeeper", true, false) != null and app.find_child("OpenFamiliarDesigns", true, false) != null, "Atelier opens on the Keeper sketchbook with familiar designs beside it")
	await capture("empty-sketchbook")
	var view: MoonKeeperView = app.atelier_view.keeper_view
	app.find_child("CreateKeeper", true, false).pressed.emit()
	await frame()
	check(app.find_child("KeeperPreview", true, false) != null and app.action_bar.find_child("KeeperPreview", true, false) != null, "Editor pins the live preview while options scroll")
	var original: Dictionary = app.state.value.duplicate(true)
	view.draft.value.name = "Moth"
	view.choose_part("rear_hair", "rear_curls")
	view.choose_part("fringe", "")
	view.category("Colors")
	await frame()
	view.choose_pattern("streaks")
	view.choose_color("hair_secondary", app.atelier.keepers.data.palettes.teal)
	view.choose_channel("eye_left")
	await frame()
	view.choose_color("eye_left", app.atelier.keepers.data.palettes.cobalt)
	await frame()
	check(app.find_child("KeeperMatchEyes", true, false) != null, "Eye colors can differ or be matched")
	await capture("editor-colors")
	check(view.draft.dirty() and app.state.value == original, "Live preview leaves the committed world unchanged")
	check(FileAccess.file_exists(view.draft.path) and not FileAccess.file_exists(app.atelier_view.draft.path), "Keeper recovery draft is separate from the animal draft")
	view.category("Extras")
	await frame()
	await capture("editor-extras")
	check(app.find_child("KeeperPart_keeper_keepsake", true, false) != null, "Locked keepsake is listed for free preview")
	view.choose_part("necklace", "keeper_keepsake")
	await frame()
	check(app.find_child("SaveKeeper", true, false).disabled and app.find_child("AtelierProjects", true, false) != null, "Locked preview cannot save and shows how to earn it")
	await capture("editor-locked")
	view.undo()
	await frame()
	check(not view.draft.value.appearance.parts.has("necklace") and view.draft.value.name == "Moth", "Undo restores appearance and keeps the typed name")
	view.category("Name")
	await frame()
	check(app.find_child("KeeperName", true, false) != null, "Name and notes share the Name tab")
	var notes: TextEdit = app.find_child("KeeperNotes", true, false)
	notes.text = "Collects moth wings."
	notes.text_changed.emit()
	notes.text = "x".repeat(400)
	notes.text_changed.emit()
	check(view.draft.value.notes == "Collects moth wings." and notes.text == "Collects moth wings.", "Notes over the limit are refused, not truncated")
	app.show_page("Home")
	check(app.page == "Atelier" and is_instance_valid(app.overlay) and app.find_child("SaveKeeperAndLeave", true, false) != null, "Leaving a dirty Keeper offers save, discard or keep editing")
	app.close_overlay()
	var before_surprise: Dictionary = view.draft.value.appearance.duplicate(true)
	var surprise_ok := true
	for i in 20:
		view.surprise()
		var look: Dictionary = view.draft.value.appearance
		if not app.atelier.keeper_owned(look) or not app.atelier.keepers.valid_appearance(look, []):
			surprise_ok = false
	await frame()
	check(surprise_ok and app.find_child("KeeperSurprise", true, false) != null, "Surprise me only produces valid looks from owned pieces")
	check(app.state.value == original, "Surprise me never touches the committed world")
	for i in 20: view.undo()
	check(view.draft.value.appearance == before_surprise, "Surprise looks undo back to the previous design")
	var recovered := MoonAtelierDraft.new(app.atelier, view.draft.path, "keeper")
	check(recovered.recover() and recovered.value.notes == "Collects moth wings." and recovered.value.appearance.parts.rear_hair == "rear_curls", "Interrupted Keeper draft recovers")
	view.save()
	await frame()
	var records: Array = app.state.value.atelier.keeper_designs
	check(records.size() == 1 and records[0].name == "Moth" and records[0].appearance.hair_pattern == "streaks" and not FileAccess.file_exists(view.draft.path), "Save commits the Keeper and clears recovery")
	var first: String = records[0].id
	view.open_keeper("")
	view.choose_part("clothing", "celestial_drape")
	view.choose_part("head_feature", "little_horns")
	view.draft.value.name = "Vesper"
	view.save()
	await frame()
	check(app.state.value.atelier.keeper_designs.size() == 2 and app.atelier.keeper(first).appearance.parts.clothing != "celestial_drape", "A second Keeper is independent")
	view.duplicate_keeper(first)
	await frame()
	check(app.state.value.atelier.keeper_designs.size() == 3 and app.find_child("KeeperThumb_" + first, true, false) != null, "Duplicate appears in the sketchbook with thumbnails")
	await capture("sketchbook")
	var cancel_from: Dictionary = app.atelier.keeper(first)
	view.open_keeper(first)
	view.choose_part("mouth", "mouth_fangs")
	view.leave("Atelier")
	await frame()
	check(app.atelier.keeper(first) == cancel_from, "Cancel discards edits without touching the saved Keeper")
	view.hang(first)
	await frame()
	check(app.page == "Home" and app.find_child("PortraitFrame_burrow_portrait", true, false) != null, "Hung portrait appears framed in the sanctuary")
	check(app.state.value.familiars.is_empty() and app.state.value.atelier.displays.is_empty(), "A framed Keeper grants no familiar and links no guest spot")
	await capture("room-portrait")
	app.find_child("PortraitFrame_burrow_portrait", true, false).pressed.emit()
	await frame()
	check(is_instance_valid(app.overlay) and app.find_child("PortraitVisitImage", true, false) != null, "Tapping the frame shows the portrait up close")
	app.close_overlay()
	view.open_keeper(first)
	view.choose_part("background", "back_prism")
	view.save("Home")
	await frame()
	var framed: MoonKeeperPortrait = app.find_child("PortraitFrame_burrow_portrait", true, false).get_child(0)
	check(framed.appearance.parts.background == "back_prism", "Committed edits update the hung portrait")
	app.show_page("Atelier")
	view.confirm_delete(first)
	await frame()
	check(is_instance_valid(app.overlay) and app.state.value.atelier.keeper_designs.size() == 3, "Delete asks for confirmation first")
	app.find_child("ConfirmDeleteKeeper", true, false).pressed.emit()
	await frame()
	check(app.state.value.atelier.keeper_designs.size() == 2 and app.state.value.atelier.portrait_displays.is_empty(), "Confirmed delete removes the Keeper and empties its frame")
	app.find_child("OpenFamiliarDesigns", true, false).pressed.emit()
	await frame()
	check(app.find_child("CreateCharacter", true, false) != null and app.find_child("BackToSketchbook", true, false) != null, "Familiar designs remain a complete companion section")
	view.open_keeper("")
	view.choose_part("eyes", "eyes_round")
	view.flush()
	var saved: Dictionary = app.state.value.duplicate(true)
	app.audio.stop_all()
	await create_timer(0.15).timeout
	app.queue_free()
	await frame()
	# Restart: a new app instance on the same files.
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	root.add_child(app)
	await frame()
	check(JSON.stringify(app.state.value) == JSON.stringify(JSON.parse_string(JSON.stringify(saved))), "Restart restores Keepers, notes and ownership")
	app.close_overlay()
	app.show_page("Atelier")
	await frame()
	check(app.find_child("ResumeKeeperSketch", true, false) != null, "Restart offers the unfinished Keeper sketch")
	check(app.find_child("RecoveredKeeperPicture", true, false) is MoonKeeperPortrait, "The offer shows the unfinished sketch itself")
	app.find_child("ResumeKeeperSketch", true, false).pressed.emit()
	await frame()
	check(app.atelier_view.keeper_view.editing() and app.atelier_view.keeper_view.draft.value.appearance.parts.eyes == "eyes_round", "Resumed sketch keeps its unsaved choices")
	check(app.store.valid(app.store.read_file(path)), "Connected Keeper actions persist a valid save")
	app.atelier_view.keeper_view.leave("Home")
	app.audio.stop_all()
	await create_timer(0.15).timeout
	app.queue_free()
	await frame()
	clean(path)
