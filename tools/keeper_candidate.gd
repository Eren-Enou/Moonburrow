extends RefCounted

# Objective acceptance criteria for a candidate Keeper catalogue (M7),
# before anyone copies it over content/keeper_portraits.json. Reads only;
# never writes content, saves or art. Used by tools/keeper_candidate_check.gd
# (command line) and tests/keeper_candidate_check_test.gd.
#
# Each criterion is "pass", "fail" or "not run" (with the reason). The verdict
# is READY only when every criterion passed: a criterion that could not run
# is never counted as a pass, and no gap is waived.

# A 4:5 layer at the 512 px import cap, for art not imported here yet.
const CAPPED_BYTES := 410 * 512 * 4
const WORST_KEEPER_MIB := 40.0

var report := {"criteria": [], "facts": {}}

func add(id: String, title: String, status: String, details: Variant = []) -> void:
	report.criteria.append({"id": id, "title": title, "status": status, "details": details})

# `candidate`: the catalogue dictionary. `art_root`: where its res:// paths
# live when it is not yet inside this project ("" = this project). `saves`:
# save files that must stay loadable under it. `ships_with`: another catalogue
# exported beside it (the isolated playtest carries the live game too), whose
# art is therefore in use as well; empty when judging a live switch.
func evaluate(candidate: Dictionary, art_root: String = "", saves: Array = [], ships_with: Dictionary = {}) -> Dictionary:
	var live: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits.json"))
	var pack := MoonKeeperPackCheck.new()
	var remapped := relocated(candidate, art_root)
	var in_project := art_root.is_empty()
	report.facts.bases = candidate.get("bases", []).size()
	report.facts.parts = candidate.get("parts", []).size()
	report.facts.art_root = art_root if not in_project else "res:// (this project)"

	var unknown := MoonKeeperPackCheck.unsupported_fields(candidate)
	add("C1", "Uses only fields the app reads", "pass" if unknown.is_empty() else "fail", Array(unknown))

	var gaps := pack.check_replacement(live, candidate)
	add("C2", "Replacement check against the live catalogue: 0 gaps (IDs, slots, ownership, bases, palettes, patterns, channels, hair-pattern layers, exclusions)", "pass" if gaps.is_empty() else "fail", Array(gaps))

	var catalog := MoonKeeperCatalog.new()
	catalog.data = remapped
	# Makeup paths must be res:// in a catalogue, so outside the project they
	# are validated as written; whether those files exist is C4's question.
	if not in_project and candidate.has("cosmetics"): catalog.data.cosmetics = candidate.cosmetics
	var invalid: Array = Array(catalog.validate()).filter(func(line: String) -> bool: return in_project or not line.begins_with("Missing cosmetic art: "))
	add("C3", "The catalogue validates (structure, layers, dye-mask references)", "pass" if invalid.is_empty() else "fail", invalid)

	var files := pack.check(relocated(candidate, art_root))
	add("C4", "Every layer and mask file: present, decodable, registered, grayscale where tinted, masks exact and opaque", "pass" if files.is_empty() else "fail", Array(files))

	if in_project:
		var caps := pack.check_import_caps(remapped)
		add("C5", "Import settings: 512 px cap; masks lossless, no mipmaps, never VRAM", "pass" if caps.is_empty() else "fail", Array(caps))
	else:
		add("C5", "Import settings", "not run", ["Art is outside this project; import settings are checked after it is copied in (procedure step 3)."])

	# Everything a player can have saved, under the candidate.
	var entitlements: Array = []
	for part in live.parts:
		if not str(part.entitlement).is_empty() and part.entitlement not in entitlements: entitlements.append(part.entitlement)
	var wardrobe := MoonWardrobe.new(MoonState.new(), MoonCatalog.new())
	# The live default is what every Keeper made so far started from.
	var looks: Array = [["live default", live.default_appearance], ["candidate default", catalog.default_appearance()]]
	for item in wardrobe.data.looks: looks.append(["look " + str(item.id), wardrobe.apply(catalog.default_appearance(), item)])
	for item in live.review_looks: looks.append(["review " + str(item.name), item.appearance])
	var refused: Array = []
	for entry in looks:
		if not catalog.valid_appearance(entry[1], entitlements, true): refused.append(entry[0])
	add("C6", "The default, every wardrobe look and every review look stay valid (%d)" % looks.size(), "pass" if refused.is_empty() else "fail", refused)

	add_saves(candidate, saves)

	# Composition through the real portrait: no fallback, no missing art.
	if in_project:
		var failed: Array = []
		var previous: Dictionary = MoonKeeperCatalog.shared
		for entry in looks:
			var view := MoonKeeperPortrait.new()
			view.registry.data = remapped
			view.set_appearance(entry[1])
			var missing := 0
			for layer in view.canvas.get_children():
				if not ResourceLoader.exists(str(layer.get_meta("source_art", ""))): missing += 1
			if view.get_meta("fallback", false) or view.canvas.get_child_count() == 0 or missing > 0:
				failed.append("%s (fallback %s, %d layers, %d missing)" % [entry[0], view.get_meta("fallback", false), view.canvas.get_child_count(), missing])
			view.free()
		MoonKeeperCatalog.shared = previous
		add("C8", "Every look composes through MoonKeeperPortrait without fallback or missing art", "pass" if failed.is_empty() else "fail", failed)
	else:
		add("C8", "Composition through the game renderer", "not run", ["Needs the art inside this project (procedure step 3)."])

	add_memory(remapped, looks, catalog, in_project)
	if in_project: add_exports(remapped, ships_with)
	else: add("C10", "Exports ship exactly the art in use", "not run", ["Checked after the art is copied in (procedure step 3)."])

	add_stand_ins(live, candidate)

	var failing: int = report.criteria.filter(func(item: Dictionary) -> bool: return item.status == "fail").size()
	var waiting: int = report.criteria.filter(func(item: Dictionary) -> bool: return item.status == "not run").size()
	report.verdict = "READY for developer approval review" if failing == 0 and waiting == 0 else "NOT READY: %d failing, %d not run" % [failing, waiting]
	report.ready = failing == 0 and waiting == 0
	return report

