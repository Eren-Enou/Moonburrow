extends SceneTree

# Personal expression in the existing room: compare lights before choosing
# one, see whose favourite a treasure is, hear who is delighted when you
# place it, and see how many treasures are out or put away.

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func settle() -> void:
	for frame in 4:
		await process_frame

func run() -> void:
	var path := "user://test-sanctuary-expression.json"
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(path + suffix)
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = path
	root.add_child(app)
	await settle()
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.audio.stop_all()
	app.close_overlay()
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button", "velvet", "cinder"]
	app.state.value.owned_decor = ["velvet_cushion", "cozy_lantern", "patchwork_rug"]
	app.state.value.placements = {}
	app.store.save(app.state)
	app.show_page("Decor", true)
	await settle()
	var tally := app.content.find_child("TreasureTally", true, false) as Label
	check(tally != null and tally.text.contains("3 treasures kept") and tally.text.contains("3 put away"), "Decor says how many treasures are out and put away: " + (tally.text if tally else "none"))
	# Lights: compare without changing anything.
	var before: String = app.state.value.get("atmosphere", "")
	(app.content.find_child("Section_lights", true, false) as Button).pressed.emit()
	await settle()
	(app.content.find_child("CompareLights", true, false) as Button).pressed.emit()
	await settle()
	check(app.overlay.find_child("LightsDialog", true, false) != null and app.overlay.find_child("PreviewRoom", true, false) != null, "Compare shows the room in a light")
	(app.overlay.find_child("PreviewLight_candlelit", true, false) as Button).pressed.emit()
	await settle()
	var showing := app.overlay.find_child("LightShowing", true, false) as Label
	check(showing != null and showing.text.begins_with("Candlelit"), "Switching the preview shows candlelight")
	check(app.overlay.find_children("*", "Label", true, false).any(func(node: Node) -> bool: return (node as Label).text.contains("Button")), "The preview says Button loves candlelight")
	check(str(app.state.value.get("atmosphere", "")) == before, "Previewing a light changes nothing")
	(app.overlay.find_child("UseLight", true, false) as Button).pressed.emit()
	await settle()
	check(app.state.value.atmosphere == "candlelit" and MoonSaveStore.new(app.catalog, path).load_state().value.atmosphere == "candlelit", "Use this light chooses and saves it")
	# Treasures and the friends who love them.
	app.show_page("Decor", true)
	await settle()
	var nook: Dictionary = app.catalog.section("slots").filter(func(slot: Dictionary) -> bool: return "cushion" in slot.categories)[0]
	app.sanctuary_view.open_nook(nook.id, "velvet_cushion")
	await settle()
	var admirers := app.overlay.find_child("NookAdmirers", true, false) as Label
	check(admirers != null and admirers.text.contains("Velvet"), "The nook says the velvet cushion is Velvet's favourite: " + (admirers.text if admirers else "none"))
	(app.overlay.find_child("ConfirmNook", true, false) as Button).pressed.emit()
	await settle()
	check(app.status.contains("Velvet") and app.status.contains("delighted"), "Placing it says Velvet is delighted: " + app.status)
	check(app.state.value.placements.get(nook.id, "") == "velvet_cushion", "The cushion is placed")
	print("SANCTUARY EXPRESSION: %d checks; %d failures" % [checks, failures])
	app.audio.stop_all()
	app.queue_free()
	await settle()
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(path + suffix)
	quit(1 if failures > 0 else 0)
