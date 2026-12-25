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
	for name in ["PlaytestPainted", "PlaytestPaintedNew", "PlaytestFresh", "PlaytestEstablished", "PlaytestRestartFresh", "PlaytestRestartEstablished", "PlaytestRestartPainted", "PlaytestRestartPaintedNew", "PlaytestRehearsal", "PlaytestLargeCatalog", "PlaytestTale"]:
		check(entry.find_child(name, true, false) != null, "Chooser offers " + name)
	check(entry.find_child("PlaytestChooser", true, false).get_combined_minimum_size().y < 1100.0, "The chooser fits the phone's height")
	entry.find_child("PlaytestUnfold", true, false).pressed.emit()
	for frame in 3: await process_frame
	wide = entry.find_children("*", "Control", true, false).filter(func(node: Node) -> bool: return (node as Control).is_visible_in_tree() and (node as Control).get_global_rect().end.x > width + 1.0)
	check(wide.is_empty() and entry.find_child("PlaytestMore", true, false).visible, "The rest unfolds, and fits too")
	# The phone's scale profile uses exactly the review's synthetic catalogue.
	var shipped: int = MoonKeeperCatalog.new().data.parts.size()
	var phone_fixture: Dictionary = entry.synthetic_catalog(10, 4)
	check(JSON.stringify(phone_fixture) == JSON.stringify(MoonLargeCatalogFixture.build(10, 4)), "The phone's large catalogue equals the host review's fixture")
	check(phone_fixture.parts.size() == 10 * shipped and MoonKeeperCatalog.new().data.parts.size() == shipped, "Building it leaves the shipped catalogue untouched")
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
	var dye := entry.find_child("RehearsalDye", true, false)
	check(dye != null and dye.get_child_count() == 3, "The rehearsal shows the three dye-mask samples")
	# The painted looks bind their own authored masks (live since Dec 24); the
	# rehearsal's generated mask must reach the masked sample alone.
	var bound: Array = entry.find_children("*", "TextureRect", true, false).filter(func(node: Node) -> bool: return str(node.get_meta("dye_mask", "")) == "res://rehearsal/bands.png")
	check(not bound.is_empty() and bound.all(func(node: Node) -> bool: return node.get_parent().get_parent().get_parent().get_parent() == dye), "Only the masked sample binds the rehearsal's dye mask")
	check(dye.get_child(1).find_children("*", "TextureRect", true, false).all(func(node: Node) -> bool: return not node.has_meta("dye_mask")), "The unmasked sample binds no mask at all")
	var portraits: Array = entry.find_children("*", "MoonKeeperPortrait", true, false)
	check(portraits.filter(func(node: Node) -> bool: return node.get_meta("fallback", false)).size() == 1, "Exactly one sample (the undrawable recipe) falls back")
	wide = entry.find_children("*", "Control", true, false).filter(func(node: Node) -> bool: return (node as Control).is_visible_in_tree() and (node as Control).get_global_rect().end.x > width + 1.0)
	check(wide.is_empty(), "Nothing in the rehearsal runs past the screen edge: " + str(wide.slice(0, 3).map(func(node: Node) -> String: return str(node.name))))
	check(DirAccess.get_files_at("user://").size() == before, "The rehearsal writes nothing")
	# The tale rehearsal continues until Button's tale is finished.
	var probe := "user://playtest-tale-probe.json"
	for case in [[{"tales": {"active": {"button_table": {"stage": "the_table", "picks": {}}}, "done": {}}}, false], [{"tales": {"active": {}, "done": {"button_table": {"picks": {}}}}}, true], ["not a save", true]]:
		var probe_file := FileAccess.open(probe, FileAccess.WRITE)
		probe_file.store_string(JSON.stringify(case[0]))
		probe_file.close()
		check(entry.tale_finished(probe) == case[1], "Tale rehearsal sees finished = %s" % case[1])
	DirAccess.remove_absolute(probe)
	# It begins at the beginning, with every treat ready to share.
	var seeded := MoonState.new()
	seeded.value.offerings = {"ember_truffle": 3}
	entry.ready_tale(seeded)
	check(seeded.value.offerings == {"ember_truffle": 3, "clover_biscuit": 1, "dreamcap_tea": 1, "midnight_macaron": 1}, "The tale rehearsal has one of each treat, and takes none away")
	check(not MoonTales.new(seeded, MoonCatalog.new()).record().active.has("button_table"), "The tale rehearsal starts before Button's first line")
	# Restarting clears one profile and its sidecars, and nothing else.
	var folder := "user://playtest-reset-check"
	DirAccess.make_dir_recursive_absolute(folder)
	var present := ["playtest-fresh.json", "playtest-fresh.json.bak", "playtest-fresh.json.tmp", "playtest-fresh.json.v1-original", "playtest-fresh.json.damaged-12", "playtest-established.json", "playtest-established.json.bak", "playtest-fresh.jsonx", "moonburrow.json", "moonburrow.json.bak"]
	for name in present:
		var file := FileAccess.open(folder + "/" + name, FileAccess.WRITE)
		file.store_string(name)
		file.close()
	var removed: PackedStringArray = entry.clear_profile("playtest-fresh.json", folder)
	var left := Array(DirAccess.get_files_at(folder))
	left.sort()
	check(removed.size() == 5, "The fresh profile and its four sidecars go: " + str(removed))
	check(left == ["moonburrow.json", "moonburrow.json.bak", "playtest-established.json", "playtest-established.json.bak", "playtest-fresh.jsonx"], "Every other file stays: " + str(left))
	for name in left: DirAccess.remove_absolute(folder + "/" + name)
	DirAccess.remove_absolute(folder)
	# The first tap only asks.
	var again := Button.new()
	entry.add_child(again)
	var had := FileAccess.file_exists(entry.FRESH)
	entry.restart(entry.FRESH, again)
	check(again.text.contains("again") and FileAccess.file_exists(entry.FRESH) == had, "A first tap on Restart asks and erases nothing")
	print("PLAYTEST ENTRY: %d checks; %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
