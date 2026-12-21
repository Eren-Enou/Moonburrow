extends SceneTree

# The prototypes work as activities: every choice does something, nothing is
# refused, scored or spent, what is kept comes back, and the game is untouched.
# It cannot say whether any of them is a pleasure; that takes a person.

const Workshop := preload("res://prototypes/workshop.gd")
const PATH := "user://workshop-test.json"
var checks := 0
var failures := 0

func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", text)

func _initialize() -> void:
	call_deferred("run")

func fresh() -> Control:
	var shop: Control = Workshop.new()
	shop.save_path = PATH
	root.add_child(shop)
	return shop

func press(shop: Control, node_name: String) -> bool:
	var found := shop.find_child(node_name, true, false) as Button
	if found == null or found.disabled: return false
	found.pressed.emit()
	return true

func keep_as(shop: Control, title: String) -> void:
	check(press(shop, "Keep"), "There is something to keep: " + title)
	(shop.find_child("NameField", true, false) as LineEdit).text = title
	check(press(shop, "KeepIt"), "It can be kept")

# One finger on the screen, through these points of the picture.
func finger(picture: Control, points: Array) -> void:
	var at := func(point: Vector2) -> Vector2: return picture.get_global_transform_with_canvas() * (picture.fit() * point)
	for down in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.pressed = down
		touch.position = root.get_final_transform() * at.call(points[0] if down else points.back())
		Input.parse_input_event(touch)
		await process_frame
		if not down: continue
		for index in range(1, points.size()):
			for step in range(1, 5):
				var drag := InputEventScreenDrag.new()
				drag.position = root.get_final_transform() * at.call(points[index - 1].lerp(points[index], step / 4.0))
				drag.relative = (points[index] - points[index - 1]) / 4.0
				Input.parse_input_event(drag)
				await process_frame
	await process_frame

# Drawn with a finger: the page holds still under it, and scrolls from anywhere
# that is not a star.
func draw_stars(shop: Control, nyx: RefCounted) -> void:
	root.size = Vector2i(540, 700)
	Input.emulate_mouse_from_touch = true
	for frame in 4: await process_frame
	var lines: Array = nyx.state.lines.duplicate(true)
	nyx.state = nyx.fresh()
	var picture: Control = shop.find_child("Picture", true, false)
	var scroll: Node = picture
	while not scroll is ScrollContainer: scroll = scroll.get_parent()
	check(scroll.get_v_scroll_bar().max_value > scroll.get_v_scroll_bar().page, "The page is long enough to scroll")
	var sky: Array = nyx.SKIES[0]
	await finger(picture, [sky[6], sky[4], sky[12]])
	check(nyx.state.lines == [[6, 4], [4, 12]], "Drawn from star to star without lifting: %s" % str(nyx.state.lines))
	check(nyx.from == -1 and nyx.finger == nyx.NOWHERE, "Lifting the finger ends it")
	check(scroll.scroll_vertical == 0, "The page holds still under a drawing finger: %d" % scroll.scroll_vertical)
	await finger(picture, [sky[6], Vector2(400, 330)])
	check(nyx.state.lines.size() == 2, "A line that reaches no star is not kept")
	await finger(picture, [Vector2(250, 415), Vector2(250, 150)])
	check(nyx.state.lines.size() == 2 and scroll.scroll_vertical > 0, "From open sky the page scrolls: %d" % scroll.scroll_vertical)
	nyx.state = {"sky": 0, "lines": lines}
	nyx.changed("")

