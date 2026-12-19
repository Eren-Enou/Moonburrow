extends SceneTree
func _initialize() -> void:call_deferred("run")
func normalized(layers: Array) -> Array:
	var result: Array=[]
	for l in layers:result.append({"art":l.art,"at":[int(l.get("at",Vector2.ZERO).x),int(l.get("at",Vector2.ZERO).y)],"order":int(l.order)})
	return result
func run() -> void:
	var args:=OS.get_cmdline_user_args()
	var jobs:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	var state:=MoonState.new()
	var tales:=MoonTales.new(state,MoonCatalog.new())
	var validation:=tales.validate_scenes()
	var results: Array=[]
	for job in jobs.cases:
		var layers:=tales.scene_layers(jobs.tale,jobs.scene,job.arrangement,job.phase)
		for expected in job.expected:
			expected.order=int(expected.order);expected.at=[int(expected.at[0]),int(expected.at[1])]
		var exact:=JSON.stringify(normalized(layers),"",true)==JSON.stringify(job.expected,"",true)
		results.append({"id":job.id,"layers":layers.size(),"exact_selection":exact,"actual":normalized(layers),"expected":job.expected if not exact else []})
		if job.get("render",false):
			var canvas:=Image.create_empty(1280,801,false,Image.FORMAT_RGBA8)
			for l in layers:
				var im:Image=(load(l.art) as Texture2D).get_image();im.convert(Image.FORMAT_RGBA8)
				canvas.blend_rect(im,Rect2i(Vector2i.ZERO,im.get_size()),Vector2i(l.get("at",Vector2.ZERO)))
			canvas.save_png(args[2].path_join(job.id+".png"))
	var stage_checks:Array=[]
	for stage_id in jobs.stage_phases:
		state.value.tales.active[jobs.tale]={"stage":stage_id,"picks":{}}
		var observed:=tales.grown_to(jobs.tale,jobs.scene)
		stage_checks.append({"stage":stage_id,"observed":observed,"expected":jobs.stage_phases[stage_id],"exact":observed==jobs.stage_phases[stage_id]})
	state.value.tales.active.erase(jobs.tale)
	var original:Dictionary=jobs.cases[0].arrangement.duplicate(true)
	state.value.tales.done[jobs.tale]={"picks":{},"scenes":{jobs.scene:original.duplicate(true)}}
	assert(tales.remembered_arrangement(jobs.tale)==original)
	var original_layers:=normalized(tales.scene_layers(jobs.tale,jobs.scene,tales.remembered_arrangement(jobs.tale)))
	assert(tales.begin_redesign(jobs.tale))
	tales.arrange(jobs.tale,"shelter","open")
	assert(tales.remembered_arrangement(jobs.tale)==original)
	assert(normalized(tales.scene_layers(jobs.tale,jobs.scene,tales.remembered_arrangement(jobs.tale)))==original_layers)
	assert(tales.current_arrangement(jobs.tale)==original)
	assert(tales.preview_redesign(jobs.tale))
	var kept:=tales.confirm_redesign(jobs.tale)
	assert(kept.ok)
	assert(tales.remembered_arrangement(jobs.tale)==original)
	assert(tales.current_arrangement(jobs.tale).shelter.option=="open")
	assert(tales.begin_redesign(jobs.tale));tales.arrange(jobs.tale,"shelter","bark");tales.cancel_redesign(jobs.tale)
	assert(tales.current_arrangement(jobs.tale).shelter.option=="open")
	FileAccess.open(args[1],FileAccess.WRITE).store_string(JSON.stringify({"selector_cases":results,"stage_phase_checks":stage_checks,"startup_scene_errors":validation,"memory_current_cancel_in_memory_checks":true,"scope":"Actual captured uncommitted domain; selectors and in-memory records only, no save files/Android/human acceptance"},"  "))
	print("MOREL: ",results.filter(func(r:Dictionary)->bool:return r.exact_selection).size(),"/",results.size()," exact selectors; ",validation.size()," startup metadata errors; memory/current isolation checks pass")
	quit()
