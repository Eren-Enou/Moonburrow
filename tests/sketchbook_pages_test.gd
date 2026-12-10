extends SceneTree

# Pages, ideas, a Keeper's other looks, and rooms kept with their portraits:
# saved, loaded, refused and cleaned up after, through the real interface.

const SAVE := "user://sketchbook-pages.json"
var checks := 0
var failures := 0
var app: Control

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func press(node_name: String) -> void:
	var node := app.find_child(node_name, true, false) as BaseButton
	check(node != null and not node.disabled, "Can press " + node_name)
	if node != null: node.pressed.emit()
	await settle()

func type_name(text: String) -> void:
	var field := app.find_child("AskNameField", true, false) as LineEdit
	check(field != null, "A name is asked for")
	if field == null: return
	field.text = text
	await press("AskNameSave")

func start() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()

func stop() -> void:
	app.audio.stop_all()
	app.queue_free()
	await settle()

func saved() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(SAVE))

func run() -> void:
	root.size = Vector2i(540, 1200)
	clean()
	await start()
	var book: MoonSketchbook = app.sketchbook
	check(book.validate(app.catalog, app.wandering).is_empty(), "The ideas are sound: " + str(book.validate(app.catalog, app.wandering)))
	app.state.value.tutorial = 6
	# A save from before any of this is untouched by it.
	check(app.store.save(app.state) and not saved().atelier.has("keeper_pages") and not saved().atelier.has("keeper_looks"), "Nothing is written until it is used")
	var looks: Array = app.atelier.keepers.data.review_looks
	var first: String = app.atelier.save_keeper("", "Ash", "", looks[0].appearance).id
	var second: String = app.atelier.save_keeper("", "Birch", "", looks[1].appearance).id

	# --- Ideas only speak of what is known ---
	var early: Array = book.data.prompts.filter(book.suits_now)
	check(early.size() >= 9 and not early.any(func(item: Dictionary) -> bool: return item.get("about", {}).has("familiar")), "No friend is given away before they arrive")
	app.state.value.familiars = ["button", "hex"]
	check(book.data.prompts.filter(book.suits_now).any(func(item: Dictionary) -> bool: return item.id == "after_hex") and not book.data.prompts.filter(book.suits_now).any(func(item: Dictionary) -> bool: return item.id == "after_nyx"), "Friends who live here have one")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var seen := {}
	for turn in 4:
		var three := book.ideas(3, rng)
		check(three.size() == 3 and three[0].kind != three[1].kind and three[1].kind != three[2].kind, "Three different kinds of idea")
		for item in three: seen[item.id] = true
	check(seen.size() == 12, "Others are others: %d" % seen.size())

	# --- A page from an idea, through the interface ---
	app.show_page("Atelier")
	await settle()
	await press("SketchbookPages")
	await press("FindIdea")
	var idea := app.find_children("BeginIdea_*", "", true, false)
	check(idea.size() == 3, "Three ideas are offered")
	var idea_id := str(idea[0].name).trim_prefix("BeginIdea_")
	await press(str(idea[0].name))
	check(app.find_child("SketchbookPage", true, false) != null and app.find_child("PageIdea", true, false) != null, "The page opens on its idea")
	check(book.page(0).prompt == idea_id and book.page(0).name == MoonSketchbook.prompt(idea_id).name, "It takes its heading from the idea")
	await press("PageChoose")
	await press("PageChoice_" + first)
	await press("PageChoice_" + second)
	check(book.page(0).keepers == [first, second], "Both are on it")
	await press("PageChoice_" + first)
	check(book.page(0).keepers == [second], "And one steps off")
	await press("DialogAction")
	await settle(8)
	check(app.find_child("PageFace_" + second, true, false) != null, "The page shows them")
	await press("PageKeeper_" + second)
	check(app.find_child("KeeperViewer", true, false) != null, "A tap opens them")
	await press("DialogAction")
	check(app.find_child("SketchbookPage", true, false) != null, "And back is the page")
	# Finished when the player says so; undone as easily; nothing given.
	var before: Dictionary = app.state.value.duplicate(true)
	await press("PageFinish")
	check(book.page(0).finished, "Finished, by their own word")
	before.atelier.keeper_pages[0].finished = true
	check(JSON.stringify(before) == JSON.stringify(app.state.value), "Finishing gives nothing and changes nothing else")
	await press("PageFinish")
	check(not book.page(0).finished, "And open again")
	await press("PageRename")
	await type_name("  Birch and friends ")
	check(book.page(0).name == "Birch and friends", "A heading of their own")

	# --- Someone drawn for the page joins it ---
	await press("PageDraw")
	check(app.atelier_view.keeper_view.editing(), "The editor opens")
	app.atelier_view.keeper_view.draft.value.name = "Cedar"
	app.atelier_view.keeper_view.save()
	await settle()
	var third: String = app.state.value.atelier.keeper_designs.back().id
	check(third in book.page(0).keepers, "The new Keeper is on the page")
	# Left unsaved, nobody joins, and the next Keeper does not by accident.
	app.sketchbook_view.draw_for(0)
	await settle()
	app.atelier_view.keeper_view.leave("Atelier")
	app.atelier_view.keeper_view.open_keeper("")
	app.atelier_view.keeper_view.save()
	await settle()
	check(app.state.value.atelier.keeper_designs.size() == 4 and book.page(0).keepers.size() == 2, "Leaving forgets the page that was waiting")
	app.close_overlay()

	# --- One Keeper, several looks ---
	app.atelier_view.keeper_view.view(first)
	await settle()
	await press("KeeperKeepLook")
	check(book.looks(first).size() == 1 and book.looks(first)[0].name == "Look 1", "What they wear is kept")
	check(not book.keep_look(first, looks[0].appearance).ok, "The same look is not kept twice")
	check(book.keep_look(first, looks[2].appearance, "Winter").ok, "A second look")
	app.atelier_view.keeper_view.view(first)
	await settle()
	await press("KeeperLook_1")
	await press("LookWear")
	check(JSON.stringify(app.atelier.keeper(first).appearance) == JSON.stringify(looks[2].appearance) and book.looks(first).size() == 2, "They change, and nothing is kept twice")
	# Changing out of a look that was never kept keeps it.
	var plain: Dictionary = looks[1].appearance.duplicate(true)
	check(app.atelier.save_keeper(first, "Ash", "", plain).ok and book.change_into(first, 0).ok and book.looks(first).size() == 3 and MoonSketchbook.same(book.looks(first)[2].appearance, plain), "What they wore is never lost")
	app.atelier_view.keeper_view.open_keeper(first)
	app.atelier_view.keeper_view.category("Looks")
	await settle(6)
	await press("WearKeptLook_1")
	check(MoonSketchbook.same(app.atelier_view.keeper_view.draft.value.appearance, looks[2].appearance), "A look can be tried in the editor")
	app.atelier_view.keeper_view.undo()
	check(MoonSketchbook.same(app.atelier_view.keeper_view.draft.value.appearance, looks[0].appearance), "And undone")
	app.atelier_view.keeper_view.leave("Atelier")
	# Limits are kind and firm.
	for number in 9:
		var dyed: Dictionary = looks[0].appearance.duplicate(true)
		dyed.colors.hair_primary = [0.1 * number, 0.2, 0.3, 1.0]
		book.keep_look(first, dyed)
	check(book.looks(first).size() == MoonSketchbook.MAX_LOOKS and not book.room_for_look(first), "At most %d each" % MoonSketchbook.MAX_LOOKS)

	# --- A room kept with the person it was arranged for ---
	app.state.value.owned_decor = ["cozy_lantern", "patchwork_rug"]
	var slots: Array = app.catalog.section("slots")
	var rug := str(slots.filter(func(slot: Dictionary) -> bool: return app.catalog.find_entry("decorations", "patchwork_rug").category in slot.categories)[0].id)
	app.state.value.placements = {rug: "patchwork_rug"}
	var frame := str(app.store.frames[0].id)
	check(app.sanctuary.keep_arrangement("Bare wall").ok and not app.state.value.arrangements[0].has("portraits"), "A room without a portrait says nothing about one")
	app.atelier.hang_portrait(second, frame)
	check(app.sanctuary.matching_arrangement() == 0, "Hanging one does not make it another room")
	check(app.sanctuary.matching_arrangement(true) == -1, "But it has not been kept with them")
	check(app.sanctuary.keep_arrangement("The same, with Birch").ok and app.sanctuary.matching_arrangement() == 1, "So it can be, and then that is the room")
	check(not app.sanctuary.keep_arrangement("Once more").ok and app.store.valid(app.state.value), "Once")
	app.sanctuary.remove_arrangement(1)
	app.state.value.atmosphere = "candlelit"
	check(app.sanctuary.keep_arrangement("Birch's room").ok and app.state.value.arrangements[1].portraits == {frame: second}, "Kept with Birch")
	app.atelier.hang_portrait(third, frame)
	app.sanctuary_view.open_section("room")
	await settle()
	await press("Arrangement_1")
	check(app.find_child("PortraitFrame_" + frame, true, false) != null, "The comparison shows who hangs there")
	await press("UseArrangement")
	check(app.state.value.atelier.portrait_displays == {frame: second}, "Birch is back on the wall")
	app.undo_placement()
	check(app.state.value.atelier.portrait_displays == {frame: third}, "Undo brings back who was there")
	app.place(rug, "patchwork_rug")
	app.atelier.hang_portrait(first, frame)
	var history: int = app.placement_history.size()
	app.remember_room(app.room_snapshot())
	app.choose_atmosphere("moonlit" if app.sanctuary.current().id != "moonlit" else "deep_night")
	app.undo_placement()
	check(app.state.value.atelier.portrait_displays == {frame: first} and app.placement_history.size() == history, "Undoing a light leaves a portrait hung since alone")

	# --- Sitting with a friend: places, lights and words, and nothing else ---
	var quiet := JSON.stringify(app.state.value)
	app.show_profile("hex")
	await settle()
	await press("ProfileCompany")
	var said := {}
	for turn in 4:
		app.company_view.touched()
		said[(app.find_child("CompanyWords", true, false) as Label).text] = true
	check(said.size() == 4, "They say something new each time")
	for turn in app.company_view.places().size(): await press("CompanyPlace")
	app.company_view.where = ""
	app.company_view.draw()
	await press("CompanyLight")
	await press("DialogAction")
	check(app.find_child("ProfileCompany", true, false) != null and JSON.stringify(app.state.value) == quiet, "And getting up again leaves everything as it was")
	app.close_overlay()

	# --- Saved, closed, opened ---
	check(app.store.save(app.state), "All of it saves")
	var whole := JSON.stringify(app.state.value)
	await stop()
	await start()
	book = app.sketchbook
	check(JSON.stringify(JSON.parse_string(whole)) == JSON.stringify(JSON.parse_string(JSON.stringify(app.state.value))), "And comes back as it was")
	check(book.page(0).keepers == [second, third], "With everyone on their page")

	# --- A Keeper who leaves ---
	check(app.atelier.delete_keeper(second).ok, "Birch leaves the sketchbook")
	check(book.page(0).keepers == [third] and not app.state.value.arrangements[1].has("portraits") and app.store.valid(app.state.value), "And every page and kept room, cleanly")
	check(app.atelier.delete_keeper(first).ok and not app.state.value.atelier.has("keeper_looks") and app.store.valid(app.state.value), "Their looks go with them")
	app.sketchbook_view.show_page(0)
	await settle()
	await press("PageRemove")
	await press("PageRemoveSure")
	check(book.pages().is_empty() and not app.state.value.atelier.has("keeper_pages") and app.state.value.atelier.keeper_designs.size() == 2, "Letting a page go loses nobody")

	# --- Malformed records are refused, not repaired ---
	var good: Dictionary = app.state.value.duplicate(true)
	var who: String = good.atelier.keeper_designs[0].id
	var skin: Dictionary = good.atelier.keeper_designs[0].appearance
	for bad in [
		["keeper_pages", []], ["keeper_pages", {}], ["keeper_pages", [{"name": "A", "prompt": "", "keepers": [], "finished": 1}]],
		["keeper_pages", [{"name": "", "prompt": "", "keepers": [], "finished": false}]],
		["keeper_pages", [{"name": "A\nB", "prompt": "", "keepers": [], "finished": false}]],
		["keeper_pages", [{"name": "A", "prompt": "no_such_idea", "keepers": [], "finished": false}]],
		["keeper_pages", [{"name": "A", "prompt": "", "keepers": [second], "finished": false}]],
		["keeper_pages", [{"name": "A", "prompt": "", "keepers": [who, who], "finished": false}]],
		["keeper_pages", [{"name": "A", "prompt": "", "keepers": [], "finished": false, "score": 3}]],
		["keeper_looks", {}], ["keeper_looks", {second: [{"name": "A", "appearance": skin}]}], ["keeper_looks", {who: []}],
		["keeper_looks", {who: [{"name": "A", "appearance": {}}]}], ["keeper_looks", {who: [{"name": "", "appearance": skin}]}],
	]:
		var broken := good.duplicate(true)
		broken.atelier[bad[0]] = bad[1]
		check(not app.store.valid(broken), "Refused: %s %s" % [bad[0], str(bad[1]).left(70)])
	for bad in [{}, {"nowhere": who}, {frame: second}, {frame: 4}]:
		var broken := good.duplicate(true)
		broken.arrangements[0]["portraits"] = bad
		check(not app.store.valid(broken), "Refused portraits: %s" % str(bad))
	var fine := good.duplicate(true)
	fine.atelier["keeper_pages"] = [{"name": "A", "prompt": "", "keepers": [who], "finished": true}]
	fine.atelier["keeper_looks"] = {who: [{"name": "A", "appearance": skin}]}
	check(app.store.valid(fine), "The same, well formed, is accepted")
	fine.version = 4
	check(not app.store.valid_version(fine, 4), "An older document never carries them")
	await stop()
	clean()
	await create_timer(0.4).timeout
	print("SKETCHBOOK PAGES: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
