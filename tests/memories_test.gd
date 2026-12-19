extends SceneTree

# Memories: what is open and what is finished are kept apart, everything
# finished can be seen again and leads somewhere, and looking back never
# gives, spends or rewrites anything.

const SAVE := "user://memories-test.json"
var checks := 0
var failures := 0
var app: Control

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle(frames: int = 5) -> void:
	for frame in frames: await process_frame

func clean() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))

func here(node_name: String) -> Node:
	# The newest of that name: a closing dialog is still in the tree briefly.
	if is_instance_valid(app.overlay):
		var found: Node = app.overlay.find_child(node_name, true, false)
		if found != null: return found
	return app.content.find_child(node_name, true, false)

func press(node_name: String) -> void:
	var button := here(node_name) as Button
	check(button != null and not button.disabled, "There is a working %s button" % node_name)
	if button != null and not button.disabled: button.pressed.emit()
	await settle()

func words(node: Node) -> String:
	return "\n".join(node.find_children("*", "Label", true, false).map(func(label: Node) -> String: return (label as Label).text))

func title() -> String:
	var label := here("MomentTitle") as Label
	return label.text if label != null else ""

# Everything a memory could wrongly touch. `new_familiars` is only the badge.
func kept() -> String:
	var value: Dictionary = app.state.value.duplicate(true)
	value.erase("new_familiars")
	return JSON.stringify(value, "", true)

