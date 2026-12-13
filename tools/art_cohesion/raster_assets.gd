extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var jobs: Array = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	for job in jobs:
		var image := Image.new()
		var result := image.load_svg_from_string(FileAccess.get_file_as_string(job.source))
		assert(result == OK, job.source)
		var scale := minf(256.0 / image.get_width(), 256.0 / image.get_height())
		image.resize(maxi(1, roundi(image.get_width()*scale)), maxi(1, roundi(image.get_height()*scale)), Image.INTERPOLATE_LANCZOS)
		assert(image.save_png(job.output) == OK)
	print("Rasterized ",jobs.size()," existing SVG assets for audit")
	quit()
