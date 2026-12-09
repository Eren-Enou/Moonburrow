extends "res://tools/keeper_review_raster.gd"

# Save complete portraits using the unchanged shared compositor, with no sheet
# frame, at actual 1024x1280 source scale. No GPU, window, sound or device.
func run() -> void:
	var args := OS.get_cmdline_user_args()
	registry.data = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	for i in registry.data.review_looks.size():
		var look: Dictionary = registry.data.review_looks[i]
		var path := args[1].path_join("keeper-%02d.png" % (i + 1))
		if portrait(look.appearance, 2.0).save_png(path) != OK:
			quit(1)
			return
		print("SOURCE PORTRAIT: ", i + 1, " ", look.name)
	quit(0)
