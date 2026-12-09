extends SceneTree

var app: Control
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func find_button(node: Node, text: String) -> Button:
	if node is Button and (node.text == text or node.name == text):
		return node
	for child in node.get_children():
		var result := find_button(child, text)
		if result:
			return result
	return null

func tap(control: Control, touch: bool = false) -> void:
	if not control:
		failures += 1
		printerr("FAIL: input target missing")
		return
	var ancestor := control.get_parent()
	while ancestor:
		if ancestor is ScrollContainer:
			ancestor.ensure_control_visible(control)
			break
		ancestor = ancestor.get_parent()
	await process_frame
	await process_frame
	# Input.parse_input_event receives window pixels; controls use the logical
	# canvas. Include project stretching when testing non-design dimensions.
	var point := root.get_stretch_transform() * control.get_global_rect().get_center()
	if touch:
		var press := InputEventScreenTouch.new()
		press.index = 0
		press.position = point
		press.pressed = true
		Input.parse_input_event(press)
		await process_frame
		var release := InputEventScreenTouch.new()
		release.index = 0
		release.position = point
		release.pressed = false
		Input.parse_input_event(release)
	else:
		var motion := InputEventMouseMotion.new()
		motion.position = point
		Input.parse_input_event(motion)
		var press := InputEventMouseButton.new()
		press.position = point
		press.button_index = MOUSE_BUTTON_LEFT
		press.pressed = true
		Input.parse_input_event(press)
		await process_frame
		var release := InputEventMouseButton.new()
		release.position = point
		release.button_index = MOUSE_BUTTON_LEFT
		release.pressed = false
		Input.parse_input_event(release)
	await process_frame
	await process_frame

func run() -> void:
	root.size = Vector2i(540, 960)
	if "--tall" in OS.get_cmdline_user_args():
		root.size = Vector2i(432, 960)
	elif "--wide" in OS.get_cmdline_user_args():
		root.size = Vector2i(600, 800)
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-input.json"
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(app.save_path + suffix)
	root.add_child(app)
	await process_frame
	await tap(find_button(app, "Become the Keeper"))
	# The first-Keeper choice is optional; this test covers the merge loop.
	await tap(find_button(app, "Decide later"))
	# The opening ends at home; the small wish leads to the board.
	await tap(find_button(app, "Follow the trail"))
	await tap(find_button(app, "Forage +1"))
	await tap(find_button(app, "Forage +1"))
	if app.state.value.board.count("botanical_1") != 2:
		failures += 1
		printerr("FAIL: two pointer taps must create exactly two ingredients")
	# Touching a tier label must still select the ingredient underneath it.
	await tap(app.content.find_child("Tile0", true, false).get_node("Tier"), true)
	await tap(app.content.find_child("Tile1", true, false), true)
	await tap(app.content.find_child("Tile1", true, false))
	await tap(find_button(app, "Store"))
	await tap(find_button(app, "Craft"))
	await tap(find_button(app, "Brew offering"))
	await tap(find_button(app, "Place at the altar"))
	if "button" not in app.state.value.familiars or app.state.value.board[0] != "" or app.state.value.board[1] != "" or int(app.state.value.tutorial) != 6:
		failures += 1
		printerr("FAIL: pointer/touch first loop did not discover Button correctly")
	print("INPUT TEST: %d failures; first loop via window mouse/touch events at %dx%d" % [failures, root.size.x, root.size.y])
	app.audio.stop_all()
	# Let the audio thread release playback resources even in fast headless runs.
	await create_timer(0.1).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
