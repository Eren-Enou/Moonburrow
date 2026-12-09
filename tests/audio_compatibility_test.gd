extends SceneTree

var checks := 0
var failures := 0

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		printerr("FAIL: ",message)
		failures += 1

func put(path: String, text: String) -> void:
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(text)
	file.close()

func _initialize() -> void:
	var original := FileAccess.get_file_as_string("res://tests/fixtures/legacy_audio_v1.json")
	var expected: Dictionary = JSON.parse_string(original)
	var catalog := MoonCatalog.new()
	var path := "user://test-audio-compatibility.json"
	for suffix in ["", ".bak", ".tmp", ".v1-original"]: DirAccess.remove_absolute(path+suffix)
	put(path,original)
	var store := MoonSaveStore.new(catalog,path)
	check(store.valid_source(expected),"previous v1 structure without ambience remains a valid migration source")
	var state := store.load_state()
	check(state.value.settings.ambience == 0.0,"existing players get silent ambience")
	check(FileAccess.get_file_as_string(path) == original,"loading never rewrites original bytes")
	var before: Dictionary = expected.duplicate(true)
	expected.settings.ambience = 0.0
	expected.version = MoonState.VERSION
	expected["atelier"] = MoonState.new().value.atelier.duplicate(true)
	expected["wander"] = MoonWandering.empty_record()
	expected["journal"] = MoonJournal.empty_record()
	expected["atmosphere"] = MoonSanctuary.shared_data().default
	expected["tales"] = MoonTales.empty_record()
	check(state.value == expected,"all legacy board, pantry, offerings, collection, decor, settings and progress survive")
	check(store.save(state),"normalized old state saves successfully on next meaningful write")
	check(FileAccess.get_file_as_string(path+".bak") == original,"backup retains exact legacy source bytes")
	check(store.read_file(path) == JSON.parse_string(JSON.stringify(expected)),"only explicit Atelier/Wanderings migration and optional silent ambience are added")
	check(MoonState.VERSION == 5,"Explicit v5 migration (Wanderings, then Familiar Tales); ambience remains a silent legacy default")
	check(MoonState.new().value.settings.ambience == 0.25,"new games get a quiet independent default")
	state.value.settings.ambience = 0.6
	check(store.save(state) and store.load_state().value.settings.ambience == 0.6,"explicit ambience level persists")
	for invalid in [null,true,"quiet",-0.1,1.1,INF,NAN]:
		var bad: Dictionary = before.duplicate(true)
		bad.settings.ambience = invalid
		check(not store.valid(bad),"malformed present ambience is rejected: "+str(invalid))
	put(path,"broken primary")
	put(path+".bak",original)
	var recovery := MoonSaveStore.new(catalog,path)
	check(recovery.load_state().value == expected,"legacy backup recovers complete state with silent default")
	check(recovery.writable and not recovery.notice.is_empty(),"recovery stays writable with explicit notice")
	check(FileAccess.get_file_as_string(path) == "broken primary","load preserves damaged primary rather than overwriting it")
	var future: Dictionary = before.duplicate(true)
	future.version = 99
	var future_text := JSON.stringify(future)
	put(path,future_text)
	var protected := MoonSaveStore.new(catalog,path)
	protected.load_state()
	check(not protected.writable and not protected.save(state),"future-version protection still wins over legacy defaults")
	check(FileAccess.get_file_as_string(path) == future_text,"future source bytes remain intact")
	print("AUDIO SAVE COMPATIBILITY: %d checks; %d failures; exact old-v1 retention, silent default, strict values, backup/future protection" % [checks,failures])
	quit(1 if failures else 0)
