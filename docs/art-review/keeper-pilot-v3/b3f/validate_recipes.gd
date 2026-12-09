extends SceneTree

func _initialize() -> void:
	var count := 0
	var failures := 0
	for path in OS.get_cmdline_user_args():
		var catalog := MoonKeeperCatalog.new()
		catalog.data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not catalog.validate().is_empty():
			failures += 1
			printerr("Catalog invalid: ", catalog.validate())
		for section in ["review_looks", "expression_looks", "controlled_looks", "random_looks", "makeup_looks", "anatomy_looks"]:
			for look in catalog.data.get(section, []):
				count += 1
				if not catalog.valid_appearance(look.appearance, [], true):
					failures += 1
					printerr("Invalid recipe: ", section, " / ", look.name)
	print("B3 RECIPES: ", count, " recipes, ", failures, " failures; validity is not artistic approval.")
	quit(1 if failures else 0)
