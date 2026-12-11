extends SceneTree

# One sheet of how an experiment moves, for whoever is drawing or reviewing
# it: a row for every phenomenon and way of asking, a column for each moment.
#   python tools/tale_preview.py frames [--out DIR] [--art DIR]
# With --art, any painted file in that folder takes its temporary picture's
# place for these sheets only, and is measured against what the game expects
# (docs/tales/HEX_ART_SPEC.md). Nothing in the game changes.

const TIMES := [0.25, 0.9, 2.0, 4.0, 7.0]
const ACROSS := 320

func _initialize() -> void:
	call_deferred("run")

var painted := {}   # the game's path -> the painted picture to try
var faults := 0

func say(good: bool, text: String) -> void:
	print(("  ok     " if good else "  LOOK   ") + text)
	if not good: faults += 1

# One painted file: there, the size asked for, and clear where it should be.
func try_on(folder: String, path: String, size: Vector2i, clear: bool) -> void:
	var file := folder.path_join(path.get_file().get_basename() + ".png")
	if not FileAccess.file_exists(file):
		print("  -      %s is not there yet" % file.get_file())
		return
	var picture := Image.load_from_file(file)
	if picture == null or picture.is_empty():
		say(false, "%s cannot be read" % file.get_file())
		return
	var now := picture.get_size()
	say(now == size, "%s is %d by %d%s" % [file.get_file(), now.x, now.y, "" if now == size else ", not %d by %d" % [size.x, size.y]])
	picture.convert(Image.FORMAT_RGBA8)
	if not clear:
		var whole := picture.duplicate() as Image
		whole.resize(1, 1, Image.INTERPOLATE_LANCZOS)
		print("         average brightness %d%%" % roundi(whole.get_pixel(0, 0).get_luminance() * 100))
	var solid := true
	var edge := 0
	for x in now.x:
		for y in now.y:
			var alpha := picture.get_pixel(x, y).a
			if alpha < 1.0: solid = false
			if alpha > 0.02 and (x == 0 or y == 0 or x == now.x - 1 or y == now.y - 1): edge += 1
	if clear:
		say(not solid, "%s is %s" % [file.get_file(), "transparent around its subject" if not solid else "solid: no transparency at all"])
		if not solid: say(edge == 0, "%s %s" % [file.get_file(), "keeps clear of its own edges" if edge == 0 else "touches its edge (%d pixels) and would look cut off" % edge])
	else: say(solid, "%s %s" % [file.get_file(), "covers its whole canvas" if solid else "has see-through places"])
	picture.generate_mipmaps()
	painted[path] = ImageTexture.create_from_image(picture)

func measure(folder: String, experiment: Dictionary) -> void:
	print("Painted files in ", folder)
	var bench: Dictionary = experiment.bench
	try_on(folder, bench.art, Vector2i(int(bench.canvas[0]), int(bench.canvas[1])), false)
	try_on(folder, bench.stone, Vector2i(int(bench.stone_size[0]), int(bench.stone_size[1])), true)
	for specimen in experiment.specimens: try_on(folder, specimen.art, Vector2i(int(bench.specimen_size[0]), int(bench.specimen_size[1])), true)
	try_on(folder, bench.page, Vector2i(1280, 1600), false)
	try_on(folder, "stone_close", Vector2i(1280, 960), true)
	print("%d to look at" % faults)

