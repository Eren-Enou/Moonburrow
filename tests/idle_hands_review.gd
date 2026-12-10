extends SceneTree

# Idle hands: players who do whatever they feel like, through the game's own
# buttons and nothing else. Each has habits (which pages draw them, what they
# press most) and a seed, so anything found can be found again. Now and then
# the phone rings, and the game is closed and opened again from its save.
#
# After every press: the save is still valid, nothing owned has been lost,
# there is always a way on, no words have vanished and nothing hangs off the
# page. Refusals ("no", "not yet", "full") are counted and printed, because
# a limit nobody meets is fine and one that is met all evening is not.
#
#   tests/idle_hands_review.gd [-- STEPS [PLAYER [SEED]]]
#
# It cannot tell whether any of these evenings was a pleasant one.

# Never pressed: leaving, and wiping the slate.
const NOT_THESE := ["Clear progress and start again", "Save and close"]
const PLAYERS := {
	"many_keepers": {"pages": {"Atelier": 9, "Home": 1}, "likes": ["NewKeeper", "SaveKeeper", "KeeperSurprise", "Surprise", "Sketchbook", "PageIdea", "Page", "KeeperLook", "AskNameSave", "KeeperViewDuplicate", "KeeperViewNext", "ViewKeeper_"]},
	"outfits": {"pages": {"Atelier": 9, "Home": 1}, "likes": ["KeeperSaveOutfit", "WearOutfit_", "EditKeeper_", "KeeperTab", "PreviewLook_", "Look_", "RenameOutfit_", "SaveKeeper", "OutfitRenameSave", "KeeperSwatch_", "AskNameSave"]},
	"rearranger": {"pages": {"Decor": 7, "Home": 3, "Atelier": 1}, "likes": ["ArrangeRoom", "Arrange", "Place", "Nook_", "ConfirmNook", "UseArrangement", "UseLight", "Lights", "PortraitFrame_", "HangKeeper_", "AskNameSave", "Keep"]},
	"several_tales": {"pages": {"Journal": 7, "Home": 2, "Craft": 2}, "likes": ["Tale", "DialogAction", "Brew", "Share_", "GatherFor_", "SaveKeeper"]},
	"memories": {"pages": {"Journal": 4, "Collections": 3, "Home": 3, "Wander": 2}, "likes": ["OpenMemories", "Memory", "TaleMemory", "Tell", "StoryPage_", "Company", "Profile", "Familiar_", "Visit", "DialogAction"]},
	"no_hurry": {"pages": {"Home": 4, "Atelier": 2, "Decor": 2, "Wander": 2, "Journal": 1, "Craft": 1, "Grimoire": 1, "Forage": 1}, "likes": []},
	"beginner": {"pages": {"Home": 3, "Forage": 5, "Craft": 4, "Grimoire": 3, "Atelier": 1, "Wander": 2}, "likes": ["ForageHandful", "PairUp", "WishAction", "Brew", "StoreWanted", "Feeds_", "Summon", "GatherFor_", "TaleGo_", "Point_", "DialogAction"]},
}
const WORDS := ["Juniper", "", "   ", "A very long name that goes on and on past any sensible place to stop, and then some", "“Quoted”", "Ünïcødé 月", "a\nb", "{keeper}", "Juniper", "0", "%s %d"]

# One each, so several can be let loose at the same time.
var save := ""
var checks := 0
var failures := 0
var app: Control
var chance := RandomNumberGenerator.new()
var player := ""
var seed_now := 0
var trail: Array = []
var refusals := {}
var pressed := {}
var owned := {}
var told := {}
var tired := {}

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> bool:
	checks += 1
	if ok or told.has(label): return ok
	failures += 1
	told[label] = true
	printerr("FAIL: %s\n    player %s, seed %d, after: %s" % [label, player, seed_now, " > ".join(trail.slice(-7))])
	return false

func settle(frames: int = 2) -> void:
	for frame in frames: await process_frame

func clean() -> void:
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with(save.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))

func open() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = save
	root.add_child(app)
	await settle(4)

func close() -> void:
	app.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	# The sound is let go of before the game is, as the app itself does.
	app.audio.stop_all()
	await create_timer(0.12).timeout
	app.queue_free()
	await settle(3)

# Everything a player could say is theirs.
func belongings() -> Dictionary:
	var value: Dictionary = app.state.value
	var result := {"friends": value.familiars, "treasures": value.owned_decor, "projects": value.journal.done, "tales": value.tales.done.keys(), "finds": value.wander.found, "palettes": value.wander.palettes, "notes": value.wander.notes, "unlocked": MoonSaveStore.unlocked_of(value)}
	for key in result: result[key] = result[key].duplicate()
	return result

func nothing_lost() -> void:
	var now := belongings()
	for key in now:
		for item in owned.get(key, []): check(item in now[key], "Kept for good: %s (%s)" % [key, str(item)])
	owned = now

func choices() -> Array:
	var where: Node = app.overlay if is_instance_valid(app.overlay) and not app.overlay.is_queued_for_deletion() else app
	return where.find_children("*", "BaseButton", true, false).filter(func(node: BaseButton) -> bool: return not node.disabled and node.is_visible_in_tree() and not node.is_queued_for_deletion() and not str(node.get("text")) in NOT_THESE)

func likes(node: Node) -> float:
	# The same button is less and less interesting: people look around.
	var fresh := 1.0 / (1.0 + 0.4 * int(tired.get(called(node), 0)))
	for word in PLAYERS[player].likes:
		if str(node.name).begins_with(word): return 8.0 * fresh
	return fresh

