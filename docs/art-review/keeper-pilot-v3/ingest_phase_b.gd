extends SceneTree

# Art-local typed CLI for the unchanged shared ingestion implementation.
# The baseline tools/keeper_ingest.gd launcher fails at inferred `size` on line21.
# No replacement algorithms or app-side changes: call the existing class directly.
const Ingest = preload("res://scripts/content/keeper_ingest.gd")

func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("Expected input, output, optional ramp")
		quit(1)
		return
	var source: Image = Image.load_from_file(args[0])
	if source == null or source.is_empty():
		quit(1)
		return
	var image: Image = Ingest.fit(source, Vector2i(1024, 1280))
	if "ramp" in args:
		image = Ingest.ramp(image)
	image = Ingest.clean(image)
	var error: Error = image.save_png(args[1])
	print("PHASE B SHARED INGEST: ", args[1].get_file(), " median=", Ingest.median_value(image), " error=", error)
	quit(0 if error == OK else 1)
