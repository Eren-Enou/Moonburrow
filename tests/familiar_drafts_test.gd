extends SceneTree

# Drafts for Selene and Cinder: a saved Keeper inside the painted frame, and a
# quilt in either of two places. Selene's pictures are Codex's proposals of
# December 20 (docs/art-review/selene-frame-study in Moonburrow-Art). Cinder's
# nook, quilt and shadow, both places included, are approved by Eren for
# development (Phase V, art/technical-production-phase-iii @ c23be3a) and live in
# assets/tales/cinder_nook. The words are stand-ins. No player can reach either.
#   Godot --headless --path . --script tests/familiar_drafts_test.gd
#   python tools/viewport_review.py moto-g --script tests/familiar_drafts_test.gd --out DIR   (draws it)

const Walker := preload("res://tools/authoring/tale_walker.gd")
const DRAFT := "res://tests/fixtures/familiar_drafts_technical.json"
const ID := "selene_gallery_technical"
const SCENE := "selene_frame_technical"
const SAVE := "user://test-familiar-drafts.json"
var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + label)

func _initialize() -> void:
	run.call_deferred()

func clean() -> void:
	for suffix in ["", ".bak", ".tmp", ".keeper-draft"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))

func settle(frames: int = 4) -> void:
	for frame in frames: await process_frame

