extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var args := OS.get_cmdline_user_args()
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var files := {}
	var outputs := {}
	for path in manifest.assets:
		var texture := load("res://"+path) as Texture2D
		assert(texture != null, path)
		var im := texture.get_image()
		im.convert(Image.FORMAT_RGBA8)
		files[path] = im
		var out: String = args[1]+"/"+path.get_file()
		assert(im.save_png(out) == OK)
		outputs[path] = out.get_file()
	for record in manifest.records:
		var canvas: Image = files["assets/tales/button_table/table_base.png"].duplicate()
		for path in ["assets/tales/button_table/"+record.cloth+".png", "assets/tales/button_table/"+record.tea+".png", record.treat_asset, "assets/tales/button_table/"+record.centre+".png"]:
			canvas.blend_rect(files[path], Rect2i(0,0,1280,800), Vector2i.ZERO)
		assert(canvas.save_png(args[1]+"/"+str(int(record.id)).pad_zeros(3)+".png") == OK)
	var out := FileAccess.open(args[2], FileAccess.WRITE)
	out.store_string(JSON.stringify({"textures":outputs,"composites":manifest.records.size()},"  "))
	print("BUTTON SUPPORT GODOT: ",outputs.size()," imports; ",manifest.records.size()," CPU composites")
	quit()
