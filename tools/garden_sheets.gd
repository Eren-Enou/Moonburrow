extends SceneTree

# Morel's garden as the game draws it at a phone's own pixels: all 27
# arrangements in all 4 phases, for looking at. Nine sheets, one for each
# shelter and foundation: across, the phases; down, the companions.
#   python tools/viewport_review.py moto-g --script tools/garden_sheets.gd --out DIR

const TALE := "morel_garden"
const SCENE := "morel_dream_habitat"

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[2]
	root.borderless = true
	root.size = Vector2i(int(args[0]), int(args[1]))
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://garden-sheets.json"
	root.add_child(app)
	for frame in 6: await process_frame
	var view: MoonTalesView = app.tales_view
	var over := ColorRect.new()
	over.color = Color("0b0714")
	over.set_anchors_preset(Control.PRESET_FULL_RECT)
	over.z_index = 100
	root.add_child(over)
	var scene := MoonTales.scene_def(SCENE)
	var phases: Array = scene.growth
	var tall: float = view.roomy(SCENE)
	var wide: float = app.get_viewport_rect().size.x - 60.0
	var report: Array = []
	for shelter in scene.categories[1].options:
		for ground in scene.categories[0].options:
			var sheet: Image = null
			for row in 3:
				var companion: Dictionary = scene.categories[2].options[row]
				var arrangement := {}
				for pair in [["foundation", ground], ["shelter", shelter], ["companion", companion]]:
					arrangement[pair[0]] = {"option": pair[1].id, "color": ""}
				for column in phases.size():
					var shown := view.picture(TALE, SCENE, tall, "", arrangement, str(phases[column].id))
					shown.position = Vector2(30, 60)
					shown.size = Vector2(wide, tall)
					over.add_child(shown)
					await process_frame
					await process_frame
					await RenderingServer.frame_post_draw
					var scale := root.get_final_transform().get_scale()
					var area := Rect2i(Vector2i(shown.get_global_rect().position * scale), Vector2i(shown.size * scale))
					var picture := root.get_texture().get_image().get_region(area)
					picture.convert(Image.FORMAT_RGB8)
					if sheet == null: sheet = Image.create(area.size.x * phases.size(), area.size.y * 3, false, Image.FORMAT_RGB8)
					sheet.blit_rect(picture, Rect2i(Vector2i.ZERO, area.size), area.size * Vector2i(column, row))
					report.append({"shelter": shelter.id, "foundation": ground.id, "companion": companion.id, "phase": phases[column].id,
						"pixels": [area.size.x, area.size.y], "sha256": hash_of(picture), "layers": view.domain.scene_layers(TALE, SCENE, arrangement, str(phases[column].id)).map(func(layer: Dictionary) -> String: return str(layer.art).get_file())})
					shown.queue_free()
			sheet.save_png(out.path_join("%s-%s.png" % [shelter.id, ground.id]))
	var file := FileAccess.open(out.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, " "))
	file.close()
	app.audio.stop_all()
	await create_timer(0.4).timeout
	quit()

func hash_of(image: Image) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(image.get_data())
	return context.finish().hex_encode()