func run() -> void:
	clean()
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(int(args[0]), int(args[1])) if args.size() > 2 else Vector2i(720, 1600)
	if args.size() > 2: root.borderless = true
	var live: Dictionary = MoonTales.shared_data()
	check(not JSON.stringify(live).contains("\"keeper\":\"sitter\""), "Nothing in the game uses this yet")
	check(Walker.use_draft(DRAFT).is_empty(), "The draft loads")
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = SAVE
	root.add_child(app)
	await settle(6)
	app.close_overlay()
	for key in ["music", "ambience", "sfx"]: app.state.value.settings[key] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.state.value.familiars = ["selene", "cinder"]
	var tales: MoonTales = app.tales
	tales.data = MoonTales.shared
	check(tales.validate(app.catalog, MoonWandering.new()).is_empty(), "It validates: " + str(tales.validate(app.catalog, MoonWandering.new())))
	var looks: Array = app.atelier.keepers.data.review_looks
	var wren: Dictionary = app.atelier.save_keeper("", "Wren", "", looks[0].appearance)
	# With nobody brought: the painting alone.
	check(tales.start(ID).ok and tales.pass_by(ID).ok and tales.stage(ID).id == "hang", "The part can be passed by")
	check(tales.scene_layers(ID, SCENE).size() == 2 and tales.scene_layers(ID, SCENE).all(func(layer: Dictionary) -> bool: return not layer.has("keeper")), "An empty frame draws nothing in it")
	app.tales_view.arrange(ID)
	await settle()
	check(app.overlay.find_child("SceneKeeper_sitter", true, false) == null, "And nothing is shown there")
	await shot("empty", args)
	# With Wren.
	tales.record().active.erase(ID)
	tales.start(ID)
	check(tales.advance(ID, wren.id).ok and tales.stage(ID).id == "hang", "Wren is brought")
	var layers := tales.scene_layers(ID, SCENE)
	check(layers.map(func(layer: Dictionary) -> float: return layer.order) == [0.0, 20.0, 30.0], "The portrait lies between the wall and the frame's rim")
	app.tales_view.arrange(ID)
	await settle()
	var opening := app.overlay.find_child("SceneKeeper_sitter", true, false) as Control
	check(opening != null, "Wren is in the frame")
	if opening != null:
		var painting := opening.get_parent() as Control
		var wanted := Rect2(Vector2(900, 133) / Vector2(1586, 992) * painting.size, Vector2(465, 607) / Vector2(1586, 992) * painting.size)
		check(opening.get_rect().position.distance_to(wanted.position) < 1.0 and opening.size.distance_to(wanted.size) < 1.0, "Exactly in the opening: %s, %s" % [opening.get_rect(), wanted])
		var portrait := opening.get_child(0).get_child(0) as MoonKeeperPortrait
		check(opening.clip_contents and portrait.size.x >= opening.size.x - 1.0 and portrait.size.y >= opening.size.y - 1.0 and portrait.position.y > -1.0, "Filling it, cut at the edges, never at the hair: %s in %s" % [portrait.get_rect(), opening.size])
		check(JSON.stringify(portrait.appearance) == JSON.stringify(looks[0].appearance), "As they were")
	await shot("wren", args)
	# Wren changes; the picture does not.
	app.atelier.save_keeper(wren.id, "Wren", "", looks[2].appearance, app.atelier.keeper(wren.id).revision)
	check(JSON.stringify(app.atelier.keeper(wren.id).appearance) == JSON.stringify(looks[2].appearance), "Wren has a new look")
	check(JSON.stringify(tales.scene_layers(ID, SCENE)[1].appearance) == JSON.stringify(looks[0].appearance), "The picture stays as it was that day")
	# Mistakes an author could make.
	for change in [["size", [2000, 10]], ["at", "here"], ["art", "res://icon.svg"], ["keeper", "nobody"], ["order", "first"]]:
		var broken: Dictionary = MoonTales.shared.duplicate(true)
		for scene in broken.scenes:
			if scene.id == SCENE: scene.base[1][change[0]] = change[1]
		var whole := MoonTales.shared
		MoonTales.shared = broken
		tales.data = broken
		check(not tales.validate(app.catalog, MoonWandering.new()).is_empty(), "Refused: a wrong " + change[0])
		MoonTales.shared = whole
		tales.data = whole
	# Cinder's quilt, in both places, with exactly the approved pictures.
	for art in [["nook.png", "585e39ed02c4dbb8f76f40924b944de8aa9db5e4156b99b39dac6d2f65e872b0", Vector2i(1280, 801)], ["quilt.png", "8c5cc8af13de7d36c8f86707e2de7afaa17e8b7331dbb9dd7bd053198a32735f", Vector2i(293, 220)], ["contact_shadow.png", "944177dad1dc8a45837d8b64659f57aa82e3aa1a5f6b6463e73b9588d9753f49", Vector2i(277, 182)]]:
		var path: String = "res://assets/tales/cinder_nook/" + art[0]
		var texture := load(path) as Texture2D
		check(FileAccess.get_sha256(path) == art[1] and texture != null and Vector2i(texture.get_size()) == art[2], "Cinder's %s is the approved picture" % art[0])
		var config := ConfigFile.new()
		check(config.load(path + ".import") == OK and config.get_value("params", "compress/mode") == 0 and not config.get_value("params", "mipmaps/generate") and not config.get_value("params", "process/premult_alpha") and not config.get_value("params", "process/fix_alpha_border") and config.get_value("params", "process/size_limit") == 0, "%s imports lossless, straight alpha, uncapped" % art[0])
	check(tales.start("cinder_nook_technical").ok and tales.stage("cinder_nook_technical").id == "quilt", "Cinder's draft begins")
	app.tales_view.arrange("cinder_nook_technical")
	await settle()
	for place in [["hearth", 289, 297], ["shade", 784, 792]]:
		(app.overlay.find_child("TaleSceneOption_place_" + place[0], true, false) as Button).pressed.emit()
		await settle()
		var pieces := tales.scene_layers("cinder_nook_technical", "cinder_nook_technical")
		check(pieces.map(func(layer: Dictionary) -> Vector2: return layer.get("at", Vector2.ZERO)) == [Vector2.ZERO, Vector2(place[2], 349), Vector2(place[1], 325)], "The quilt on its shadow, %s: %s" % [place[0], str(pieces)])
		await shot("cinder-" + place[0], args)
	app.audio.stop_all()
	app.queue_free()
	# The sound driver lets go a moment later.
	await create_timer(0.4).timeout
	MoonTales.shared = live
	clean()
	print("FAMILIAR DRAFTS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

func shot(shot_name: String, args: PackedStringArray) -> void:
	if args.size() < 3: return
	await create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[2].path_join(shot_name + ".png"))
