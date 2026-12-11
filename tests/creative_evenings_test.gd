extends SceneTree

# Evenings with a purpose: every tale begun at once and told in scraps, with
# the game closed between one sentence and the next; a sketchbook filled to
# its last page; somebody dear removed while they hang on the wall, sit on a
# page and are remembered in a tale; and weeks of only playing dress-up.

const SAVE := "user://creative-evenings.json"
const TALES := ["button_table", "hex_spell", "velvet_masquerade"]
var checks := 0
var failures := 0
var app: Control
var chance := RandomNumberGenerator.new()

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 3) -> void:
	for frame in frames: await process_frame

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

# The sound is let go of before the game is, as the app itself does.
func put_away() -> void:
	if not is_instance_valid(app): return
	app.audio.stop_all()
	await create_timer(0.12).timeout
	app.queue_free()
	await settle()

func open() -> void:
	await put_away()
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()

# As Android does it: told it is put away, and then simply gone.
func interrupted() -> void:
	var before := JSON.stringify(JSON.parse_string(JSON.stringify(app.state.value)), "", true)
	app.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await open()
	check(JSON.stringify(JSON.parse_string(JSON.stringify(app.state.value)), "", true) == before, "Everything is as it was left")

func buttons(prefix: String) -> Array:
	if not is_instance_valid(app.overlay) or app.overlay.is_queued_for_deletion(): return []
	return app.overlay.find_children(prefix + "*", "BaseButton", true, false).filter(func(node: BaseButton) -> bool: return not node.disabled and node.is_visible_in_tree())

func press(prefix: String) -> bool:
	var found := buttons(prefix)
	if found.is_empty(): return false
	found[chance.randi() % found.size()].pressed.emit()
	await settle()
	return true

func looks() -> Array:
	return app.atelier.keepers.data.review_looks.filter(func(look: Dictionary) -> bool: return app.atelier.keepers.valid_appearance(look.appearance, []))

func household() -> void:
	var value: Dictionary = app.state.value
	value.tutorial = 6
	value.dust = 900
	value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	value.owned_decor = app.catalog.section("decorations").map(func(entry: Dictionary) -> String: return str(entry.id))
	for place in app.wandering.data.locations: value.wander.found.append_array(place.points.map(func(entry: Dictionary) -> String: return str(entry.id)))
	for item in app.catalog.section("recipes"): value.offerings[item.id] = 2
	check(app.store.save(app.state), "A household to begin with")

# --- Three tales at once ---------------------------------------------------

