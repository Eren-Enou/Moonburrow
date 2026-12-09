extends SceneTree

# Headless component ingestion (no window, no audio). Example:
#   godot --headless --audio-driver Dummy --path . --script tools/keeper_ingest.gd -- \
#     in=raw/hair_edit.png out=assets/keepers/pilot-v3/hair_fall_color.png \
#     template=raw/template_soft.png crop=0,128,1024,1280 extract mask=raw/hair_region.png ramp
# Options: in= out= (required), template= (with extract), mask=, crop=x,y,w,h,
# frame=WxH (default 1024x1280), threshold= (extract, default 0.08),
# flags: extract, ramp. clean always runs last.

func _initialize() -> void:
	var options := {"frame": "1024x1280", "threshold": "0.08"}
	var flags := []
	for arg in OS.get_cmdline_user_args():
		if arg.contains("="): options[arg.get_slice("=", 0)] = arg.split("=", true, 1)[1]
		else: flags.append(arg)
	if not options.has("in") or not options.has("out"):
		printerr("Usage: in=PATH out=PATH [template=PATH extract] [mask=PATH] [crop=x,y,w,h] [frame=WxH] [ramp]")
		quit(1)
		return
	var size: PackedStringArray = str(options.frame).split("x")
	var frame := Vector2i(int(size[0]), int(size[1]))
	var crop := Rect2i()
	if options.has("crop"):
		var c: PackedStringArray = options.crop.split(",")
		crop = Rect2i(int(c[0]), int(c[1]), int(c[2]), int(c[3]))
	var source := Image.load_from_file(options["in"])
	if source == null or source.is_empty():
		printerr("Cannot read " + options["in"])
		quit(1)
		return
	var image := MoonKeeperIngest.fit(source, frame, crop)
	if "extract" in flags:
		var template := Image.load_from_file(options.get("template", ""))
		if template == null or template.is_empty():
			printerr("extract needs template=")
			quit(1)
			return
		var region: Image = Image.load_from_file(options.mask) if options.has("mask") else null
		image = MoonKeeperIngest.extract(image, MoonKeeperIngest.fit(template, frame, crop), float(options.threshold), region)
	if "ramp" in flags: image = MoonKeeperIngest.ramp(image)
	image = MoonKeeperIngest.clean(image)
	var error := image.save_png(options.out)
	print("KEEPER INGEST: %s -> %s %s ramp=%s median=%.3f error %d" % [options["in"], options.out, image.get_size(), "ramp" in flags, MoonKeeperIngest.median_value(image), error])
	quit(0 if error == OK else 1)
