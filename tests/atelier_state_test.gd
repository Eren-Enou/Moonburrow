extends SceneTree

class FailingStore extends MoonSaveStore:
	func save(_state: MoonState) -> bool:
		return false

var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	var catalog := MoonCatalog.new()
	var path := "user://test-atelier-state.json"
	for suffix in ["", ".bak", ".tmp", ".v1-original"]: DirAccess.remove_absolute(path + suffix)
	var original := FileAccess.get_file_as_string("res://tests/fixtures/android_complete_v1.json")
	FileAccess.open(path, FileAccess.WRITE).store_string(original)
	var store := MoonSaveStore.new(catalog, path)
	var state := store.load_state()
	var domain := MoonAtelier.new(state, store)
	var registry := domain.registry
	check(state.value.version == MoonState.VERSION and store.valid(state.value), "Complete physical-v1 migrates directly to the current schema in memory")
	check(FileAccess.get_file_as_string(path) == original, "Opening does not rewrite source")
	var saved := domain.save_design("", "Juniper ☾", registry.default_appearance())
	check(saved.ok, "New character committed")
	var first: String = saved.id
	check(FileAccess.get_file_as_string(path + ".v1-original") == original, "Immutable exact-v1 backup exists before first replacement")
	var second: String = domain.duplicate_design(first).id
	check(first != second and state.value.atelier.designs.size() == 2, "Independent design identities")
	var before := state.value.duplicate(true)
	var draft: Dictionary = domain.design(first).appearance
	draft.primary = registry.data.palettes[3].rgba.duplicate()
	draft.base = "lop"
	check(state.value == before, "Draft mutation cannot change either committed character")
	check(domain.display(first, "button").ok, "Explicit linked guest display")
	check(domain.save_design(first, "Juniper", draft).ok, "Edit commits without retargeting display")
	check(domain.design(second).appearance.base == "upright", "Duplicate keeps independent appearance")
	check(state.value.atelier.displays.button == first, "Display retains linked identity")
	var failing := MoonAtelier.new(state, FailingStore.new(catalog, path))
	before = state.value.duplicate(true)
	check(not failing.delete_design(first).ok and state.value == before, "Failed delete preserves design and display")
	check(not failing.save_design(first, "Lost edit", registry.default_appearance()).ok and state.value == before, "Failed edit preserves committed memory")
	check(domain.pin("moon_pendant").ok, "Optional project persists")
	state.value.inventory["botanical_2"] = 1
	state.value.inventory["mineral_2"] = 1
	before = state.value.duplicate(true)
	check(not failing.craft("moon_pendant").ok and state.value == before, "Failed unlock cannot consume materials or remove pin")
	check(domain.craft("moon_pendant").ok, "Normal resources unlock earned part")
	check(state.value.atelier.project == "" and state.value.inventory.botanical_2 == 0 and state.value.inventory.mineral_2 == 0, "Unlock spends exactly once and clears completed pin")
	before = state.value.duplicate(true)
	check(not domain.craft("moon_pendant").ok and state.value == before, "Repeated unlock spends nothing")
	for id in [first, second]:
		var appearance: Dictionary = domain.design(id).appearance
		appearance.parts.neck = "moon_pendant"
		check(domain.save_design(id, domain.design(id).name, appearance).ok, "Earned accessory reusable across designs")
	check(domain.delete_design(first).ok and state.value.atelier.displays.is_empty(), "Delete clears references atomically")
	check(domain.design(second).appearance.parts.neck == "moon_pendant", "Delete does not revoke ownership or other designs")
	check(FileAccess.get_file_as_string(path + ".v1-original") == original, "Many later writes never rotate original migration bytes")
	check(store.load_state().value == JSON.parse_string(JSON.stringify(state.value)), "Complete new state survives reload with JSON numeric normalization")
	var legacy: Dictionary = JSON.parse_string(original)
	for key in ["familiars", "new_familiars", "owned_decor", "placements", "milestones", "recipes", "board", "offerings", "dust", "settings", "tutorial"]:
		check(state.value[key] == legacy[key], "Legacy field preserved: " + key)
	for field in ["designs", "unlocked", "displays", "project", "resident"]:
		var bad := state.value.duplicate(true)
		bad.atelier[field] = null
		check(not store.valid(bad), "Malformed Atelier section refused: " + field)
	var bad := state.value.duplicate(true)
	bad.atelier.designs.append(bad.atelier.designs[0].duplicate(true))
	check(not store.valid(bad), "Duplicate instance rejected")
	bad = state.value.duplicate(true)
	bad.atelier.displays.button = "orphan"
	check(not store.valid(bad), "Dangling display rejected")
	bad = state.value.duplicate(true)
	bad.atelier.unlocked = []
	check(not store.valid(bad), "Unowned committed cosmetic rejected")
	# A blocked immutable-backup path must keep primary and live state untouched.
	var blocked := "user://test-atelier-backup-blocked.json"
	for suffix in ["", ".bak", ".tmp", ".v1-original"]: DirAccess.remove_absolute(blocked + suffix)
	FileAccess.open(blocked, FileAccess.WRITE).store_string(original)
	FileAccess.open(blocked + ".v1-original", FileAccess.WRITE).store_string("different existing bytes")
	var blocked_store := MoonSaveStore.new(catalog, blocked)
	var blocked_state := blocked_store.load_state()
	before = blocked_state.value.duplicate(true)
	check(not MoonAtelier.new(blocked_state, blocked_store).save_design("", "No loss", registry.default_appearance()).ok, "Conflicting migration backup fails closed")
	check(FileAccess.get_file_as_string(blocked) == original and blocked_state.value == before, "Failed migration write preserves source and memory")
	print("ATELIER STATE: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
