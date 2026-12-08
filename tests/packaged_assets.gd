extends SceneTree

# Run this external test script with the exported EXE from an empty directory.
# It is deliberately excluded from game packages.
func _initialize() -> void:
	var failures := 0
	var checked := 0
	if FileAccess.file_exists("res://tests/test_runner.gd"):
		printerr("FAIL: package audit is using development resources")
		failures += 1
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://content/catalog.json"))
	if not data is Dictionary:
		printerr("FAIL: packaged catalogue missing")
		quit(1)
		return
	var paths: Array = [data.presentation.environment, ProjectSettings.get_setting("application/config/icon")]
	for key in ["forage_environment", "discovery_environment", "logo", "splash"]:
		paths.append(data.presentation[key])
	for section_name in ["familiars", "ingredients", "recipes", "decorations"]:
		for entry in data[section_name]:
			paths.append(entry.art)
	for path in paths:
		if not ResourceLoader.exists(path):
			printerr("FAIL: packaged artwork missing: ", path)
			failures += 1
			continue
		var texture := load(path) as Texture2D
		if texture == null or texture.get_width() < 1 or texture.get_height() < 1:
			printerr("FAIL: packaged artwork cannot load: ", path)
			failures += 1
		else:
			checked += 1
	var version := str(ProjectSettings.get_setting("application/config/version", "missing"))
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or version != args[0]:
		printerr("FAIL: expected build version argument must match package version: ", version)
		failures += 1
	print("PACKAGED ASSET AUDIT: %d failures; %d textures loaded from version %s" % [failures, checked, version])
	quit(1 if failures else 0)
