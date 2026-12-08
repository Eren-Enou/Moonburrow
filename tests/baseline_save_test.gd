extends SceneTree

var checks := 0
var failures := 0

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: ",message)

func preserves(expected: Variant, actual: Variant) -> bool:
	if expected is Dictionary:
		if not actual is Dictionary: return false
		for key in expected:
			if not actual.has(key) or not preserves(expected[key],actual[key]): return false
		return true
	if expected is Array:
		if not actual is Array or expected.size() != actual.size(): return false
		for index in expected.size():
			if not preserves(expected[index],actual[index]): return false
		return true
	return expected == actual

func _initialize() -> void:
	var fixture := FileAccess.get_file_as_string("res://tests/fixtures/android_complete_v1.json")
	var expected: Dictionary = JSON.parse_string(fixture)
	check(expected.version == 1,"fixture remains the genuine original schema-1 oracle")
	var path := "user://test-original-android-baseline.json"
	for suffix in ["", ".bak", ".tmp", ".v1-original"]: DirAccess.remove_absolute(path+suffix)
	FileAccess.open(path,FileAccess.WRITE).store_string(fixture)
	var catalog := MoonCatalog.new()
	var store := MoonSaveStore.new(catalog,path)
	var state := store.load_state()
	var original: Dictionary = expected.duplicate(true)
	original.erase("version")
	check(store.writable and store.notice.is_empty(),"complete original phone fixture loads normally")
	check(state.value.version == MoonState.VERSION,"loader produces the supported schema")
	check(preserves(original,JSON.parse_string(JSON.stringify(state.value))),"every legacy field survives loading; additive fields permitted")
	check(state.value.familiars.size() == 8 and state.value.owned_decor.size() == 18,"complete original collections survive")
	check(state.value.placements.size() == 7 and state.value.new_familiars.is_empty(),"full room and acknowledged profiles survive")
	check(FileAccess.get_file_as_string(path) == fixture,"load does not rewrite the baseline source")
	MoonProgression.new(state,catalog).advance_milestones()
	check(state.value.dust == 16,"already awarded milestones never pay twice")
	check(store.save(state),"complete baseline can be saved again")
	check(FileAccess.get_file_as_string(path+".bak") == fixture,"first write retains exact previous-version bytes as backup")
	check(preserves(original,JSON.parse_string(JSON.stringify(store.load_state().value))),"all legacy progress survives save/reload")
	print("ORIGINAL ANDROID SAVE: %d checks; %d failures; full physical-v1 oracle and preserved legacy fields" % [checks,failures])
	quit(1 if failures else 0)
