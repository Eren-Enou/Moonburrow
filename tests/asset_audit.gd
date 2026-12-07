extends SceneTree

func _initialize() -> void:
	var catalog := MoonCatalog.new()
	var failures := 0
	var pixels := 0
	var checked := 0
	for section_name in ["familiars", "ingredients", "recipes", "decorations"]:
		for entry in catalog.section(section_name):
			var path: String = entry.art
			if not path.ends_with(".png"):
				continue # SVG prototypes are not evidence of painted release artwork.
			var texture := load(path) as Texture2D
			var source := Image.new()
			var loaded := source.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
			if texture == null or loaded != OK or source.is_empty():
				printerr("FAIL: cannot load artwork: ", entry.id)
				failures += 1
				continue
			checked += 1
			var transparent_corners := true
			for corner in [Vector2i.ZERO, Vector2i(source.get_width() - 1, 0), Vector2i(0, source.get_height() - 1), Vector2i(source.get_width() - 1, source.get_height() - 1)]:
				if source.get_pixelv(corner).a > 0.01:
					transparent_corners = false
			if not transparent_corners:
				printerr("FAIL: artwork corners not transparent: ", entry.id)
				failures += 1
			var image := texture.get_image()
			var visible := 0
			var samples := 0
			var stride := maxi(1, image.get_width() / 64)
			for y in range(0, image.get_height(), stride):
				for x in range(0, image.get_width(), stride):
					samples += 1
					if image.get_pixel(x, y).a > 0.05:
						visible += 1
			var coverage := float(visible) / samples
			if coverage < 0.01 or coverage > 0.95:
				printerr("FAIL: empty or opaque-background sprite: ", entry.id)
				failures += 1
			var limit := 512 if section_name in ["familiars", "decorations"] else 256
			if texture.get_width() > limit or texture.get_height() > limit:
				printerr("FAIL: import exceeds texture budget: ", entry.id)
				failures += 1
			pixels += texture.get_width() * texture.get_height()
			print("ART %s/%s: source %dx%d, imported %dx%d, transparent corners %s, alpha coverage %.0f%%" % [section_name, entry.id, source.get_width(), source.get_height(), texture.get_width(), texture.get_height(), transparent_corners, coverage * 100])
	print("ASSET AUDIT: %d failures; %d painted assets; RGBA estimate %.1f MiB (not measured GPU memory)" % [failures, checked, pixels * 4.0 / 1048576.0])
	quit(1 if failures else 0)
