extends SceneTree

# The map of the island shows each place as a small picture. This makes those
# from the paintings themselves, so the map need not hold five whole paintings
# (about 31 MB) to show five stamps.
#
#   … --script tools/small_scenes.gd             make or refresh them
#   … --script tools/small_scenes.gd -- --check  are they from today's paintings?
#
# Run it again whenever a painting changes, then import and add to Git.

# The map shows them 96 wide, on a screen of up to 2.7 pixels to the unit.
const WIDTH := 288

func _initialize() -> void:
	var checking := "--check" in OS.get_cmdline_user_args()
	var wrong := 0
	for place in JSON.parse_string(FileAccess.get_file_as_string("res://content/wanderings.json")).locations:
		var image := Image.new()
		image.load_png_from_buffer(FileAccess.get_file_as_bytes(place.art))
		image.resize(WIDTH, WIDTH * image.get_height() / image.get_width(), Image.INTERPOLATE_LANCZOS)
		image.convert(Image.FORMAT_RGB8)
		var made := image.save_png_to_buffer()
		if checking:
			if not FileAccess.file_exists(place.small) or FileAccess.get_file_as_bytes(place.small) != made:
				wrong += 1
				printerr("FAIL: %s is not today's %s; run tools/small_scenes.gd" % [place.small, place.art])
			continue
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(str(place.small).get_base_dir()))
		var file := FileAccess.open(place.small, FileAccess.WRITE)
		file.store_buffer(made)
		file.close()
		print("  %s: %d KB" % [place.small, made.size() / 1024])
	print("SMALL SCENES: %d failures" % wrong)
	quit(1 if wrong else 0)
