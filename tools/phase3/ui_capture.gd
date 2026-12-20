extends SceneTree
const SAVE := "user://phase3-visual-fixture.json"
var app: Control
var out: String
func _initialize() -> void: call_deferred("run")
func settle() -> void:
	for i in 10: await process_frame
func shot(name: String) -> void:
	await settle()
	root.get_texture().get_image().save_png(out.path_join(name+".png"))
func run() -> void:
	var args := OS.get_cmdline_user_args()
	out=args[0]
	var painted := args.size()>1 and args[1]=="painted"
	if painted: MoonKeeperCatalog.shared=JSON.parse_string(FileAccess.get_file_as_string("res://content/keeper_portraits_painted.json"))
	root.borderless=true;root.size=Vector2i(720,1600)
	assert(ProjectSettings.get_setting("application/config/custom_user_dir_name")=="Moonburrow-Technical-Art-PhaseIII-Visual")
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".v1-original", ".v2-original", ".v3-original"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE+suffix))
	var seed := FileAccess.open(SAVE,FileAccess.WRITE)
	seed.store_string(FileAccess.get_file_as_string("res://tests/fixtures/android_complete_v1.json"));seed.close()
	app=load("res://scenes/main.tscn").instantiate();app.save_path=SAVE;root.add_child(app);await settle()
	app.close_overlay();app.state.value.settings.reduced_motion=true
	for key in ["music","ambience","sfx"]:app.state.value.settings[key]=0.0
	app.audio.apply_settings(app.state.value.settings)
	app.state.value.tutorial=6
	app.state.value.familiars=app.catalog.section("familiars").map(func(x:Dictionary)->String:return x.id)
	for page in ["Home","Grimoire","Journal","Wander","Atelier"]:
		app.show_page(page);await shot(page.to_lower())
	app.close_overlay();app.show_profile("morel");await shot("profile-morel")
	app.close_overlay();app.wander_view.visit("starfall");await shot("exploration-starfall")
	var look:Dictionary=app.atelier.keepers.data.review_looks[0].appearance.duplicate(true)
	app.atelier.save_keeper("","Synthetic review Keeper","",look)
	var id:String=app.state.value.atelier.keeper_designs.back().id
	app.close_overlay();app.show_page("Atelier");app.atelier_view.keeper_view.open_keeper(id);await shot("keeper-editor-early")
	var waited:=0
	while not app.atelier_view.keeper_view.thumbs.waiting.is_empty() and waited<240:
		await process_frame;waited+=1
	assert(app.atelier_view.keeper_view.thumbs.waiting.is_empty(),"Thumbnail queue did not settle")
	await shot("keeper-editor")
	FileAccess.open(out.path_join("thumbnail-observation.json"),FileAccess.WRITE).store_string(JSON.stringify({"waited_frames":waited,"queue_empty_before_final_capture":true,"scope":"Desktop fixture frames, not latency/performance benchmark"}))
	app.close_overlay();app.atelier_view.keeper_view.view(id);await shot("keeper-card")
	app.close_overlay();app.tales.record().done["hex_spell"]={"picks":{}}
	app.tales_view.practise_with("hex_spell");await shot("activity-hex")
	app.close_overlay();app.tales.record().active["button_table"]={"stage":"the_table","picks":{"treat":"dreamcap_tea","on_the_table":"dreamcap_tea"}}
	app.tales_view.arrange("button_table");await shot("activity-button")
	app.close_overlay()
	var velvet_stage:=""
	for part in app.tales.tale("velvet_masquerade").stages:
		if str(part.get("scene",""))=="velvet_mask" and str(part.type)=="arrange":velvet_stage=part.id;break
	assert(not velvet_stage.is_empty())
	app.tales.record().active["velvet_masquerade"]={"stage":velvet_stage,"picks":{}}
	app.tales_view.arrange("velvet_masquerade");await shot("activity-velvet")
	app.close_overlay();app.show_intro();await shot("intro")
	app.close_overlay();app.show_discovery("button");await shot("discovery-button")
	app.audio.stop_all();app.queue_free();await settle();quit()
