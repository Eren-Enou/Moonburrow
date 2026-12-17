extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var args := OS.get_cmdline_user_args()
	var jobs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var report := {"textures":[],"compositions":[],"save_access":"none;synthetic in-memory state only"}
	for job in jobs.textures:
		var texture := load("res://"+str(job.file)) as Texture2D
		assert(texture != null,str(job.file))
		var im := texture.get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.clear_mipmaps()
		assert(im.save_png(args[1]+"/texture-"+str(job.id)+".png") == OK)
		report.textures.append(job.id)
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[2]))
	MoonTales.shared = {"scenes":fixture.scenes,"tales":[]}
	var tales := MoonTales.new(MoonState.new(),MoonCatalog.new())
	var errors := tales.validate_scenes()
	if not errors.is_empty():
		push_error(str(errors))
		quit(1)
		return
	for record in jobs.compositions:
		var arrangement := {}
		for category in ["foundation","shelter","companion"]:
			arrangement[category] = {"option":record[category],"color":""}
		var selected := tales.scene_layers("morel_art_only","morel_art_"+str(record.phase),arrangement)
		var canvas := Image.create_empty(1280,801,false,Image.FORMAT_RGBA8)
		for layer in selected:
			var texture := load(layer.art) as Texture2D
			assert(texture != null,str(layer.art))
			var im := texture.get_image()
			im.convert(Image.FORMAT_RGBA8)
			im.clear_mipmaps()
			canvas.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),Vector2i(layer.at))
		assert(canvas.save_png(args[1]+"/scene-"+str(record.id)+".png") == OK)
		report.compositions.append({"id":record.id,"layers":selected.size()})
	var file := FileAccess.open(args[3],FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "))
	print("MOREL: ",report.textures.size()," imports;",report.compositions.size()," current-domain CPU composites")
	quit()
