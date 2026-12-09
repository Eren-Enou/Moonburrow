extends SceneTree

var checks := 0
var failures := 0

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: " + label)

func write_file(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _initialize() -> void:
	var catalog := MoonCatalog.new()
	var store := MoonSaveStore.new(catalog, "user://test-safety.json")
	var clean := MoonState.new().value
	for key in clean:
		var missing: Dictionary = clean.duplicate(true)
		missing.erase(key)
		if key in ["journal", "atmosphere"]:
			# Additive within v4: the first v4 builds wrote neither; loading adds them.
			check(store.valid(missing), "Accept an early v4 save without " + key)
			continue
		check(not store.valid(missing), "Reject missing " + key)
	for invalid in [-1, 0.5, "many", null, true, INF, NAN]:
		var malformed: Dictionary = clean.duplicate(true)
		malformed.dust = invalid
		check(not store.valid(malformed), "Reject malformed currency " + str(invalid))
	var malformed: Dictionary = clean.duplicate(true)
	malformed.inventory = {"botanical_1": -3}
	check(not store.valid(malformed), "Reject negative ingredient count")
	malformed = clean.duplicate(true)
	malformed.offerings = {"unknown": 2}
	check(not store.valid(malformed), "Reject unknown offering")
	malformed = clean.duplicate(true)
	malformed.familiars = ["button", "button"]
	check(not store.valid(malformed), "Reject duplicate collection entries")
	malformed = clean.duplicate(true)
	malformed.new_familiars = ["button"]
	check(not store.valid(malformed), "New flags must belong to collection")
	malformed = clean.duplicate(true)
	malformed.placements = {"wall": "crescent_mirror"}
	check(not store.valid(malformed), "Cannot load unowned decoration placement")
	malformed = clean.duplicate(true)
	malformed.settings.sfx = "loud"
	check(not store.valid(malformed), "Reject malformed audio setting")
	malformed = clean.duplicate(true)
	malformed.settings.haptics = 1
	check(not store.valid(malformed), "Reject malformed boolean setting")
	var future: Dictionary = clean.duplicate(true)
	future.version = 999
	var bytes := JSON.stringify(future)
	write_file(store.base_path, bytes)
	write_file(store.base_path + ".bak", JSON.stringify(clean))
	store.load_state()
	check(not store.writable, "Future primary save cannot be downgraded using old backup")
	check(not store.save(MoonState.new()), "Future save cannot be overwritten")
	check(FileAccess.get_file_as_string(store.base_path) == bytes, "Future save bytes preserved")
	for version in ["tomorrow", null, -1]:
		var damaged: Dictionary = clean.duplicate(true)
		damaged.version = version
		write_file(store.base_path, JSON.stringify(damaged))
		write_file(store.base_path + ".bak", "bad backup")
		var fresh_store := MoonSaveStore.new(catalog, store.base_path)
		fresh_store.load_state()
		check(not fresh_store.writable, "Malformed version fails safely: " + str(version))
		check(fresh_store.read_file(store.base_path) == JSON.parse_string(JSON.stringify(damaged)), "Malformed source preserved")
	var bad_catalog := MoonCatalog.new()
	bad_catalog.data.ingredients[0].next = "botanical_1"
	check(not bad_catalog.validate().is_empty(), "Reject cyclic merge chain")
	bad_catalog = MoonCatalog.new()
	bad_catalog.data.recipes[0].requirements = {"missing": 1}
	check(not bad_catalog.validate().is_empty(), "Reject dangling recipe reference")
	bad_catalog = MoonCatalog.new()
	bad_catalog.data.familiars[0].unlock = 8
	check(not bad_catalog.validate().is_empty(), "Reject impossible discovery dependency")
	bad_catalog = MoonCatalog.new()
	bad_catalog.data.decorations[0].category = "nowhere"
	check(not bad_catalog.validate().is_empty(), "Reject decoration without compatible slot")
	bad_catalog = MoonCatalog.new()
	bad_catalog.data.ingredients[0].id = 17
	check(not bad_catalog.validate().is_empty(), "Malformed identifier reported without crash")
	for dimensions in [[0, 80], [-1, 80], ["wide", 80], [80], null]:
		bad_catalog = MoonCatalog.new()
		bad_catalog.data.slots[0]["size"] = dimensions
		check(not bad_catalog.validate().is_empty(), "Reject invalid presentation dimensions: " + str(dimensions))
	bad_catalog = MoonCatalog.new()
	bad_catalog.data.decorations[0].erase("description")
	check(not bad_catalog.validate().is_empty(), "Reject missing description required by decoration UI")
	for key in ["forage_environment", "discovery_environment", "logo", "splash"]:
		bad_catalog = MoonCatalog.new()
		bad_catalog.data.presentation[key] = null
		check(not bad_catalog.validate().is_empty(), "Reject malformed presentation path: " + key)
	print("SAVE/CONTENT SAFETY: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
