extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var jobs: Array = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var records := []
	for job in jobs:
		var texture := load("res://"+str(job.path)) as Texture2D
		assert(texture != null, str(job.path))
		var image := texture.get_image()
		image.convert(Image.FORMAT_RGBA8)
		image.clear_mipmaps()
		assert(image.save_png(args[1]+"/"+str(job.name)) == OK)
		records.append({"path":job.path,"frame":[image.get_width(),image.get_height()]})
	var out := FileAccess.open(args[2],FileAccess.WRITE)
	out.store_string(JSON.stringify(records,"  "))
	print("Prepared texture readbacks: ",records.size())
	quit()