# Saves: each must load under the live catalogue (else the check proves
# nothing) and still load under the candidate. Read only.
func add_saves(candidate: Dictionary, saves: Array) -> void:
	if saves.is_empty():
		add("C7", "Given player saves stay loadable", "not run", ["No save files given. Pass copies of real saves (never the phone's originals)."])
		return
	var previous: Dictionary = MoonKeeperCatalog.shared
	var problems: Array = []
	for path in saves:
		var store := MoonSaveStore.new(MoonCatalog.new(), "user://candidate-check-unused.json")
		var data: Variant = store.read_file(path)
		if not store.valid_source(data):
			problems.append("%s: not a valid save under the live catalogue" % path)
			continue
		MoonKeeperCatalog.shared = candidate
		var swapped := MoonSaveStore.new(MoonCatalog.new(), "user://candidate-check-unused.json")
		if not swapped.valid_source(data): problems.append("%s: refused under the candidate" % path)
		MoonKeeperCatalog.shared = previous
	add("C7", "Given player saves stay loadable (%d)" % saves.size(), "pass" if problems.is_empty() else "fail", problems)

# What one layer holds in memory once imported: its real imported size here,
# or the import cap for art kept elsewhere.
func layer_bytes(path: String, in_project: bool) -> int:
	if not in_project or not ResourceLoader.exists(path): return CAPPED_BYTES
	var texture := load(path) as Texture2D
	return texture.get_width() * texture.get_height() * 4 if texture != null else CAPPED_BYTES

# Texture memory of distinct layer files, at their imported size.
func add_memory(data: Dictionary, looks: Array, catalog: MoonKeeperCatalog, in_project: bool) -> void:
	var all := {}
	for section in ["bases", "parts"]:
		for item in data.get(section, []):
			for contribution in item.layers:
				all[contribution.art] = true
				for mask in contribution.get("dye_masks", {}).values(): all[mask] = true
	for file in MoonKeeperPackCheck.cosmetic_files(data): all[file.path] = true
	var whole := 0
	for path in all:
		all[path] = layer_bytes(path, in_project)
		whole += all[path]
	# Looks carry no makeup, so allow for one file of every kind on top.
	var makeup := 0
	for kind in data.get("cosmetics", {}):
		if not data.cosmetics[kind].get("styles", []).is_empty(): makeup += 1
	var worst := 0
	var worst_bytes := 0
	var worst_name := ""
	for entry in looks:
		if not catalog.valid_appearance(entry[1], [], true): continue
		var used := {}
		for contribution in catalog.layers(entry[1]):
			used[contribution.art] = true
			var mask := MoonKeeperCatalog.dye_mask_path(contribution, entry[1].hair_pattern)
			if not mask.is_empty(): used[mask] = true
		var bytes := 0
		for path in used: bytes += int(all.get(path, CAPPED_BYTES))
		if bytes > worst_bytes:
			worst = used.size()
			worst_bytes = bytes
			worst_name = entry[0]
	worst += makeup
	var worst_mib := (worst_bytes + makeup * CAPPED_BYTES) / 1048576.0
	report.facts.distinct_files = all.size()
	report.facts.whole_catalogue_mib_estimate = snappedf(whole / 1048576.0, 0.1)
	report.facts.worst_keeper = worst_name
	report.facts.worst_keeper_layers = worst
	add("C9", "Worst single Keeper ≤ %d MiB of layers at their %s size (%.1f MiB, %d files, %s)" % [WORST_KEEPER_MIB, "imported" if in_project else "capped", worst_mib, worst, worst_name], "pass" if worst_mib <= WORST_KEEPER_MIB else "fail")

