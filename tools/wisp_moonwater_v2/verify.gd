extends SceneTree
func _initialize() -> void:
	call_deferred("verify")
func verify() -> void:
	var args := OS.get_cmdline_user_args()
	var jobs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	for job in jobs.textures:
		var texture := load("res://"+str(job.file)) as Texture2D
		assert(texture != null,str(job.file))
		var im := texture.get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.clear_mipmaps()
		assert(im.save_png(args[1]+"/texture-"+str(job.id)+".png") == OK)
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[2]))
	MoonTales.shared = {"scenes":[fixture],"tales":[]}
	var tales := MoonTales.new(MoonState.new(),MoonCatalog.new())
	var errors := tales.validate_scenes()
	if not errors.is_empty():
		push_error(str(errors))
		quit(1)
		return
	for job in jobs.composites:
		var arrangement := {"placement":{"option":job.id,"color":""}}
		var layers := tales.scene_layers("wisp_art_only","wisp_art_positions",arrangement)
		var canvas := Image.create_empty(int(fixture.canvas[0]),int(fixture.canvas[1]),false,Image.FORMAT_RGBA8)
		for layer in layers:
			var texture := load(layer.art) as Texture2D
			assert(texture != null,str(layer.art))
			var im := texture.get_image()
			im.convert(Image.FORMAT_RGBA8)
			im.clear_mipmaps()
			canvas.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),Vector2i(layer.at))
		assert(canvas.save_png(args[1]+"/scene-"+str(job.id)+".png") == OK)
	print("WISP: ",jobs.textures.size()," texture readbacks;",jobs.composites.size()," current-domain CPU composites")
	quit()
