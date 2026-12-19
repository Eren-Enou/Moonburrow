extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var args := OS.get_cmdline_user_args()
	var jobs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var state := MoonState.new()
	var tales := MoonTales.new(state, MoonCatalog.new())
	assert(tales.validate_scenes().is_empty(), str(tales.validate_scenes()))
	var report := {"textures": [], "cases": [], "save_access": "none; synthetic in-memory state"}
	for path in jobs.textures:
		var texture := load(path) as Texture2D
		assert(texture != null, path)
		var image := texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		assert(image.save_png(args[1]+"/"+str(path).get_file()) == OK)
		report.textures.append(path)
	for job in jobs.cases:
		var arrangement := {"silhouette":{"option":job.silhouette,"color":job.color},"ornament":{"option":job.ornament,"color":""}}
		var chosen := tales.scene_layers("velvet_masquerade", "velvet_mask", arrangement)
		var canvas := Image.create_empty(1280,720,false,Image.FORMAT_RGBA8)
		for layer in chosen:
			var texture := load(layer.art) as Texture2D
			assert(texture != null, layer.art)
			var image := texture.get_image()
			image.convert(Image.FORMAT_RGBA8)
			assert(layer.tint == Color.WHITE, "Fixed painted variants must not be tinted twice")
			canvas.blend_rect(image,Rect2i(Vector2i.ZERO,image.get_size()),Vector2i(layer.get("at",Vector2.ZERO)))
		assert(canvas.save_png(args[1]+"/"+job.id+".png") == OK)
		report.cases.append({"id":job.id,"layers":chosen.size()})
	FileAccess.open(args[2],FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("PRODUCTION ART: ",report.textures.size()," imports; ",report.cases.size()," current-domain compositions")
	quit()