func several_tales(number: int) -> void:
	chance.seed = number
	await put_away()
	clean()
	await open()
	household()
	var spent: Dictionary = app.state.value.offerings.duplicate()
	for id in TALES:
		app.tales_view.open(id)
		check(await press("TaleAccept_"), "%s begins" % id)
	check(app.tales.record().active.size() == 3, "Three tales can be under way at once")
	app.close_overlay()
	var scraps := 0
	var breaks := 0
	while not app.tales.record().active.is_empty() and scraps < 400:
		scraps += 1
		var under_way: Array = app.tales.record().active.keys()
		var id: String = under_way[chance.randi() % under_way.size()]
		var stage: Dictionary = app.tales.stage(id)
		match str(stage.type):
			"gather":
				if not app.tales.ready(id):
					# Whatever it still wants, done the way a player would.
					for wanted in stage.conditions:
						if app.tales.met(wanted, app.tales.record().active[id]): continue
						match str(wanted.kind):
							"placed":
								for item in app.catalog.section("decorations"):
									if (wanted.has("collection") and item.collection == wanted.collection) or (wanted.has("category") and item.category == wanted.category):
										var slots: Array = app.catalog.section("slots").filter(func(slot: Dictionary) -> bool: return item.category in slot.categories)
										if item.id not in app.state.value.placements.values(): app.place(slots[0].id, item.id, true)
										break
							"light": app.choose_atmosphere("candlelit")
							"keeper_changed": check(app.atelier.save_keeper("", "Ash %d" % scraps, "", looks()[scraps % looks().size()].appearance).ok, "Somebody new to bring")
				if app.tales.ready(id): app.tales_view.advance(id, "")
			"give":
				var ready: Array = app.tales.offerings_ready(id)
				check(not ready.is_empty(), "There is something to give")
				app.tales_view.advance(id, ready[chance.randi() % ready.size()])
			_:
				if buttons("Tale").is_empty(): app.tales_view.open(id)
				await settle()
				# At the workbench: anything at all, in any order, as often as liked.
				if is_instance_valid(app.overlay) and app.overlay.find_child("Workbench", true, false) != null:
					if chance.randf() < 0.3 and await press("OpenNotebook"): continue
					if chance.randf() < 0.6 and await press("RememberDiscovery"): continue
					if chance.randf() < 0.7 and await press("ObserveStone"): continue
					await press("Specimen_" if chance.randf() < 0.6 else "Method_")
				var field := app.overlay.find_child("DiscoveryNameField", true, false) as LineEdit if is_instance_valid(app.overlay) else null
				if field != null:
					field.text = ["", "Très petit miracle ✨", "{friends} & [b]us[/b]"][chance.randi() % 3]
					await press("DiscoveryNameDone")
				for prefix in ["TaleOption_", "TaleAnswer_", "TaleBeatNext_", "TaleCast_", "TaleSceneOption_" if chance.randf() < 0.6 else "TaleArrangeDone_", "TaleArrangeDone_", "TaleListen_"]:
					if await press(prefix): break
		await settle()
		check(app.store.valid(JSON.parse_string(JSON.stringify(app.state.value))), "Sound after a scrap of %s" % id)
		# Half the time something else happens: the phone rings, or the player
		# wanders off to another page with the sentence half said.
		var mood := chance.randf()
		if mood < 0.3:
			breaks += 1
			await interrupted()
		elif mood < 0.5:
			app.close_overlay()
			app.show_page(["Atelier", "Decor", "Home", "Wander"][chance.randi() % 4])
			await settle()
	var record: Dictionary = app.tales.record()
	check(record.done.size() == 3 and record.active.is_empty(), "All three are told, in %d scraps with %d interruptions" % [scraps, breaks])
	check(app.state.value.wander.notes.filter(func(note: String) -> bool: return note in ["button_supper"]).size() == 1, "A keepsake is given once")
	var gone := 0
	for item in spent: gone += int(spent[item]) - int(app.state.value.offerings.get(item, 0))
	check(gone == 1, "One treat was shared, for the tale that asks: %d" % gone)
	await interrupted()
	for id in TALES:
		app.tales_view.remember(id)
		await settle()
		check(app.overlay.find_child("TaleMemory", true, false) != null, "%s can be remembered" % id)
	app.close_overlay()

# --- A full sketchbook -----------------------------------------------------

func full_sketchbook() -> void:
	await put_away()
	clean()
	await open()
	household()
	var some := looks()
	while app.state.value.atelier.keeper_designs.size() < MoonSaveStore.MAX_KEEPERS:
		var index: int = app.state.value.atelier.keeper_designs.size()
		if not app.atelier.save_keeper("", "Keeper %d" % index, "", some[index % some.size()].appearance).ok: break
	check(app.state.value.atelier.keeper_designs.size() == 64, "Sixty-four Keepers")
	app.show_page("Atelier")
	await settle()
	var fresh := app.find_child("CreateKeeper", true, false) as Button
	check(fresh != null and fresh.disabled, "A full sketchbook says so before anybody draws a Keeper for it")
	check(not app.content.find_children("SketchbookFull", "Label", true, false).is_empty(), "And says what to do")
	var first: String = app.state.value.atelier.keeper_designs[0].id
	# Every list of Keepers, with all of them in it.
	app.tales_view.open("velvet_masquerade")
	await press("TaleAccept_")
	app.close_overlay()
	app.tales.record().active.velvet_masquerade.stage = "guest"
	var places := {
		"whom to bring": func() -> void: app.tales_view.open("velvet_masquerade"),
		"who is on a page": func() -> void: app.sketchbook_view.choose_keepers(0),
		"the next Keeper": func() -> void: app.atelier_view.keeper_view.view(first),
	}
	check(app.sketchbook_view.domain.new_page("Everyone").ok, "A page for all of them")
	for place in places:
		app.close_overlay()
		await settle()
		var started := Time.get_ticks_usec()
		places[place].call()
		var spent := (Time.get_ticks_usec() - started) / 1000.0
		var drawn: int = app.overlay.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is MoonKeeperPortrait or (node is TextureRect and node.has_meta("appearance"))).size()
		print("  %s: %.0f ms, %d portraits drawn at once" % [place, spent, drawn])
		check(drawn <= 24, "%s does not draw all sixty-four at once (%d)" % [place, drawn])
		await settle(6)
		drawn = app.overlay.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is MoonKeeperPortrait or (node is TextureRect and node.has_meta("appearance"))).size()
		check(drawn >= 1 and drawn <= 24, "%s shows the ones on the screen (%d)" % [place, drawn])
	app.close_overlay()
	# All of them on one page, and back.
	for keeper in app.state.value.atelier.keeper_designs: app.sketchbook_view.domain.toggle(0, keeper.id)
	check(app.sketchbook_view.domain.page(0).keepers.size() == 64, "Everyone fits on one page")
	app.sketchbook_view.show_page(0)
	await settle()
	await interrupted()

