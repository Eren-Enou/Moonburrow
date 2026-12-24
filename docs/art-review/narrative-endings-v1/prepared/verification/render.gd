extends SceneTree

const NAMES := ["cinder_hearth", "cinder_shade", "wisp_windowsill"]
const WIDTHS := [327, 444, 504, 540, 672, 720, 1344, 1440]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var viewport := SubViewport.new()
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var rect := TextureRect.new()
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	viewport.add_child(rect)
	var measurements := {}
	for name_id: String in NAMES:
		for variant: String in ["master", "runtime"]:
			var path := "res://reference/%s.png" % name_id if variant == "master" else "res://assets/tales/endings/%s.webp" % name_id
			var tex := load(path) as Texture2D
			if tex == null:
				push_error("Missing texture " + path)
				quit(1)
				return
			var source := Image.load_from_file(path)
			var imported := tex.get_image()
			if imported == null or source == null or imported.has_mipmaps():
				push_error("Unexpected import " + path)
				quit(1)
				return
			imported.convert(Image.FORMAT_RGB8)
			source.convert(Image.FORMAT_RGB8)
			if imported.get_data() != source.get_data():
				push_error("Decoded import differs from source " + path)
				quit(1)
				return
			var config := ConfigFile.new()
			if config.load(path + ".import") != OK:
				quit(1)
				return
			var cache_path: String = config.get_value("remap","path")
			measurements[path] = {"width":tex.get_width(),"height":tex.get_height(),
				"ctex_bytes":FileAccess.get_file_as_bytes(cache_path).size()}
			rect.texture = tex
			for width: int in WIDTHS:
				var dimensions := Vector2i(width, roundi(width * 2.0 / 3.0))
				viewport.size = dimensions
				rect.size = Vector2(dimensions)
				await process_frame
				await RenderingServer.frame_post_draw
				var rendered := viewport.get_texture().get_image()
				if rendered == null or rendered.get_size() != dimensions or rendered.is_invisible():
					push_error("No rendered frame")
					quit(1)
					return
				rendered.convert(Image.FORMAT_RGB8)
				if rendered.save_png("res://captures/%s-%s-%d.png" % [name_id,variant,width]) != OK:
					quit(1)
					return
	var report := FileAccess.open("res://captures/imports.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"version":Engine.get_version_info().string,
		"adapter":RenderingServer.get_video_adapter_name(), "textures":measurements},"  "))
	report.close()
	print("Verified six decoded textures. Rendered 48 fit-center frames.")
	quit()
