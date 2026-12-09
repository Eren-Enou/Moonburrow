extends "res://docs/art-review/keeper-pilot-v3/b3f-production/mask_review.gd"

func run() -> void:
	var args := OS.get_cmdline_user_args()
	registry.data = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var looks: Array = registry.data[args[2]]
	for i in looks.size():
		var picture := portrait(looks[i].appearance, 2.0)
		var target := args[1].path_join("portrait-%02d.png" % (i + 1))
		if picture.save_png(target) != OK:
			quit(1)
			return
	print("SOURCE PORTRAITS: ", looks.size(), " at1024x1280; art CPU composition only")
	quit(0)
