extends Control
## Staged only into the isolated playtest package (org.moonburrow.sanctuary.playtest),
## never into the gift export. That package has its own app data, so nothing
## here can reach the main or QA apps' saves. On each launch the tester picks
## one of two sanctuaries, each with its own save file:
## - Fresh start: a brand-new player (the first-session experience).
## - Established: a complete original-game save (all eight friends) meeting the
##   Creative Sanctuary for the first time, as the gift recipient will.

const FRESH := "user://playtest-fresh.json"
const ESTABLISHED := "user://playtest-established.json"
const SEED := "res://playtest_runtime/established.json"

var app: Control
var chooser: VBoxContainer

func _ready() -> void:
	# The layout test builds the chooser headless; nothing else may run here.
	if not has_meta("layout_test") and (not OS.has_feature("moonburrow_playtest") or OS.is_debug_build()):
		push_error("The playtest entry runs only in the isolated playtest export")
		get_tree().quit(1)
		return
	theme = MoonUI.theme()
	var backdrop := ColorRect.new()
	backdrop.color = MoonUI.INK
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]: margin.add_theme_constant_override("margin_" + side, 28)
	margin.add_theme_constant_override("margin_top", 100)
	add_child(margin)
	chooser = VBoxContainer.new()
	chooser.name = "PlaytestChooser"
	chooser.add_theme_constant_override("separation", 14)
	margin.add_child(chooser)
	chooser.add_child(MoonUI.label("Moonburrow playtest", 34, MoonUI.GOLD))
	chooser.add_child(MoonUI.label("Two separate sanctuaries for trying the game. Neither touches the real Moonburrow app. Close the app to come back here.", 19))
	choice("Fresh start", "PlaytestFresh", FRESH, open.bind(FRESH), "Play as a brand-new player, from the very first scene.")
	choice("Established sanctuary", "PlaytestEstablished", ESTABLISHED, open_established, "A finished original game, all eight friends home, meeting everything new for the first time.")
	chooser.add_child(MoonUI.label("Begin one again (only inside this playtest app):", 17, Color("bfb0cc")))
	for entry in [["fresh", "Fresh", FRESH], ["established", "Established", ESTABLISHED]]:
		var again := MoonUI.button("Restart the %s sanctuary" % entry[0], restart.bind(entry[2]))
		again.name = "PlaytestRestart" + entry[1]
		again.custom_minimum_size.y = 56
		again.disabled = not FileAccess.file_exists(entry[2])
		chooser.add_child(again)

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

# Only ever this package's own playtest files.
func restart(path: String) -> void:
	assert(path == FRESH or path == ESTABLISHED)
	var folder := DirAccess.open("user://")
	for name in folder.get_files():
		if name.begins_with(path.get_file()): folder.remove(name)
	print("PLAYTEST_RESTART ", path.get_file())
	get_tree().reload_current_scene()
