extends Control
## Staged into an isolated QA project only; excluded from normal gift exports.
## Reports a hash of the committed file. Never writes/grants/resets game state.

var app: Control
var elapsed := 0.0
var previous_signature := ""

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
		# Small synthetic-fixture summary; full state is covered by the hashes.
		for key in ["version", "dust", "familiars", "recipes", "milestones", "owned_decor", "placements", "tutorial", "settings", "inventory", "offerings"]:
			event[key] = saved.get(key)
		event["board_occupied"] = 30 - saved.get("board", []).count("")
	var signature := JSON.stringify(event, "", true)
	if signature != previous_signature:
		previous_signature = signature
		print("MOONBURROW_QA_ORACLE " + signature)
