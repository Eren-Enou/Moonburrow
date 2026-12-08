extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func retains(expected: Variant, actual: Variant) -> bool:
	if expected is Dictionary:
		if not actual is Dictionary: return false
		for key in expected:
			if not actual.has(key) or not retains(expected[key], actual[key]): return false
		return true
	if expected is Array:
		if not actual is Array or expected.size() != actual.size(): return false
		for i in expected.size():
			if not retains(expected[i], actual[i]): return false
		return true
	return expected == actual

func _initialize() -> void:
	var hashes := {"native_partial_v1.json": "3b814e362aa712a0d0a8fa12153038436b00d9eae5a226e55822f6827a032d34", "native_animal_atelier_v2.json": "9b8a469ed50d8848c9ed5ebcb2fac1c25fc9c2794fe90fd6f3777a733fdd19e2"}
	for name in hashes:
		var text := FileAccess.get_file_as_string("res://tests/fixtures/" + name)
		check(text.sha256_text() == hashes[name], "Fixture reproduces exact native source bytes: " + name)
		var original: Dictionary = JSON.parse_string(text)
		var path: String = "user://test-" + name
		for suffix in ["", ".bak", ".tmp", ".v1-original", ".v2-original"]: DirAccess.remove_absolute(path + suffix)
		FileAccess.open(path, FileAccess.WRITE).store_string(text)
		var store := MoonSaveStore.new(MoonCatalog.new(), path)
		check(store.valid_source(original), "Native source passes its version's validator")
		var state := store.load_state()
		check(store.writable and state.value.version == MoonState.VERSION, "Native source loads/migrates to supported version")
		check(FileAccess.get_file_as_string(path) == text, "Load alone leaves native primary bytes untouched")
		var legacy := original.duplicate(true)
		legacy.erase("version")
		check(retains(legacy, JSON.parse_string(JSON.stringify(state.value))), "Every legacy field/design/reference is retained")
		if int(original.version) == 2:
			check(state.value.atelier.designs.size() == 2 and state.value.atelier.displays.size() == 1, "Actual two-design linked-display fixture retained")
			check(state.value.atelier.designs[0].id != state.value.atelier.designs[1].id, "Independent native IDs retained")
		check(store.save(state), "Native fixture can commit safely")
		check(FileAccess.get_file_as_string(path + ".bak") == text, "Rolling backup retains previous exact native bytes")
		if int(original.version) < MoonState.VERSION:
			check(FileAccess.get_file_as_string(path + ".v%d-original" % int(original.version)) == text, "Immutable source-version backup retains exact bytes")
		check(retains(legacy, JSON.parse_string(JSON.stringify(store.load_state().value))), "Native state survives complete reload")
	print("NATIVE ATELIER FIXTURES: %d checks; %d failures; byte-proven synthetic v1/v2 sources" % [checks, failures])
	quit(1 if failures else 0)