func run() -> void:
	var out := OS.get_cmdline_user_args()[0]
	if OS.get_cmdline_user_args().size() > 1: measure(OS.get_cmdline_user_args()[1], MoonTales.shared_data().experiments[0])
	root.borderless = true
	for experiment in MoonTales.shared_data().experiments:
		var high := int(ACROSS * float(experiment.bench.canvas[1]) / experiment.bench.canvas[0])
		for found in experiment.phenomena:
			root.size = Vector2i(ACROSS * TIMES.size(), high * experiment.methods.size())
			root.content_scale_size = root.size
			var grid := Control.new()
			root.add_child(grid)
			for row in experiment.methods.size():
				for column in TIMES.size():
					var picture := MoonWorkbenchPicture.new(experiment, false, high)
					grid.add_child(picture)
					picture.position = Vector2(column * ACROSS, row * high)
					picture.size = Vector2(ACROSS, high)
					picture.set_process(false)
					picture.set_out(found.of)
					picture.art.merge(painted, true)
					picture.answer(str(experiment.methods[row].id))
					picture.clock = TIMES[column]
					picture.redraw()
			for frame in 6: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out.path_join("%s.png" % found.id))
			grid.queue_free()
			await process_frame
		await guides(out, experiment)
	quit()

# Where everything goes, for whoever is painting it: measured from the same
# numbers the game uses.
class Guide extends Control:
	var boxes: Array = []
	var base: Texture2D
	func _draw() -> void:
		draw_texture_rect(base, Rect2(Vector2.ZERO, size), false, Color(1, 1, 1, 0.55))
		for box in boxes:
			var rect: Rect2 = box[0]
			draw_rect(rect, Color(box[2], 0.10))
			draw_rect(rect, box[2], false, 3.0)
			if box[3]:
				draw_line(rect.get_center() - Vector2(16, 0), rect.get_center() + Vector2(16, 0), box[2], 3.0)
				draw_line(rect.get_center() - Vector2(0, 16), rect.get_center() + Vector2(0, 16), box[2], 3.0)

func guides(out: String, experiment: Dictionary) -> void:
	var bench: Dictionary = experiment.bench
	var centred := func(at: Array, big: Array) -> Rect2: return Rect2(Vector2(at[0] - big[0] * 0.5, at[1] - big[1] * 0.5), Vector2(big[0], big[1]))
	var around := func(rect: Rect2) -> String: return "x %d to %d, y %d to %d" % [rect.position.x, rect.end.x, rect.position.y, rect.end.y]
	var boxes: Array = [[Rect2(60, 50, 1160, 850), "Effects", Color("8fc6e8"), false], [Rect2(390, 120, 500, 480), "Kept quiet, but for the window", Color("a49abf"), false]]
	for index in 2:
		var place: Rect2 = centred.call(bench.places[index], bench.specimen_size)
		boxes.append([place, "%s place" % ["Left", "Right"][index], Color("e0c389"), true])
	boxes.append([centred.call(bench.stone_at, bench.stone_size), "Stone", Color("f29ac0"), true])
	for box in boxes: print("  guide  %s: %s" % [box[1], around.call(box[0])])
	var safe := Rect2(MoonNotebookPage.SAFE.position * (1280.0 / MoonNotebookPage.PAPER.x), MoonNotebookPage.SAFE.size * (1280.0 / MoonNotebookPage.PAPER.x))
	print("  guide  Writing: " + around.call(safe))
	for sheet in [["guide_bench", Vector2i(int(bench.canvas[0]), int(bench.canvas[1])), bench.art, boxes], ["guide_page", Vector2i(1280, 1600), bench.page, [[safe, "Picture and writing", Color("65547e"), false]]]]:
		root.size = sheet[1]
		root.content_scale_size = sheet[1]
		var guide := Guide.new()
		guide.base = painted.get(sheet[2], MoonUI.texture(sheet[2]))
		guide.boxes = sheet[3]
		guide.size = sheet[1]
		for box in sheet[3]:
			var label := MoonUI.label("%s
%s" % [box[1], around.call(box[0])], 20, Color.WHITE)
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
			label.add_theme_constant_override("outline_size", 8)
			label.add_theme_color_override("font_outline_color", Color.BLACK)
			label.position = box[0].position + Vector2(10, 4)
			guide.add_child(label)
		root.add_child(guide)
		for frame in 6: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out.path_join(sheet[0] + ".png"))
		guide.queue_free()
		await process_frame
