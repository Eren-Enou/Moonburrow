extends Control
## Staged into an isolated QA project only; excluded from normal gift exports.
## Reports a hash of the committed file. Never writes/grants/resets game state.

var app: Control
var elapsed := 0.0
var previous_signature := ""
var sequence := 0
var keeper_review_index := 0
var keeper_compare := false

func _ready() -> void:
	if not OS.has_feature("moonburrow_qa") or OS.is_debug_build():
		push_error("Release QA entry requires the isolated release export feature")
		get_tree().quit(1)
		return
	app = preload("res://scenes/main.tscn").instantiate()
	add_child(app)
	report_committed_file()

func _process(delta: float) -> void:
	if not is_instance_valid(app):
		return
	if app.page == "Home" and not is_instance_valid(app.overlay) and not app.action_bar.find_child("ReviewKeeperArt", true, false):
		var review := MoonUI.button("Keeper art pilot · QA only", open_keeper_review)
		review.name = "ReviewKeeperArt"
		app.action_bar.add_child(review)
	elapsed += delta
	if elapsed >= 0.5:
		elapsed = 0.0
		report_committed_file()

func report_committed_file() -> void:
	var path: String = app.save_path
	var event: Dictionary = {"has_save": false, "engine_debug": OS.is_debug_build()}
	if FileAccess.file_exists(path):
		var text := FileAccess.get_file_as_string(path)
		var saved: Variant = JSON.parse_string(text)
		if not saved is Dictionary:
			push_error("Release QA cannot parse committed save")
			return
		event["has_save"] = true
		event["semantic_sha256"] = JSON.stringify(saved, "", true).sha256_text()
		event["byte_sha256"] = text.sha256_text()
		var legacy: Dictionary = saved.duplicate(true)
		legacy.erase("atelier")
		legacy.erase("wander")
		legacy.erase("journal")
		legacy.erase("atmosphere")
		legacy.version = 1.0
		event["legacy_semantic_sha256"] = JSON.stringify(legacy, "", true).sha256_text()
		for source_version in [1, 2, 3]:
			var original := path + ".v%d-original" % source_version
			if FileAccess.file_exists(original):
				event["v%d_original_byte_sha256" % source_version] = FileAccess.get_file_as_string(original).sha256_text()
		for draft_name in ["atelier-draft", "keeper-draft"]:
			event[draft_name.replace("-", "_") + "_present"] = FileAccess.file_exists(path + "." + draft_name)
		event["atelier"] = saved.get("atelier")
		# Creative sanctuary sections (schema v4, M1–M6).
		for key in ["wander", "journal", "atmosphere"]:
			event[key] = saved.get(key)
		# Small synthetic-fixture summary; full state is covered by the hashes.
		for key in ["version", "dust", "board", "familiars", "recipes", "milestones", "owned_decor", "placements", "tutorial", "settings", "inventory", "offerings"]:
			event[key] = saved.get(key)
		event["board_occupied"] = 30 - saved.get("board", []).count("")
	event["page"] = app.page
	var resident := app.find_child("CuriousCat", true, false)
	if resident and resident.is_visible_in_tree(): event["resident_phase"] = resident.phase
	event["ui"] = visible_controls()
	var signature := JSON.stringify(event, "", true)
	if signature != previous_signature:
		previous_signature = signature
		sequence += 1
		var encoded := Marshalls.raw_to_base64(signature.to_utf8_buffer())
		var count := ceili(encoded.length() / 700.0)
		for index in count:
			print("MOONBURROW_QA_CHUNK %d %d %d %s" % [sequence, index, count, encoded.substr(index * 700, 700)])

func open_keeper_review() -> void:
	# Isolated visual study, never an unfinished gift feature or a save grant.
	var registry := MoonKeeperCatalog.new()
	var look: Dictionary = registry.data.review_looks[keeper_review_index]
	var box: VBoxContainer = app.dialog("Keeper artwork pilot · %d / %d" % [keeper_review_index + 1, registry.data.review_looks.size()])
	box.add_child(MoonUI.label(look.name, 27, MoonUI.GOLD))
	box.add_child(MoonUI.label("Original AI-assisted SVG study. Artwork preview only; no Keeper is saved or unlocked.", 17))
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 420
	box.add_child(row)
	for index in (2 if keeper_compare else 1):
		var portrait := MoonKeeperPortrait.new()
		portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		portrait.name = "KeeperPilotPortrait%d" % index
		row.add_child(portrait)
		var appearance: Dictionary = look.appearance.duplicate(true)
		if keeper_compare:
			appearance.colors.hair_primary = registry.data.palettes["teal" if index == 0 else "rose"].duplicate()
			appearance.colors.hair_secondary = registry.data.palettes["lilac" if index == 0 else "ink"].duplicate()
			appearance.colors.eye_left = registry.data.palettes["amber" if index == 0 else "forest"].duplicate()
		portrait.set_appearance(appearance)
	var controls := HBoxContainer.new()
	box.add_child(controls)
	var previous := MoonUI.button("Previous", keeper_review_step.bind(-1))
	previous.name = "KeeperPilotPrevious"
	controls.add_child(previous)
	var next := MoonUI.button("Next", keeper_review_step.bind(1))
	next.name = "KeeperPilotNext"
	controls.add_child(next)
	var compare := MoonUI.button("One portrait" if keeper_compare else "Compare isolated colors", toggle_keeper_compare)
	compare.name = "KeeperPilotCompare"
	box.add_child(compare)

func keeper_review_step(direction: int) -> void:
	keeper_review_index = posmod(keeper_review_index + direction, MoonKeeperCatalog.new().data.review_looks.size())
	open_keeper_review()

func toggle_keeper_compare() -> void:
	keeper_compare = not keeper_compare
	open_keeper_review()

func visible_controls() -> Array:
	# Read-only fixture diagnostics for real ADB input, never direct game commands.
	var controls: Array = []
	var scope: Control = app.overlay if is_instance_valid(app.overlay) else app
	var transform := get_viewport().get_stretch_transform()
	for node in scope.find_children("*", "Control", true, false):
		if not (node is BaseButton or node is LineEdit or node is TextEdit) or not node.is_visible_in_tree(): continue
		var rect: Rect2 = node.get_global_rect()
		var visible := Rect2(Vector2.ZERO, app.size)
		var parent: Node = node.get_parent()
		while parent:
			if parent is ScrollContainer: visible = visible.intersection(parent.get_global_rect())
			parent = parent.get_parent()
		if not visible.grow(-4).has_point(rect.get_center()): continue
		var center: Vector2 = transform * rect.get_center()
		controls.append({"name": str(node.name), "text": node.text if node is Button or node is LineEdit or node is TextEdit else node.tooltip_text,
			"x": roundi(center.x), "y": roundi(center.y), "enabled": not node.disabled if node is BaseButton else true})
		if controls.size() >= 96: break
	return controls
