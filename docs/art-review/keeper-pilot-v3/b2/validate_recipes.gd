extends SceneTree

func _initialize() -> void:
	var count := 0
	var failures := 0
	for path in OS.get_cmdline_user_args():
		var catalog := MoonKeeperCatalog.new()
		catalog.data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not catalog.validate().is_empty():
			failures += 1
			printerr("Catalog invalid: ", path, " ", catalog.validate())
		for section in ["review_looks", "expression_looks", "customization_looks", "mixed_expression_looks"]:
			for look in catalog.data.get(section, []):
				count += 1
				if not catalog.valid_appearance(look.appearance, [], true):
					failures += 1
					printerr("Invalid recipe: ", path, " / ", look.name)
	print("B2 RECIPES: ", count, " recipes, ", failures, " failures; data validity is not artistic acceptance.")
	quit(1 if failures else 0)
