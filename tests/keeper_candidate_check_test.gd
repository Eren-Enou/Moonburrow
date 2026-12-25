extends SceneTree

# The candidate acceptance check (tools/keeper_candidate.gd) on controlled
# fixtures: the live catalogue, a stand-in repaint behind the same IDs, a
# candidate missing a shipped piece, and a candidate whose art is outside the
# project. READY must need every criterion to pass; nothing is waived.

const SAVE := "user://test-candidate-check.json"

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	call_deferred("run")

func status(report: Dictionary, id: String) -> String:
	for item in report.criteria:
		if item.id == id: return item.status
	return "missing"

func evaluate(candidate: Dictionary, art_root: String = "", saves: Array = [], ships_with: Dictionary = {}) -> Dictionary:
	return preload("res://tools/keeper_candidate.gd").new().evaluate(candidate, art_root, saves, ships_with)

func run() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp"]: DirAccess.remove_absolute(SAVE + suffix)
	# A save with a Keeper and a saved outfit, written by the real app.
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	app.close_overlay()
	await process_frame
	var look: Dictionary = app.atelier.keepers.default_appearance()
	check(app.atelier.save_keeper("", "Candidate", "", look).ok, "A Keeper is saved for the check")
	check(app.atelier.save_outfit("Rail", look).ok, "An outfit is saved for the check")
	app.queue_free()
	await process_frame
	var saves := [ProjectSettings.globalize_path(SAVE)]
	var live: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits.json"))

	var same := evaluate(live, "", saves)
	check(same.ready, "The live catalogue with a real save is READY: " + str(same.verdict))
	for id in ["C1", "C2", "C3", "C4", "C5", "C6", "C7", "C8", "C9", "C10", "C11"]:
		check(status(same, id) == "pass", "Live catalogue passes " + id)

	var without_saves := evaluate(live)
	check(not without_saves.ready and status(without_saves, "C7") == "not run", "With no saves given it is not READY; a criterion that did not run is never a pass")

	# Art behind the same IDs: names change and layers re-order.
	var painted: Dictionary = live.duplicate(true)
	for part in painted.parts:
		part.name = str(part.name) + " (painted)"
		part.layers.reverse()
	check(evaluate(painted, "", saves).ready, "A repaint behind the same IDs is READY")

	# New art beside an older drawing: fine to look at, never ready.
	var mixed: Dictionary = live.duplicate(true)
	for layer in mixed.parts[0].layers: layer.art = "res://assets/keepers/pilot-v2/" + str(layer.art).get_file()
	var borrowed := evaluate(mixed, "", saves)
	check(not borrowed.ready and status(borrowed, "C11") == "fail" and borrowed.facts.stand_ins.size() == (live.bases + live.parts).filter(func(item: Dictionary) -> bool: return not item.layers.is_empty()).size() - 1 and str(mixed.parts[0].id) not in borrowed.facts.stand_ins, "Pieces that still borrow the older drawing are named, and it is not ready")

	# Art in another folder leaves the live folder unused, so it would ship for
	# nothing, unless the live game is exported beside it (the playtest).
	# (Every file of the live pack, makeup and masks included, moves.)
	var live_folder := "res://assets/keepers/" + str(live.parts[0].layers[0].art).trim_prefix("res://assets/keepers/").get_slice("/", 0)
	var moved: Dictionary = JSON.parse_string(JSON.stringify(live).replace(live_folder + "/", "res://assets/keepers/pilot-v2/"))
	var unused := live_folder + " is unused but would ship"
	var alone: Array = evaluate(moved, "", saves).criteria.filter(func(item: Dictionary) -> bool: return item.id == "C10")[0].details
	var beside: Array = evaluate(moved, "", saves, live).criteria.filter(func(item: Dictionary) -> bool: return item.id == "C10")[0].details
	check(unused in alone, "Alone, a candidate that leaves the live art unused is told it would ship: " + str(alone))
	check(unused not in beside, "Exported beside the live game, the live art is in use: " + str(beside))

	# A shipped piece missing: every dependent criterion fails, nothing waived.
	# (The piece is one the live default wears, so the saved Keeper wears it too.)
	var worn := str(live.default_appearance.parts.eyes)
	var missing: Dictionary = live.duplicate(true)
	missing.parts = missing.parts.filter(func(part: Dictionary) -> bool: return part.id != worn)
	missing.default_appearance.parts.erase("eyes")
	var gap := evaluate(missing, "", saves)
	check(not gap.ready, "A candidate missing a shipped piece is NOT READY")
	check(status(gap, "C2") == "fail" and status(gap, "C6") == "fail" and status(gap, "C7") == "fail", "It fails the replacement check, the live default and the saved Keeper")
	var gap_lines: Array = gap.criteria.filter(func(item: Dictionary) -> bool: return item.id == "C2")[0].details
	check(gap_lines.any(func(line: String) -> bool: return line.contains(worn)), "The gap names the missing piece")

	# Art kept outside the project cannot prove import settings, composition
	# or exports, so it is never READY however good it is.
	var outside := evaluate(live, ProjectSettings.globalize_path("res://"), saves)
	check(status(outside, "C4") == "pass", "Files outside the project are still checked for content")
	check(not outside.ready and status(outside, "C5") == "not run" and status(outside, "C8") == "not run" and status(outside, "C10") == "not run", "Outside art is NOT READY until copied in and checked")

	# Makeup is art too: present and registered, wherever the files are kept.
	# (Measured from the catalogue without its own makeup, then with one kind.)
	var bare: Dictionary = live.duplicate(true)
	bare.erase("cosmetics")
	for review in bare.review_looks: review.appearance.erase("cosmetics")
	var bare_outside := evaluate(bare, ProjectSettings.globalize_path("res://"), saves)
	var made_up: Dictionary = bare.duplicate(true)
	var soft: String = ""
	for part in live.parts:
		if part.slot == "eyes" and soft.is_empty() and not part.layers.is_empty(): soft = part.layers[0].art
	made_up.cosmetics = {"shadow": {"name": "Eyeshadow", "order": 71.5, "tint": "multiply", "default_color": [0.3, 0.2, 0.3, 1.0], "styles": [{"id": "wash", "name": "Wash", "art": soft}]}}
	var folder := ProjectSettings.globalize_path("res://")
	var fitted := evaluate(made_up, folder, saves)
	check(status(fitted, "C3") == "pass" and status(fitted, "C4") == "pass", "Makeup kept outside the project is found there")
	check(int(fitted.facts.worst_keeper_layers) == int(bare_outside.facts.worst_keeper_layers) + 1, "Makeup counts towards a Keeper's memory")
	made_up.cosmetics.shadow.styles[0].art = "res://assets/keepers/nowhere.png"
	check(status(evaluate(made_up, folder, saves), "C4") == "fail", "Missing makeup outside the project is caught")
	check(status(evaluate(made_up, "", saves), "C3") == "fail", "Missing makeup inside the project is caught")

	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp"]: DirAccess.remove_absolute(SAVE + suffix)
	print("KEEPER CANDIDATE CHECK: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
