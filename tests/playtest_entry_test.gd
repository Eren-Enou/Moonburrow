extends SceneTree

# The playtest chooser (staged only into the isolated playtest package) fits
# a phone-width screen: no control runs past the right edge.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(540, 1200)
	var entry := Control.new()
	entry.set_script(load("res://tests/android_playtest_entry.gd"))
	entry.set_meta("layout_test", true)
	entry.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(entry)
	for frame in 4:
		await process_frame
	var width: float = root.get_visible_rect().size.x
	var wide: Array = entry.find_children("*", "Control", true, false).filter(func(node: Node) -> bool: return (node as Control).is_visible_in_tree() and (node as Control).get_global_rect().end.x > width + 1.0)
	check(wide.is_empty(), "Nothing on the chooser runs past the screen edge: " + str(wide.map(func(node: Node) -> String: return str(node.name))))
	for name in ["PlaytestFresh", "PlaytestEstablished", "PlaytestRestartFresh", "PlaytestRestartEstablished", "PlaytestRehearsal"]:
		check(entry.find_child(name, true, false) != null, "Chooser offers " + name)
	check(entry.find_child("PlaytestChooser", true, false).get_combined_minimum_size().y < 1100.0, "The chooser fits the phone's height")
	# The art swap rehearsal: every look, the verdict and both error cases,
	# with nothing written to user://.
	var before := DirAccess.get_files_at("user://").size()
	entry.rehearsal()
	for frame in 6:
		await process_frame
	var verdict := entry.find_child("RehearsalVerdict", true, false) as Label
	check(verdict != null and verdict.text.contains("no gaps"), "The stand-in repaint passes the replacement check: " + (verdict.text if verdict else "none"))
	var looks := entry.find_child("RehearsalLooks", true, false)
	var count: int = MoonWardrobe.new(MoonState.new(), MoonCatalog.new()).data.looks.size()
	check(looks != null and looks.get_child_count() == count, "Every wardrobe look is drawn through the stand-in")
	var portraits: Array = entry.find_children("*", "MoonKeeperPortrait", true, false)
	check(portraits.filter(func(node: Node) -> bool: return node.get_meta("fallback", false)).size() == 1, "Exactly one sample (the undrawable recipe) falls back")
	wide = entry.find_children("*", "Control", true, false).filter(func(node: Node) -> bool: return (node as Control).is_visible_in_tree() and (node as Control).get_global_rect().end.x > width + 1.0)
	check(wide.is_empty(), "Nothing in the rehearsal runs past the screen edge: " + str(wide.slice(0, 3).map(func(node: Node) -> String: return str(node.name))))
	check(DirAccess.get_files_at("user://").size() == before, "The rehearsal writes nothing")
	print("PLAYTEST ENTRY: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
