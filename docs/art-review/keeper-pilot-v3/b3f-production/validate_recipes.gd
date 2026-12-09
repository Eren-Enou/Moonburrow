extends SceneTree

func _initialize() -> void:
	var catalog := MoonKeeperCatalog.new()
	catalog.data = JSON.parse_string(FileAccess.get_file_as_string(OS.get_cmdline_user_args()[0]))
	var failures := catalog.validate().size()
	var count := 0
	for section in catalog.data:
		if not section.ends_with("_looks"): continue
		for look in catalog.data[section]:
			count += 1
			if not catalog.valid_appearance(look.appearance, [], true):
				failures += 1
				printerr("Invalid recipe: ", section, " / ", look.name)
	print("PRODUCTION RECIPES: ", count, " recipes; ", failures, " failures. Not artistic acceptance.")
	quit(1 if failures else 0)
