extends SceneTree

# Art-only supplemental recipes: the shared validator checks review_looks;
# check the additional expression and full 2x2x2 fit matrix explicitly too.
func _initialize() -> void:
	var catalog := MoonKeeperCatalog.new()
	catalog.data = JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits_v3_pilot.json"))
	var failures := 0
	var count := 0
	for section in ["review_looks", "expression_looks", "combination_looks"]:
		for look in catalog.data[section]:
			count += 1
			if not catalog.valid_appearance(look.appearance, [], true):
				failures += 1
				printerr("Invalid Phase B recipe: ", look.name)
	print("PHASE B RECIPES: ", count, " recipes; ", failures, " failures. Data validity is not artistic fit.")
	quit(1 if failures > 0 else 0)
