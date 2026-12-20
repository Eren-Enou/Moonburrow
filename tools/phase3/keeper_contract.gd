extends SceneTree
func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	var jobs:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var catalog:=MoonKeeperCatalog.new()
	catalog.data=JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits_painted.json"))
	var results:Array=[]
	for job in jobs.looks:
		var before:=JSON.stringify(job.appearance,"",true)
		var valid:=catalog.valid_appearance(job.appearance,[],true)
		var layers:=catalog.layers(job.appearance)
		var paths:Array=[]
		for layer in layers:
			assert(ResourceLoader.exists(layer.art),layer.art)
			paths.append(layer)
		assert(before==JSON.stringify(job.appearance,"",true),"Rendering mutated saved recipe")
		results.append({"name":job.name,"valid":valid,"recipe_unchanged":true,"layers":paths})
	FileAccess.open(args[1],FileAccess.WRITE).store_string(JSON.stringify({"cases":results,"scope":"Synthetic recipe validation/resource references/nonmutation; no real save/migration/lifecycle checks"},"  "))
	quit()
