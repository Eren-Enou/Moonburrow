extends SceneTree

func _initialize() -> void:
	var catalog := MoonCatalog.new()
	var failures := 0
	var pixels := 0
	for familiar in catalog.section("familiars"):
		var texture := load(familiar.art) as Texture2D
		var source := Image.new()
		source.load_png_from_buffer(FileAccess.get_file_as_bytes(familiar.art))
		if texture == null or source.is_empty():
			failures += 1
			continue
		var transparent_corners := true
		for corner in [Vector2i.ZERO, Vector2i(source.get_width() - 1, 0), Vector2i(0, source.get_height() - 1), Vector2i(source.get_width() - 1, source.get_height() - 1)]:
			if source.get_pixelv(corner).a > 0.01:
				transparent_corners = false
		if not transparent_corners:
			printerr("FAIL: familiar corners not transparent: ", familiar.id)
			failures += 1
		pixels += texture.get_width() * texture.get_height()
		print("ART %s: source %dx%d, imported %dx%d, transparent corners %s" % [familiar.id, source.get_width(), source.get_height(), texture.get_width(), texture.get_height(), transparent_corners])
	print("ASSET AUDIT: %d failures; familiar imported RGBA estimate %.1f MiB (not measured GPU memory)" % [failures, pixels * 4.0 / 1048576.0])
	quit(1 if failures else 0)
