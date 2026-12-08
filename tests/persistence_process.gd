extends SceneTree

func _initialize() -> void:
	var catalog := MoonCatalog.new()
	var store := MoonSaveStore.new(catalog, "user://test-process.json")
	if "write" in OS.get_cmdline_user_args():
		var state := MoonState.new()
		state.value.board[17] = "mineral_4"
		state.value.board[29] = "botanical_3"
		state.value.dust = 123
		state.value.familiars = ["button"]
		state.value.new_familiars = ["button"]
		state.value.inventory = {"fungal_2": 7}
		state.value.offerings = {"dreamcap_tea": 2}
		state.value.owned_decor = ["crescent_mirror"]
		state.value.placements = {"wall": "crescent_mirror"}
		state.value.milestones = ["sanctuary_0", "sanctuary_1"]
		state.value.recipes = ["clover_biscuit"]
		state.value.tutorial = 6
		state.value.settings.reduced_motion = true
		if not store.save(state):
			quit(1)
			return
		print("PROCESS SAVE: written")
		quit()
	else:
		var state := store.load_state()
		var expected = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/restart_expected.json"))
		expected = JSON.parse_string(JSON.stringify(store.migrated(expected)))
		if expected != state.value:
			printerr("FAIL: state not restored exactly in separate process")
			quit(1)
			return
		print("PROCESS RESTORE: complete exact state restored in new Godot process")
		quit()
