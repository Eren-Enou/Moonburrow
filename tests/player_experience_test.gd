extends SceneTree

# The small conveniences between one thing and the next: news said once, a
# first screen that shows its one task, helpers on the board that only save
# taps, recipes in a useful order, and an unfinished sketch that is never
# written over.

const SAVE := "user://player-experience-test.json"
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

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func clean() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp", ".atelier-draft"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))

func find(node_name: String) -> Node:
	return app.find_child(node_name, true, false)

func press(node_name: String) -> void:
	var button := find(node_name) as Button
	check(button != null and not button.disabled, "There is a working %s button" % node_name)
	if button != null and not button.disabled: button.pressed.emit()
	await settle()

func start() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle()
	app.close_overlay()

func restart() -> void:
	app.audio.stop_all()
	app.queue_free()
	await settle()
	await start()

func run() -> void:
	clean()
	root.size = Vector2i(540, 960)
	await start()
	var value: Dictionary = app.state.value
	# --- The first screen ---
	app.show_page("Home")
	await settle()
	var wish := find("SmallWish") as Control
	var room := find("Room") as Control
	check(wish != null and room != null and wish.global_position.y < room.global_position.y, "With nobody home yet, the first wish comes before the empty room")
	check(find("OpenJournal") == null, "The Journal waits for the first friend")
	app.show_page("Forage")
	await settle()
	check(find("ForageHandful") == null and find("StoreWanted") == null, "The first minutes show only the basic tools")
	# --- One friend home: the next step stays in sight ---
	value.familiars = ["button"]
	value.tutorial = 6
	app.show_page("Home")
	await settle()
	var step := find("WishAction") as Button
	check(step != null and step.get_global_rect().end.y < (find("Room") as Control).global_position.y, "With a friend home the next wish is above the room")
	check(step != null and app.scroll.get_global_rect().encloses(step.get_global_rect()), "It can be reached without scrolling")
	check(step != null and "\n" in step.text and step.text.contains(str(app.catalog.find_entry("recipes", app.next_familiar().offering).name)), "It names what to gather")
	var cue := find("MoreBelow") as Control
	check(cue != null and cue.visible, "A page that goes on below says so")
	app.scroll.scroll_vertical = 100000
	await settle()
	check(cue != null and not cue.visible, "At its end the cue is gone")
	for pair in [["Journal", "Home"], ["Collections", "Home"], ["Atelier", "Home"], ["Forage", "Wander"], ["Craft", "Craft"]]:
		app.show_page(pair[0])
		var lit: Array = app.navigation_buttons.keys().filter(func(key: String) -> bool: return (app.navigation_buttons[key].get_theme_stylebox("normal") as StyleBoxFlat).border_color == MoonUI.GOLD)
		check(lit == [pair[1]], "%s lights the %s tab: %s" % [pair[0], pair[1], lit])
	# --- Collections show what they hold ---
	app.show_page("Collections")
	await settle()
	var shown: Array = app.content.find_children("Treasure_*", "TextureRect", true, false)
	check(not shown.is_empty() and shown.all(func(picture: TextureRect) -> bool: return (picture.material == null) == (str(picture.name).trim_prefix("Treasure_") in value.owned_decor)), "Treasures in colour are the ones owned: %d shown" % shown.size())
	for shelf in app.content.find_children("Treasures_*", "HBoxContainer", true, false): check(shelf.get_combined_minimum_size().x <= shelf.get_parent().size.x + 0.5, "%s fits its card" % shelf.name)
	# --- A friend's page leads to their tale ---
	app.show_page("Home")
	if app.tales.available("button_table"):
		app.show_page("Grimoire")
		await settle()
		check(find("GrimoireTale_button_table") != null, "The Grimoire says who has something to tell")
		app.show_page("Home")
		app.show_profile("button")
		await settle()
		await press("ProfileTaleNow_button_table")
		check(find("TaleAccept_button_table") != null, "A friend's page opens the tale they have to tell")
		app.close_overlay()
	app.tales.record().active["button_table"] = {"stage": "treat", "picks": {}}
	for stage in app.tales.tale("button_table").stages:
		if str(stage.type) in ["gather", "give"]: app.tales.record().active["button_table"].stage = stage.id
	app.show_profile("button")
	await settle()
	await press("ProfileTaleNow_button_table")
	check(app.page == "Journal" and not is_instance_valid(app.overlay), "A part that is gathered or given opens its card in the Journal")
	app.tales.record().active.erase("button_table")
	# --- The board's helpers ---
	value.familiars = ["button"]
	value.tutorial = 6
	app.show_page("Forage")
	await settle()
	var family: String = app.trail
	await press("ForageHandful")
	check(value.board.filter(func(id: String) -> bool: return id == family + "_1" ).size() == 5 or value.board.filter(func(id: String) -> bool: return not id.is_empty()).size() == 5, "A handful is five finds")
	for index in 30: value.board[index] = "mineral_1"
	value.board[29] = ""
	check(app.foraging.handful("fungal").found == 1 and "" not in value.board, "A handful stops when the basket is full")
	var full: Array = value.board.duplicate()
	check(not app.foraging.handful("fungal").ok and value.board == full, "A full basket is left alone")
	var requirements := {"fungal_2": 2, "mineral_2": 1}
	value.inventory = {"fungal_2": 1}
	value.board = []
	for index in 30: value.board.append("fungal_2" if index < 3 else "")
	var dust := int(value.dust)
	check(app.foraging.storable(requirements) == [0], "Only as many as the wish needs are set aside")
	check(app.foraging.store_wanted(requirements).ok and int(value.inventory.fungal_2) == 2 and value.board.count("fungal_2") == 2, "Store ✦ takes exactly what the wish needs, as tapping would")
	check(int(value.dust) == dust and not app.foraging.store_wanted(requirements).ok, "It costs nothing, and does nothing once the wish has enough")
	# --- News is said once ---
	app.show_page("Home")
	app.act({"ok": true, "message": "Something small happened."})
	await settle()
	check(app.toast.text == "Something small happened.", "News appears where it happened")
	app.show_page("Craft")
	await settle()
	check(app.toast.text != "Something small happened.", "and does not follow the player to the next page")
	# --- Recipes in a useful order ---
	value.familiars = ["button", "morel"]
	value.inventory = {}
	value.offerings = {}
	value.board.fill("")
	for id in ["button", "morel"]:
		if not app.companions.treat_known(id):
			value.offerings[app.catalog.find_entry("familiars", id).offering] = 1
			app.companions.share(id)
	var ranks: Array = []
	for recipe in app.catalog.section("recipes"): ranks.append(app.recipe_rank(recipe))
	check(ranks.count(4) == 2, "A friend at home with their story told leaves nothing new to see: %s" % str(ranks))
	app.show_page("Craft")
	await settle()
	var biscuit: String = app.catalog.find_entry("familiars", "button").offering
	var tea: Dictionary = app.catalog.section("recipes").filter(func(recipe: Dictionary) -> bool: return app.recipe_rank(recipe) < 4)[0]
	check(find("OpenRecipe_" + biscuit) != null, "Such a recipe is folded to one line")
	var first := find("Recipe_" + str(tea.id)) as Control
	var folded := find("Recipe_" + biscuit) as Control
	check(first != null and folded != null and first.global_position.y < folded.global_position.y, "What can still happen comes first")
	await press("OpenRecipe_" + biscuit)
	check(find("OpenRecipe_" + biscuit) == null, "and opens in full when asked")
	app.show_page("Home")
	app.show_page("Craft")
	await settle()
	check(find("OpenRecipe_" + biscuit) != null, "and folds again on the next visit")
	# --- An unfinished sketch ---
	var view: MoonKeeperView = app.atelier_view.keeper_view
	app.atelier.save_keeper("", "Rosalind", "", app.atelier.keepers.default_appearance())
	app.atelier.save_keeper("", "Moss", "", app.atelier.keepers.default_appearance())
	var rosalind := str(app.state.value.atelier.keeper_designs[0].id)
	var moss := str(app.state.value.atelier.keeper_designs[1].id)
	app.store.save(app.state)
	view.open_keeper(rosalind)
	await restart()
	value = app.state.value
	view = app.atelier_view.keeper_view
	check(not view.sketch_waiting(), "A Keeper opened and never changed is nothing to come back to")
	view.open_keeper(rosalind)
	view.surprise()
	var sketch: Dictionary = view.draft.value.appearance.duplicate(true)
	await restart()
	view = app.atelier_view.keeper_view
	check(view.sketch_waiting(), "A changed sketch waits after the app is closed")
	app.show_page("Home")
	await settle()
	var idea: Array = app.content.find_children("*", "Button", true, false).filter(func(node: Button) -> bool: return node.text.contains("sketch is waiting"))
	check(idea.size() == 1, "Home mentions it first")
	view.open_keeper(moss)
	await settle()
	check(find("SketchInTheWay") != null and FileAccess.file_exists(view.draft.path), "Opening another Keeper asks before replacing it")
	app.close_overlay()
	check(view.sketch_waiting(), "Saying not now keeps it")
	app.go_to("Atelier", "sketch")
	await settle()
	check(view.editing() and JSON.stringify(view.draft.value.appearance, "", true) == JSON.stringify(sketch, "", true), "Carrying on opens exactly that sketch")
	view.leave("Home")
	await settle()
	check(not view.sketch_waiting() and app.state.value.atelier.keeper_designs.size() == 2, "Letting it go leaves every saved Keeper alone")
	app.audio.stop_all()
	app.queue_free()
	await create_timer(0.4).timeout
	clean()
	print("PLAYER EXPERIENCE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