func run() -> void:
	clean()
	root.size = Vector2i(540, 960)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()
	app.state.value.tutorial = 6
	# --- Nothing yet ---
	app.journal_view.open_memories()
	await settle()
	for empty in ["None yet", "Nobody has moved in yet", "Nothing found yet", "No projects finished yet"]: check(words(app.content).contains(empty), "An empty memory says so kindly: " + empty)
	check(app.scroll.scroll_vertical == 0, "Memories open at the top")
	# --- A life lived ---
	var value: Dictionary = app.state.value
	value.familiars = ["button", "morel", "hex", "wisp", "selene", "cinder", "velvet"]
	var palettes: Array = []
	for place in app.wandering.data.locations:
		for entry in place.points:
			if place.id != "starfall" and entry.id != "meadow_signpost": value.wander.found.append(entry.id)
			var colour := str(entry.get("reward", {}).get("palette", ""))
			if not colour.is_empty() and colour not in palettes: palettes.append(colour)
	value.wander.palettes = palettes
	value.wander.notes = ["button_supper", "hex_scorch", "hex_spell"]
	value.journal.done = ["cosy_corner"]
	app.atelier.save_keeper("", "Wren", "", app.atelier.keepers.data.review_looks[0].appearance)
	var wren: String = str(app.state.value.atelier.keeper_designs[0].id)
	app.atelier.set_companion(wren, "button")
	var masquerade: Dictionary = MoonTales.tellings(MoonTales.find("velvet_masquerade"))[1]
	app.tales.record().done = {
		"hex_spell": {"picks": {}},
		"velvet_masquerade": {"picks": {}, "keepers": {str(masquerade.ending_keeper): {"id": wren, "name": "Wren", "appearance": app.atelier.keeper(wren).appearance}}},
		"button_table": {"picks": {"treat": "ember_truffle", "on_the_table": "ember_truffle", "together": "quiet"}}}
	check(app.store.valid(app.state.value), "A lived-in save is valid")
	var before := kept()
	# --- Now and then ---
	app.show_page("Home", true)
	app.show_page("Journal")
	await settle()
	check(app.journal_view.tab == "now" and app.content.find_children("Tale_*", "", true, false).filter(func(node: Node) -> bool: return str(node.name).trim_prefix("Tale_") in app.tales.record().done).is_empty() and app.content.find_child("Tale_morel_garden", true, false) != null, "Finished tales are not among what is open")
	check(here("Project_cosy_corner") == null and here("Project_lived_in") != null, "Open projects only")
	await press("JournalMemories")
	for id in ["hex_spell", "velvet_masquerade", "button_table"]: check(here("TaleMemory_" + id) != null, "%s is kept" % id)
	check(here("TaleCardKeeper_velvet_masquerade") is MoonKeeperPortrait, "The Keeper who came is on the card")
	check(here("ProjectKept_cosy_corner") != null, "Finished pages too")
	check(here("MemoryPlace_meadow") != null and here("MemoryPlace_starfall") == null, "Only places where something was found")
	check(here("MemoryFriend_button") != null and here("MemoryFriend_nyx") == null, "Only friends who live here")
	check(words(app.content).contains("5 of 6 found"), "How much of a place is known")
	# --- From one memory to the next, and back ---
	await press("TaleMemory_button_table")
	check(title() == "A Place at the Table" and here("TaleScene_" + str(app.tales.tale("button_table").ending_scene)) != null, "The table as it was set")
	check(words(app.overlay).contains("You shared an Ember Truffle"), "and what was chosen")
	await press("MemoryToFriend")
	check(title() == "Button" and here("ProfileKeeper") != null, "to Button's page, and who keeps Button company")
	await press("ProfilePlace")
	check(here("PlaceAlbum") != null, "to the meadow's album")
	check(here("MemoryFind_meadow_signpost") == null and words(app.overlay).contains("1 more still out there"), "What is not found stays a secret")
	await press("MemoryFind_meadow_story")
	check(title() == "A thimble lantern" and here("FindStage") != null, "to one find")
	var places: Array = [title()]
	for step in 4:
		await press("FindAfter")
		places.append(title())
	check(places.size() == 5 and places.all(func(name: String) -> bool: return places.count(name) == 1), "One after another through the meadow: " + str(places))
	await press("FindBefore")
	check(title() == places[3], "and the other way")
	await press("DialogAction")
	check(here("PlaceAlbum") != null, "Back to the album")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	check(title() == "Button", "Android's Back retraces the same steps")
	await press("DialogAction")
	check(title() == "A Place at the Table", "to the tale")
	await press("DialogAction")
	check(not is_instance_valid(app.overlay) and app.page == "Journal" and app.journal_view.tab == "memories", "and to Memories")
	await press("TaleMemory_velvet_masquerade")
	check(here("TaleGuestPortrait") is MoonKeeperPortrait, "Wren is in the masquerade")
	await press("MemoryToKeeper")
	check(here("KeeperViewer") != null, "and one tap from Wren today")
	app.close_overlay()
	app.show_page("Journal")
	await settle()
	# --- Every find can be looked at, from here and where it was found ---
	for id in app.state.value.wander.found:
		app.memories_view.look_back(id)
		check(title() == app.wandering.point(id).name, "%s can be seen again" % id)
	app.memories_view.look_back("meadow_signpost")
	check(title() != "A leaning signpost", "but never before it is found")
	app.close_overlay()
	app.wander_view.visit("ruins")
	await settle()
	app.wander_view.look("meadow_story")
	check(title() == "A thimble lantern", "A find opens as a memory wherever the player is")
	app.close_overlay()
	app.wander_view.show_story()
	check(here("StoryPage_meadow_story") != null, "The island's story has its pages")
	app.close_overlay()
	await settle()
	check(kept() == before, "Looking back gives nothing, spends nothing and rewrites nothing")
	# --- Links into the journal find the right side of it ---
	app.go_to("Journal", "lived_in")
	await settle()
	check(app.journal_view.tab == "now" and here("Project_lived_in") != null, "An open project")
	app.show_page("Home")
	app.go_to("Journal", "hex_spell")
	await settle()
	check(app.journal_view.tab == "memories" and here("TaleMemory_hex_spell") != null, "A finished tale")
	app.show_page("Home")
	app.show_page("Journal")
	await settle()
	check(app.journal_view.tab == "now", "Opened plainly, the journal is about now")
	app.show_page("Grimoire")
	await settle()
	await press("OpenMemories")
	check(app.page == "Journal" and app.journal_view.tab == "memories", "The Grimoire leads here too")
	# --- Older and stranger records ---
	app.tales.record().done = {"hex_spell": {}, "button_table": {"picks": {}}, "velvet_masquerade": {"picks": {}}}
	app.show_page("Journal", true)
	await settle()
	for id in ["hex_spell", "button_table", "velvet_masquerade"]:
		await press("TaleMemory_" + id)
		check(title() == app.tales.tale(id).name, "%s, remembered with nothing recorded about it" % id)
		app.close_overlay()
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	clean()
	print("MEMORIES: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
