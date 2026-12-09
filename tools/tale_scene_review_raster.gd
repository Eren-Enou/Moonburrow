extends SceneTree

# Headless review sheet for a tale's scene (no window, GPU or audio). For a
# practice scene: one cell per effect, at the first combination that reaches
# it, then two plain combinations. For a tale with an arrange stage and no
# practice scene: every combination, in order. Layers are drawn as the game
# draws them (order, tint); cells keep the scene's own 16:10 frame.
#   godot --headless --path . --script tools/tale_scene_review_raster.gd -- TALE OUT.png

func layer_image(path: String, size: Vector2i) -> Image:
	var image := Image.new()
	if path.ends_with(".svg"):
		image.load_svg_from_string(FileAccess.get_file_as_string(path), float(size.x) / 640.0)
	else:
		image = Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	if image.get_size() != size: image.resize(size.x, size.y, Image.INTERPOLATE_BILINEAR)
	return image

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var id: String = args[0]
	var out: String = args[1]
	var state := MoonState.new()
	var tales := MoonTales.new(state, MoonCatalog.new())
	tales.record().done[id] = {}
	var scene_id := tales.practice_scene(id)
	var stage_id := ""
	if scene_id.is_empty():
		tales.record().done.erase(id)
		for entry in MoonTales.find(id).stages:
			if entry.type == "arrange":
				scene_id = str(entry.scene)
				stage_id = str(entry.id)
	var reset := func() -> void:
		if stage_id.is_empty(): tales.begin_practice(id)
		else: tales.record().active[id] = {"stage": stage_id, "picks": {}}
	var scene := MoonTales.scene_def(scene_id)
	var picks: Array = []
	var combos: Array = [[]]
	for category in scene.categories:
		var grown: Array = []
		for combo in combos:
			for option in category.options: grown.append(combo + [[category.id, option.id]])
		combos = grown
	var wanted: Array = scene.get("effects", []).map(func(effect: Dictionary) -> String: return str(effect.id))
	for combo in combos:
		reset.call()
		for pick in combo: tales.arrange(id, pick[0], pick[1])
		var found := MoonTales.effects(scene, tales.selection(id, scene_id))
		if not stage_id.is_empty(): picks.append([combo, ""])
		elif found.is_empty():
			if picks.filter(func(entry: Array) -> bool: return entry[1] == "").size() < 2: picks.append([combo, ""])
		elif str(found[0].id) in wanted:
			wanted.erase(str(found[0].id))
			picks.append([combo, str(found[0].id)])
	var cell := Vector2i(480, 300) if stage_id.is_empty() else Vector2i(320, 200)
	var columns := 2 if stage_id.is_empty() else 3
	var rows := int(ceil(picks.size() / float(columns)))
	var sheet := Image.create_empty(columns * (cell.x + 12) + 12, rows * (cell.y + 12) + 12, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("17131f"))
	for index in picks.size():
		reset.call()
		for pick in picks[index][0]: tales.arrange(id, pick[0], pick[1])
		var canvas := Image.create_empty(cell.x, cell.y, false, Image.FORMAT_RGBA8)
		canvas.fill(Color("241d2f"))
		for layer in tales.scene_layers(id, scene_id):
			var image := layer_image(str(layer.art), cell)
			var tint: Color = layer.tint
			for y in image.get_height():
				for x in image.get_width():
					var c := image.get_pixel(x, y)
					if c.a > 0.0: image.set_pixel(x, y, Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, c.a))
			canvas.blend_rect(image, Rect2i(Vector2i.ZERO, cell), Vector2i.ZERO)
		sheet.blit_rect(canvas, Rect2i(Vector2i.ZERO, cell), Vector2i(12 + (index % columns) * (cell.x + 12), 12 + (index / columns) * (cell.y + 12)))
		print("%d: %s%s" % [index + 1, ", ".join(picks[index][0].map(func(pick: Array) -> String: return str(pick[1]))), (" -> " + picks[index][1]) if picks[index][1] != "" else ""])
	sheet.save_png(out)
	quit()
