extends Control
## Staged into an isolated QA project only; excluded from normal gift exports.
## Reports a hash of the committed file. Never writes/grants/resets game state.

var app: Control
var elapsed := 0.0
var previous_signature := ""
var sequence := 0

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
		legacy.version = 1.0
		event["legacy_semantic_sha256"] = JSON.stringify(legacy, "", true).sha256_text()
		if FileAccess.file_exists(path + ".v1-original"):
			event["v1_original_byte_sha256"] = FileAccess.get_file_as_string(path + ".v1-original").sha256_text()
		event["atelier"] = saved.get("atelier")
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

func visible_controls() -> Array:
	# Read-only fixture diagnostics for real ADB input, never direct game commands.
	var controls: Array = []
	var scope: Control = app.overlay if is_instance_valid(app.overlay) else app
	var transform := get_viewport().get_stretch_transform()
	for node in scope.find_children("*", "Control", true, false):
		if not (node is BaseButton or node is LineEdit) or not node.is_visible_in_tree(): continue
		var rect: Rect2 = node.get_global_rect()
		var visible := Rect2(Vector2.ZERO, app.size)
		var parent: Node = node.get_parent()
		while parent:
			if parent is ScrollContainer: visible = visible.intersection(parent.get_global_rect())
			parent = parent.get_parent()
		if not visible.grow(-4).has_point(rect.get_center()): continue
		var center: Vector2 = transform * rect.get_center()
		controls.append({"name": str(node.name), "text": node.text if node is Button or node is LineEdit else node.tooltip_text,
			"x": roundi(center.x), "y": roundi(center.y), "enabled": not node.disabled if node is BaseButton else true})
		if controls.size() >= 96: break
	return controls