func called(node: Node) -> String:
	var words := str(node.get("text")).strip_edges().replace("\n", " ").left(28)
	return "%s[%s]" % [node.name, words] if not str(node.name).begins_with("@") else "[%s]" % words

func look_around() -> void:
	var where: Node = app.overlay if is_instance_valid(app.overlay) else app
	for label in where.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text.strip_edges().is_empty(): continue
		check(label.size.y >= 8.0, "Words that can be seen: “%s” on %s" % [label.text.left(40), app.page])
	for button in where.find_children("*", "BaseButton", true, false):
		if not button.is_visible_in_tree(): continue
		var box: Rect2 = button.get_global_rect()
		if button.find_parent("*Room*") == null: check(box.position.x > -2.0 and box.end.x < 542.0, "Inside the page: %s on %s (%d to %d)" % [called(button), app.page, box.position.x, box.end.x])

func step() -> void:
	for field in app.find_children("*", "LineEdit", true, false):
		if field.is_visible_in_tree() and chance.randf() < 0.5:
			field.text = WORDS[chance.randi() % WORDS.size()].left(field.max_length if field.max_length > 0 else 999)
			field.text_changed.emit(field.text)
	var now := choices()
	if not check(not now.is_empty(), "There is always something to press (%s)" % app.page):
		app.close_overlay()
		app.show_page("Home")
		return
	var total := 0.0
	for node in now: total += likes(node)
	var pick := chance.randf() * total
	var chosen: BaseButton = now[-1]
	for node in now:
		pick -= likes(node)
		if pick <= 0.0:
			chosen = node
			break
	trail.append(called(chosen))
	tired[called(chosen)] = int(tired.get(called(chosen), 0)) + 1
	pressed[str(chosen.name).rstrip("0123456789").get_slice("_", 0)] = true
	var before := str(app.status)
	if chosen.toggle_mode: chosen.button_pressed = not chosen.button_pressed
	chosen.pressed.emit()
	await settle()
	var after := str(app.status)
	if after != before and not after.is_empty(): refusals[after] = int(refusals.get(after, 0)) + 1

func turn_to_a_page() -> void:
	var pages: Dictionary = PLAYERS[player].pages
	var total := 0.0
	for page in pages: total += pages[page]
	var pick := chance.randf() * total
	for page in pages:
		pick -= pages[page]
		if pick > 0.0: continue
		trail.append("→ " + page)
		app.close_overlay()
		app.navigate(page) if page != "Collections" else app.show_page(page)
		await settle()
		return

# A finished game, for the players who come after everything is found.
func give_everything() -> void:
	var value: Dictionary = app.state.value
	value.tutorial = 6
	value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	value.owned_decor = app.catalog.section("decorations").map(func(entry: Dictionary) -> String: return str(entry.id))
	value.journal.done = app.journal.data.projects.map(func(entry: Dictionary) -> String: return str(entry.id))
	for place in app.wandering.data.locations: value.wander.found.append_array(place.points.map(func(entry: Dictionary) -> String: return str(entry.id)))
	value.wander.palettes = app.wandering.data.palettes.keys()
	value.wander.notes = app.wandering.data.notes.map(func(entry: Dictionary) -> String: return str(entry.id))
	value.dust = 400

func evening(steps: int) -> void:
	clean()
	trail = []
	owned = {}
	tired = {}
	chance.seed = seed_now
	await open()
	if player != "beginner":
		app.close_overlay()
		give_everything()
		check(app.store.save(app.state), "A full sanctuary to live in")
		app.show_page("Home")
		await settle()
	nothing_lost()
	for index in steps:
		if chance.randf() < 0.06: await turn_to_a_page()
		else: await step()
		check(app.store.valid(JSON.parse_string(JSON.stringify(app.state.value))), "The save is still sound")
		nothing_lost()
		if index % 3 == 0: look_around()
		if chance.randf() < 0.05:
			trail.append("← back")
			if app.page != "Home" or is_instance_valid(app.overlay): app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
			await settle()
		if chance.randf() < 0.02:
			trail.append("(put away and opened again)")
			await close()
			await open()
			nothing_lost()
	var value: Dictionary = app.state.value
	print("  %-14s seed %d: %d Keepers, %d outfits, %d pages, %d rooms kept, %d tales begun, %d told" % [player, seed_now, value.atelier.keeper_designs.size(), value.atelier.get("keeper_outfits", []).size(), value.atelier.get("keeper_pages", []).size(), value.get("arrangements", []).size(), value.tales.active.size(), value.tales.done.size()])
	await close()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var steps := int(args[0]) if args.size() > 0 else 220
	root.size = Vector2i(540, 960)
	# A player may save a picture; here it goes nowhere near anybody's own.
	MoonPortraitExport.trial = [["user://", "nowhere"]]
	for name in PLAYERS:
		if args.size() > 1 and args[1] != name: continue
		player = name
		seed_now = int(args[2]) if args.size() > 2 else 1
		save = "user://idle-hands-%s-%d.json" % [player, seed_now]
		await evening(steps)
	var rows: Array = refusals.keys()
	rows.sort_custom(func(a: String, b: String) -> bool: return refusals[a] > refusals[b])
	print("  What the game said most:")
	for text in rows.slice(0, 40): print("    %3d  %s" % [refusals[text], text.left(150)])
	clean()
	await create_timer(0.4).timeout
	print("IDLE HANDS: %d checks; %d failures; %d kinds of button pressed; desktop, headless" % [checks, failures, pressed.size()])
	quit(1 if failures else 0)
