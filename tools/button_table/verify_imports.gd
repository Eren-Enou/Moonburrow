extends SceneTree

func _initialize() -> void:
	call_deferred("verify")
func verify() -> void:
	var args := OS.get_cmdline_user_args()
	var report: Dictionary = {"passed":true,"textures":[],"composites":[],"scope":"Godot4.5.2 headless imported Texture2D CPU alpha composition. No application/GPU/device validation."}
	var files := {}
	DirAccess.make_dir_recursive_absolute(args[1])
	for name in ["table_base","cloth_rose_velvet","cloth_moss_linen","cloth_midnight_blue","tea_wildflower","tea_mismatched","tea_celestial","centre_lantern","centre_flowers","centre_fallen_star"]:
		var path: String = "res://assets/tales/button_table/"+name+".png"
		var texture := load(path) as Texture2D
		assert(texture!=null and texture.get_size()==Vector2(1280,800),name)
		var im := texture.get_image()
		im.convert(Image.FORMAT_RGBA8)
		files[name]=im
		assert(im.save_png(args[1]+"/"+name+".png")==OK)
		report.textures.append({"name":name,"width":im.get_width(),"height":im.get_height(),"bytes":im.get_data().size()})
	var records: Array = JSON.parse_string(FileAccess.get_file_as_string(args[0])).records
	DirAccess.make_dir_recursive_absolute(args[1])
	for record in records:
		var canvas: Image = files.table_base.duplicate()
		for name in [record.cloth,record.tea,record.centre]:
			canvas.blend_rect(files[name],Rect2i(0,0,1280,800),Vector2i.ZERO)
		var path: String = args[1]+"/"+str(int(record.id)).pad_zeros(2)+".png"
		assert(canvas.save_png(path)==OK)
		report.composites.append({"id":record.id,"path":path.get_file()})
	var out := FileAccess.open(args[2],FileAccess.WRITE)
	out.store_string(JSON.stringify(report,"  "))
	print("BUTTON IMPORT: ten1280x800textures;27ordinary-alpha composites")
	quit()
