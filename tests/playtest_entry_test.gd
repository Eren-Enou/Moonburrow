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
	for name in ["PlaytestFresh", "PlaytestEstablished", "PlaytestRestartFresh", "PlaytestRestartEstablished"]:
		check(entry.find_child(name, true, false) != null, "Chooser offers " + name)
	print("PLAYTEST ENTRY: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
