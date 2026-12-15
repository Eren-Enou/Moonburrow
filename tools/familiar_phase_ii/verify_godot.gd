extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var args := OS.get_cmdline_user_args()
	var jobs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var report := {"imports":[],"scenes":[],"save_access":"none; only an in-memory synthetic MoonState"}
	for job in jobs.textures:
		var texture := load("res://"+str(job.path)) as Texture2D
		assert(texture != null, str(job.path))
		var image := texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		image.clear_mipmaps()
		assert(image.save_png(args[1]+"/"+str(job.name)) == OK)
		report.imports.append({"path":job.path,"frame":[image.get_width(),image.get_height()]})
	var data: Dictionary = MoonTales.shared_data().duplicate(true)
	var candidate: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[2]))
	for i in data.scenes.size():
		if data.scenes[i].id == "velvet_mask": data.scenes[i] = candidate
	MoonTales.shared = data
	var state := MoonState.new()
	var tales := MoonTales.new(state, MoonCatalog.new())
	tales.data = data
	var errors := tales.validate_scenes()
	assert(errors.is_empty(), str(errors))
	for record in jobs.scenes:
		state.value.tales.active["velvet_masquerade"] = {"scenes":{"velvet_mask":{"silhouette":{"option":record.silhouette,"color":record.color},"ornament":{"option":record.ornament,"color":""}}}}
		var layers := tales.scene_layers("velvet_masquerade","velvet_mask")
		var canvas := Image.create_empty(1280,800,false,Image.FORMAT_RGBA8)
		for layer in layers:
			var texture := load(layer.art) as Texture2D
			assert(texture != null, str(layer.art))
			var image := texture.get_image()
			image.convert(Image.FORMAT_RGBA8)
			image.clear_mipmaps()
			var tint: Color = layer.tint
			if tint != Color.WHITE:
				for y in image.get_height():
					for x in image.get_width():
						var value := image.get_pixel(x,y)
						image.set_pixel(x,y,Color(value.r*tint.r,value.g*tint.g,value.b*tint.b,value.a))
			canvas.blend_rect(image,Rect2i(0,0,1280,800),Vector2i.ZERO)
		assert(canvas.save_png(args[1]+"/scene-"+str(record.id)+".png") == OK)
		report.scenes.append({"id":record.id,"layers":layers.size()})
	var file := FileAccess.open(args[3],FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	print("PHASE II: ",report.imports.size()," imports; ",report.scenes.size()," current-domain scene compositions")
	quit()