# --- Somebody dear ---------------------------------------------------------

func a_farewell() -> void:
	await put_away()
	clean()
	await open()
	household()
	var some := looks()
	var dear: String = app.atelier.save_keeper("", "Juniper", "", some[0].appearance).id
	var book: MoonSketchbook = app.sketchbook_view.domain
	check(app.atelier.hang_portrait(dear, app.store.frames[0].id).ok, "On the wall")
	check(app.atelier.set_companion(dear, "wisp").ok, "With a companion")
	check(book.new_page("Old friends").ok and book.toggle(0, dear).ok, "On a page")
	check(book.keep_look(dear, some[0].appearance, "First evening").ok, "With a look kept")
	app.place("wall", "crescent_mirror", true)
	check(app.sanctuary.keep_arrangement("Juniper's room").ok, "And a room kept")
	app.tales.record().done["velvet_masquerade"] = {"picks": {}, "keepers": {"guest": {"id": dear, "name": "Juniper", "appearance": some[0].appearance}}}
	check(app.store.save(app.state), "All of it is sound")
	check(app.atelier.delete_keeper(dear).ok, "They can be let go")
	check(app.store.valid(JSON.parse_string(JSON.stringify(app.state.value))), "And the save is still sound")
	check(app.tales.record().done.velvet_masquerade.keepers.guest.name == "Juniper", "The tale still remembers them")
	await interrupted()
	for page in ["Home", "Atelier", "Decor", "Journal"]:
		app.show_page(page)
		await settle()
	app.tales_view.remember("velvet_masquerade")
	await settle()
	check((app.overlay.find_child("TaleGuestCaption", true, false) as Label).text.contains("the memory keeps them"), "And says so kindly")
	app.sketchbook_view.show_page(0)
	await settle()
	app.close_overlay()

# --- Only dressing up ------------------------------------------------------

func no_hurry() -> void:
	await put_away()
	clean()
	await open()
	household()
	var value: Dictionary = app.state.value
	var progress := func() -> String: return JSON.stringify(["familiars", "owned_decor", "wander", "journal", "tales", "dust", "offerings"].map(func(key: String) -> Variant: return app.state.value[key]))
	var before: String = progress.call()
	var some := looks()
	var keeper: String = app.atelier.save_keeper("", "Ash", "", some[0].appearance).id
	for index in 300:
		var look: Dictionary = some[index % some.size()].appearance
		match index % 5:
			0: app.atelier.save_keeper(keeper, "Ash", "", look)
			1: app.atelier.save_outfit("Evening %d" % index, look) if app.atelier.outfits().size() < 24 else app.atelier.delete_outfit(app.atelier.outfits()[0].id)
			2: app.sketchbook_view.domain.keep_look(keeper, look) if app.sketchbook_view.domain.room_for_look(keeper) else app.sketchbook_view.domain.remove_look(keeper, 0)
			3: app.atelier.duplicate_keeper(keeper) if value.atelier.keeper_designs.size() < 64 else app.atelier.delete_keeper(app.state.value.atelier.keeper_designs[1].id)
			4: app.place("wall", "crescent_mirror" if index % 2 else "", true)
		value = app.state.value
		if index % 50 == 0: await settle()
	check(progress.call() == before, "Three hundred evenings of dressing up cost nothing and lost nothing")
	check(app.store.valid(JSON.parse_string(JSON.stringify(value))), "And the save is sound")
	var kilobytes := FileAccess.get_file_as_bytes(SAVE).size() / 1024.0
	check(kilobytes < 512.0, "It stays small: %.0f KB" % kilobytes)
	app.show_page("Home")
	await settle()
	await interrupted()

func run() -> void:
	root.size = Vector2i(540, 960)
	for number in 4: await several_tales(number + 1)
	await full_sketchbook()
	await a_farewell()
	await no_hurry()
	await put_away()
	await create_timer(0.4).timeout
	clean()
	print("CREATIVE EVENINGS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
