extends SceneTree

# Driven by tools/save_kill_review.py: "write" saves a lived-in document over
# and over, saying each number once it is safely saved, until it is killed;
# "read" says what a new start finds. Not a test by itself.

const SAVE := "user://save-kill-review.json"

func _initialize() -> void:
	var catalog := MoonCatalog.new()
	var mode := "".join(OS.get_cmdline_user_args())
	if mode == "clean":
		for file in DirAccess.get_files_at("user://"):
			if file.begins_with(SAVE.get_file()): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + file))
		quit()
		return
	var store := MoonSaveStore.new(catalog, SAVE)
	var state := store.load_state()
	if mode == "read":
		print("FOUND %d %s %d" % [int(state.value.dust), "ok" if store.writable and store.valid(state.value) else "REFUSED", state.value.atelier.keeper_designs.size()])
		quit()
		return
	if state.value.atelier.keeper_designs.is_empty():
		var looks: Array = MoonKeeperCatalog.new().data.review_looks
		for index in 60: state.value.atelier.keeper_designs.append({"id": "%032x" % (index + 1), "name": "Keeper", "notes": "n".repeat(200), "appearance": looks[index % 3].appearance.duplicate(true), "revision": 1})
	while true:
		state.value.dust = int(state.value.dust) + 1
		if store.save(state): print("SAVED %d" % int(state.value.dust))
		else: print("NOT SAVED")