# Every art folder the candidate uses must ship; every other Keeper art
# folder must be excluded from every export preset. Art of a catalogue that is
# exported beside the candidate (`ships_with`) is in use too.
func add_exports(data: Dictionary, ships_with: Dictionary = {}) -> void:
	var used := {}
	for catalogue in [data, ships_with]:
		for section in ["bases", "parts"]:
			for item in catalogue.get(section, []):
				for contribution in item.layers: used[art_folder(contribution.art)] = true
		for file in MoonKeeperPackCheck.cosmetic_files(catalogue): used[art_folder(file.path)] = true
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	var excludes: Array = []
	for line in presets.split("\n"):
		if line.begins_with("exclude_filter="): excludes.append(line)
	var problems: Array = []
	for folder in DirAccess.get_directories_at("res://assets/keepers"):
		var path := "res://assets/keepers/" + folder
		var pattern := "assets/keepers/%s/*" % folder
		var excluded_everywhere := excludes.all(func(line: String) -> bool: return line.contains(pattern))
		var excluded_anywhere := excludes.any(func(line: String) -> bool: return line.contains(pattern))
		if used.has(path) and excluded_anywhere: problems.append(path + " is used but excluded from an export")
		if not used.has(path) and not excluded_everywhere: problems.append(path + " is unused but would ship")
	add("C10", "Exports ship exactly the Keeper art in use", "pass" if problems.is_empty() else "fail", problems)

# A new pack may borrow the live game's drawing for a piece that is not painted
# yet, so that it can be tried. It may not go live like that: two styles would
# stand side by side. A catalogue that brings no new art borrows nothing.
func add_stand_ins(live: Dictionary, candidate: Dictionary) -> void:
	var known := {}
	for section in ["bases", "parts"]:
		for item in live[section]:
			for layer in item.layers: known[art_folder(layer.art)] = true
	var fresh := false
	var borrowed: Array = []
	for section in ["bases", "parts"]:
		for item in candidate.get(section, []):
			if item.layers.any(func(layer: Dictionary) -> bool: return not known.has(art_folder(layer.art))): fresh = true
			elif not item.layers.is_empty(): borrowed.append(str(item.id))
	if not fresh: borrowed.clear()
	borrowed.sort()
	report.facts.stand_ins = borrowed
	add("C11", "No piece still borrows the live game's older drawing", "pass" if borrowed.is_empty() else "fail", borrowed)

# The folder directly under assets/keepers, which is what exports exclude.
static func art_folder(path: String) -> String:
	var inside := path.trim_prefix("res://assets/keepers/")
	return path.get_base_dir() if inside == path else "res://assets/keepers/" + inside.get_slice("/", 0)

# Candidate art kept outside the project (for example extracted read-only
# from the art branch): point its res:// paths at that folder.
func relocated(candidate: Dictionary, art_root: String) -> Dictionary:
	var copy: Dictionary = candidate.duplicate(true)
	if art_root.is_empty(): return copy
	for section in ["bases", "parts"]:
		for item in copy.get(section, []):
			for contribution in item.layers:
				contribution.art = str(contribution.art).replace("res://", art_root.trim_suffix("/") + "/")
				var masks: Variant = contribution.get("dye_masks")
				if masks is Dictionary:
					for key in masks: masks[key] = str(masks[key]).replace("res://", art_root.trim_suffix("/") + "/")
	for kind in copy.get("cosmetics", {}):
		for style in copy.cosmetics[kind].get("styles", []):
			if style.get("art") is String: style.art = str(style.art).replace("res://", art_root.trim_suffix("/") + "/")
			for field in ["art_by_eyes", "masks"]:
				for key in style.get(field, {}): style[field][key] = str(style[field][key]).replace("res://", art_root.trim_suffix("/") + "/")
	return copy