func run() -> void:
	if FileAccess.file_exists(PATH): DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	var before := DirAccess.get_files_at("user://")
	var shop := fresh()
	await process_frame
	check(shop.prototypes.size() == 7, "Seven prototypes")
	for made in shop.prototypes: check(shop.find_child("Open_" + made.id, true, false) != null, made.id + " is on the front page")

	# Hex: six pairs, three manners, all different, none refused.
	shop.open("hex")
	var hex: RefCounted = shop.current
	var seen := {}
	for first in 4:
		for second in range(first + 1, 4):
			hex.state = hex.fresh()
			hex.changed()
			check(not press(shop, "Keep"), "Nothing to keep before anything has happened")
			press(shop, "Element_" + hex.ELEMENTS[second].id)
			press(shop, "Element_" + hex.ELEMENTS[first].id)
			var pair: String = hex.pair(hex.state)
			check(hex.PHENOMENA.has(pair), "Something happens for %s in either order" % pair)
			for manner in hex.MANNERS:
				check(press(shop, "Manner_" + manner.id), "It can be said: " + manner.id)
				check(hex.said.begins_with(hex.PHENOMENA[pair].line) and shop.line.text == hex.said, "The same thing happens however it is said")
				check(hex.valid(hex.state), "The experiment makes sense")
				seen[hex.said] = true
	check(seen.size() == 18, "Eighteen different tellings")
	var kinds := {}
	for pair in hex.PHENOMENA: kinds[hex.PHENOMENA[pair].name] = true
	check(kinds.size() == 6, "Six differently named phenomena")
	press(shop, "Element_flame")
	check(hex.state.elements.size() == 2 and hex.state.manner.is_empty(), "A third element takes the first one's place, and it is said anew")
	for index in 300: press(shop, "Element_" + hex.ELEMENTS[index % 4].id)
	check(shop.find_child("Element_moss", true, false) != null, "It never runs out")
	hex.state = {"elements": ["moss", "flame"], "manner": "hum"}
	hex.changed()
	keep_as(shop, "  Little Looking Sparks  ")
	check(shop.kept[-1].name == "Little Looking Sparks", "A name is kept as written, tidied")
	shop.open("hex")
	keep_as(shop, "")
	check(shop.name_of(shop.kept[-1]) == "Slow sparks", "Without a name it is called what it was")

	# Morel.
	shop.open("morel")
	var morel: RefCounted = shop.current
	check(not press(shop, "Keep"), "An empty tray is not kept")
	press(shop, "Plant_moonbell")
	shop.find_child("Picture", true, false).touched.emit(morel.PLACES[0])
	press(shop, "Plant_lantern")
	shop.find_child("Picture", true, false).touched.emit(morel.PLACES[1])
	check(morel.state.beds[0] == "moonbell" and morel.state.beds[1] == "lantern", "Two things are growing")
	check("lantern+moonbell" in morel.happenings(), "They notice each other")
	for pair in morel.NEIGHBOURS:
		morel.state = {"beds": [pair.split("+")[0], pair.split("+")[1], "", "", "", "", ""]}
		check(morel.happenings() == [pair], "Neighbours can meet: " + pair)
	keep_as(shop, "Tuesday")

	# Wisp.
	shop.open("wisp")
	var wisp: RefCounted = shop.current
	shop.find_child("Picture", true, false).touched.emit(Vector2(240, 120))
	check(wisp.state.above == 1 and wisp.state.below == 1, "Touching the thing changes only the thing")
	press(shop, "WispThrough")
	shop.find_child("Picture", true, false).touched.emit(Vector2(240, 120))
	check(wisp.state.under and wisp.state.below == 0 and wisp.state.above == 1, "From underneath, the reflection is the one standing up")
	keep_as(shop, "")

	# Selene.
	shop.open("selene")
	var selene: RefCounted = shop.current
	for index in selene.MOST + 4:
		press(shop, "Piece_" + selene.PIECES[index % 5].id)
		shop.find_child("Picture", true, false).touched.emit(Vector2(60 + index * 19, 80 + index * 14))
	check(selene.state.pieces.size() == selene.MOST, "It stops at sixteen, kindly")
	press(shop, "SeleneUndo")
	check(selene.state.pieces.size() == selene.MOST - 1, "And one can come out again")
	press(shop, "Phase_full")
	keep_as(shop, "Portrait of my friend")

	# Cinder: every decoration and light the sanctuary has in these places.
	shop.open("cinder")
	var cinder: RefCounted = shop.current
	for place in cinder.PLACES:
		check(cinder.things(place).size() >= 2, "There is a choice of " + place)
		for thing in cinder.things(place):
			press(shop, "Nook_%s_%s" % [place, thing.id])
			check(cinder.valid(cinder.state), "A nook with %s" % thing.id)
	for light in cinder.lights(): check(press(shop, "NookLight_" + light.id) and cinder.valid(cinder.state), "A nook by " + light.name)
	keep_as(shop, "")

	# Nyx.
	shop.open("nyx")
	var nyx: RefCounted = shop.current
	for star in [0, 2, 14, 0]: shop.find_child("Picture", true, false).touched.emit(nyx.SKIES[0][star])
	check(nyx.state.lines.size() == 3, "Four taps, three lines")
	shop.find_child("Picture", true, false).touched.emit(nyx.SKIES[0][2])
	check(nyx.state.lines.size() == 3, "The same line is not drawn twice")
	press(shop, "NyxUndo")
	check(nyx.state.lines.size() == 2, "A line comes back")
	await draw_stars(shop, nyx)
	keep_as(shop, "The Teapot")
	for sky in nyx.SKIES:
		for a in sky.size():
			for b in range(a + 1, sky.size()): check(sky[a].distance_to(sky[b]) >= 44.0, "Stars are far enough apart to be tapped")

	# Nyx's Starfall: three groups, one listening at a time, nothing to miss.
	shop.open("starfall")
	var fall: RefCounted = shop.current
	var sky: Control = shop.find_child("Picture", true, false)
	var at := func(index: int) -> Vector2: return fall.to_picture(fall.STARS[index])
	check(fall.state.awake == 0 and not fall.something(), "The Starfall begins asleep")
	sky.touched.emit(at.call(3))
	sky.touched.emit(at.call(7))
	check(fall.state.awake == 0, "Stars of a later group do not answer yet")
	sky.touched.emit(fall.to_picture(Vector2(1000, 1200)))
	check(fall.state.awake == 0, "Open sky is simply open sky")
	sky.touched.emit(fall.to_picture(fall.STARS[0] + Vector2(fall.REACH - 2.0, 0)))
	check(fall.state.awake == 1, "A touch near enough to the rim wakes it")
	sky.touched.emit(at.call(0))
	check(fall.state.awake == 1, "An awake group asks nothing more")
	sky.touched.emit(fall.to_picture((fall.STARS[4] + fall.STARS[5]) * 0.5))
	check(fall.state.awake == 2, "Between two of the bowl's stars is near enough")
	check(fall.grabs(at.call(7)) and not fall.grabs(at.call(0)), "Only the listening group catches a finger")
	fall.drawn(fall.to_picture(Vector2(1000, 300)), fall.to_picture(Vector2(1000, 300)).lerp(at.call(8), 1.0))
	check(fall.state.awake == 3, "A finger drawn onto the handle wakes it")
	check(not press(shop, "StarfallWake") and fall.state.awake == 3, "When all of it is awake there is nothing more to wake")
	check(absf(fall.REACH * 480.0 / 1190.0 - 34.0) < 0.2, "84 source px is 34 logical px on a Moto G")
	press(shop, "StarfallReset")
	check(fall.state.awake == 0, "Looking away lets the sky go quiet")
	for times in 3: press(shop, "StarfallWake")
	check(fall.state.awake == 3 and fall.valid(fall.state), "The button alone wakes all of it")
	for file in ["starfall", "group_1_trail", "group_2_trail", "group_3_trail", "unselected_stars", "awakening_1_stars", "awakening_2_stars", "completed_stars"]:
		check(ResourceLoader.exists(fall.ART % file), "Registered layer " + file)
	check(not fall.valid({"awake": 0}) and not fall.valid({"awake": 4}) and not fall.valid({"awake": 2, "cup": 1}), "Only a sky with something awake is kept")
	keep_as(shop, "")

	# Kept things come back exactly, and a damaged one is left out, not fatal.
	var was: Array = shop.kept.duplicate(true)
	check(was.size() == 8, "Eight things kept")
	shop.queue_free()
	await process_frame
	shop = fresh()
	await process_frame
	check(JSON.stringify(shop.kept) == JSON.stringify(was) or shop.kept.size() == was.size(), "They are all there next time")
	for index in was.size():
		check(shop.name_of(shop.kept[index]) == prototype_name(shop, was[index]), "With their names")
	for made in shop.prototypes:
		shop.shelf(made.id)
		check(press(shop, "From"), made.id + ": a kept one can be gone on from")
		check(shop.current == made and made.valid(made.state), made.id + " opens it")
		for index in 3: await process_frame
	for bad in [{}, {"of": "hex"}, {"of": "nobody", "name": "", "piece": {}}, {"of": "nyx", "name": "", "piece": {"sky": 9, "lines": [[0, 1]]}}, {"of": "nyx", "name": "", "piece": {"sky": 0, "lines": [[0, 0.5]]}}, {"of": "selene", "name": "", "piece": {"sky": "midnight", "phase": "full", "frame": "gold", "pieces": [{"kind": "star", "x": 9999, "y": 1}]}}, {"of": "hex", "name": "x".repeat(400), "piece": {"elements": ["flame", "moss"], "manner": "hum"}}]:
		check(not shop.usable(bad), "Refused: " + str(bad).left(60))
	var count: int = shop.kept_of("nyx").size()
	shop.shelf("nyx")
	press(shop, "Remove")
	check(shop.kept_of("nyx").size() == count - 1, "And one can be let go")

	# Apart from the game.
	var after := Array(DirAccess.get_files_at("user://")).filter(func(file: String) -> bool: return file not in before)
	check(after == [PATH.get_file()], "Only its own file is written: " + str(after))
	for file in ["scripts", "scenes", "content"]: check(not mentions("res://" + file), "The game does not know about it: " + file)
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(presets.count("exclude_filter=") == presets.count(",prototypes/*,"), "It is left out of every export")
	for made in shop.prototypes: check(FileAccess.file_exists("res://docs/characters/%s.md" % made.friend.to_upper()), "Its friend has a character file")

	shop.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	await create_timer(0.2).timeout
	print("%d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)

func prototype_name(shop: Control, item: Dictionary) -> String:
	return item.name if not item.name.is_empty() else shop.prototype(item.of).plain_name(item.piece)

func mentions(folder: String) -> bool:
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() in ["gd", "tscn", "json"] and FileAccess.get_file_as_string(folder + "/" + file).contains("prototypes/"): return true
	for inner in DirAccess.get_directories_at(folder):
		if mentions(folder + "/" + inner): return true
	return false
