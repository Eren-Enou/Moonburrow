extends SceneTree

# Moves a picture within its own frame, keeping every pixel: used by
# tools/integrate_prepared_art.py for a layer whose painting is right but
# whose place is not (selection.json, "derived"). Refuses if anything would
# fall off the edge.
#
#   Godot --headless --path . --script tools/authoring/shift_picture.gd -- FILE DX DY

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var path := ProjectSettings.globalize_path(args[0])
	var by := Vector2i(int(args[1]), int(args[2]))
	var image := Image.load_from_file(path)
	image.convert(Image.FORMAT_RGBA8)
	var used := image.get_used_rect()
	var moved := Rect2i(used.position + by, used.size)
	if not Rect2i(Vector2i.ZERO, image.get_size()).encloses(moved):
		printerr("%s: moving %s by %s would cut it" % [args[0], used, by])
		quit(1)
		return
	var out := Image.create(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
	out.blit_rect(image, used, moved.position)
	out.save_png(path)
	print("shifted %s by %s" % [args[0], by])
	quit(0)
