class_name MoonTalesView
extends RefCounted

# Familiar Tales on the Moon Journal page, and the conversations they open
# when the player taps that familiar at Home. Every step says where to go
# next; nothing hurries the player, and "Not now" always changes nothing.

var app
var domain: MoonTales
const SURFACE := preload("res://scripts/ui/gallery_surface.gdshader")
# Familiars whose tale offer the player set aside this session, so tapping
# them again is ordinary conversation. Not saved: the offer stays in the
# journal for whenever they feel like it.
var declined: Array = []
# Afterwords already said this session, and taps per familiar (an afterword
# comes now and then, not on every tap).
var said := {}
var taps := {}
# Tellings left half-way this session, by tale id.
var tellings := {}

func _init(host, tales: MoonTales) -> void:
	app = host
	domain = tales

func keep() -> bool:
	return app.store.save(app.state)

func ready_count() -> int:
	return domain.data.tales.filter(func(item: Dictionary) -> bool: return domain.active(item.id) and domain.ready(item.id)).size()

# The journal section: tales begun, ready to begin or finished.
func section() -> void:
	var shown := domain.shown().filter(func(item: Dictionary) -> bool: return not domain.done(item.id))
	var locked := domain.locked_shown()
	if shown.is_empty() and locked.is_empty() and domain.waiting_count() == 0: return
	var title := MoonUI.label("Familiar Tales", 26, MoonUI.GOLD)
	title.name = "FamiliarTales"
	app.content.add_child(title)
	app.content.add_child(MoonUI.label("Little stories with a friend, told in their own time. Wrong guesses cost nothing, and nothing expires.", 17, Color("bfb0cc")))
	shown.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return rank(a.id) < rank(b.id))
	for item in shown:
		if not domain.done(item.id): card(item)
	for item in locked: locked_card(item)
	var waiting := domain.waiting_count()
	if waiting > 0:
		var later := MoonUI.label("%d more %s begin as friends arrive." % [waiting, "tale" if waiting == 1 else "tales"], 18, Color("bfb0cc"))
		later.name = "TalesWaiting"
		app.content.add_child(later)

# A friend's tale that waits on more than their being here: what it needs.
func locked_card(item: Dictionary) -> void:
	var box := MoonUI.card(app.content)
	box.get_parent().name = "TaleLocked_" + item.id
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	row.add_child(MoonUI.image(familiar(item).portrait, Vector2(78, 84)))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	text.add_child(MoonUI.label(item.name, 24, MoonUI.GOLD))
	var need := MoonUI.label(domain.format_line(item.id, str(item.locked)), 18, Color("bfb0cc"))
	need.name = "TaleLockedNeed_" + item.id
	text.add_child(need)

func rank(id: String) -> int:
	match domain.status(id):
		"active": return 0 if domain.ready(id) else 1
		"available": return 2
	return 3

func familiar(item: Dictionary) -> Dictionary:
	return app.catalog.find_entry("familiars", item.familiar)

func card(item: Dictionary) -> void:
	# As this player knows it, which may be an older telling.
	item = domain.tale(item.id)
	var box := MoonUI.card(app.content)
	box.get_parent().name = "Tale_" + item.id
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var guest: Dictionary = domain.memory(item.id).get("keeper", {}) if domain.done(item.id) else {}
	row.add_child(MoonUI.image(familiar(item).portrait, Vector2(78, 84)))
	if not guest.is_empty(): row.add_child(app.atelier_view.keeper_view.portrait(guest.appearance, 105, "TaleCardKeeper_" + item.id))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	var status := domain.status(item.id)
	text.add_child(MoonUI.label(item.name + ("  ✦" if status == "done" else ""), 24, MoonUI.GOLD))
	match status:
		"available":
			text.add_child(MoonUI.label(item.offer, 18, Color("d8cce4")))
			add_button(box, "Hear %s out" % familiar(item).name, open.bind(item.id), "TaleBegin_" + item.id)
		"done":
			text.add_child(MoonUI.label(str(domain.say(item.id, item.ending).back()), 18, Color("d8cce4")))
			if guest.is_empty():
				var shown := illustration(item, 170)
				if shown != null: box.add_child(shown)
			var kept := MoonUI.label("Yours to keep: " + kept_text(item), 17, Color("e7a3c0"))
			kept.name = "TaleKept_" + item.id
			box.add_child(kept)
			var again := MoonUI.button("Remember it", remember.bind(item.id))
			again.name = "TaleMemory_" + item.id
			again.add_theme_font_size_override("font_size", 18)
			box.add_child(again)
			if not domain.redesign_scene(item.id).is_empty(): add_button(box, domain.redesign_word(item.id, "visit"), visit.bind(item.id), "TaleVisit_" + item.id)
			if item.has("practice"):
				var practise := MoonUI.button(str(item.practice.button), practise_with.bind(item.id))
				practise.name = "TalePractice_" + item.id
				practise.add_theme_font_size_override("font_size", 18)
				box.add_child(practise)
		"active":
			var current := domain.stage(item.id)
			text.add_child(MoonUI.label("Part %d of %d · %s" % [domain.stage_number(item.id), domain.path(item.id).size(), current.title], 18, Color("d8cce4")))
			stage_body(box, item, current)

func stage_body(box: VBoxContainer, item: Dictionary, current: Dictionary) -> void:
	var progress: Dictionary = domain.record().active[item.id]
	match str(current.type):
		"gather":
			for index in current.conditions.size():
				var condition: Dictionary = current.conditions[index]
				var done := domain.met(condition, progress)
				var line := MoonUI.label(("✓ " if done else "○ ") + str(condition.text), 19, MoonUI.IVORY if done else Color("bfb0cc"))
				line.name = "TaleIdea_%s_%d" % [item.id, index]
				box.add_child(line)
			if domain.ready(item.id):
				add_button(box, "Tell %s" % familiar(item).name, advance.bind(item.id, ""), "TaleContinue_" + item.id)
			else:
				var need := int(current.need)
				box.add_child(MoonUI.label(("Any %d of these, in any way you like. " % need if need < current.conditions.size() else "") + domain.hint(item.id, current), 17, Color("bfb0cc")))
				guide(box, item, current)
				pass_button(box, item, current)
		"give":
			var ready := domain.offerings_ready(item.id)
			for offering in ready:
				var recipe: Dictionary = app.catalog.find_entry("recipes", offering)
				add_button(box, "Give %s (%d brewed)" % [MoonCatalog.one(recipe.name), int(app.state.value.offerings[offering])], advance.bind(item.id, offering), "TaleGive_%s_%s" % [item.id, offering])
			if ready.is_empty():
				box.add_child(MoonUI.label(domain.hint(item.id, current), 17, Color("bfb0cc")))
				guide(box, item, current)
			pass_button(box, item, current)
		"choose", "talk", "conversation":
			add_button(box, "Talk to %s" % familiar(item).name, open.bind(item.id), "TaleTalk_" + item.id)
			if current.has("hint"): box.add_child(MoonUI.label(domain.hint(item.id, current), 17, Color("bfb0cc")))
		"arrange":
			box.add_child(picture(item.id, str(current.scene), 170))
			add_button(box, str(current.title), open.bind(item.id), "TaleArrange_" + item.id)
		"keeper":
			if domain.ready(item.id):
				add_button(box, "Talk to %s" % familiar(item).name, open.bind(item.id), "TaleTalk_" + item.id)
			else:
				box.add_child(MoonUI.label("Make a Keeper in the Atelier first; any Keeper will do.", 17, Color("bfb0cc")))
				guide(box, item, {"go": "Atelier"})
				pass_button(box, item, current)
		"name":
			add_button(box, str(current.title), open.bind(item.id), "TaleName_" + item.id)
		"stars":
			add_button(box, "Talk to %s" % familiar(item).name, open.bind(item.id), "TaleTalk_" + item.id)
			if current.has("hint"): box.add_child(MoonUI.label(domain.hint(item.id, current), 17, Color("bfb0cc")))
		"experiment":
			add_button(box, "Join %s at the workbench" % familiar(item).name, open.bind(item.id), "TaleExperiment_" + item.id)
			if current.has("hint"): box.add_child(MoonUI.label(domain.hint(item.id, current), 17, Color("bfb0cc")))

# An optional part can always be left for another telling.
func pass_button(box: VBoxContainer, item: Dictionary, current: Dictionary) -> void:
	if not current.get("optional", false): return
	var leave := MoonUI.button(str(current.get("pass", "Skip this part")), func() -> void:
		if str(domain.stage(item.id).get("id", "")) != str(current.id): return
		var naming := str(current.type) == "name"
		app.close_overlay()
		after(item.id, domain.pass_by(item.id), naming), app.store.writable)
	leave.name = "TalePass_" + item.id
	leave.add_theme_font_size_override("font_size", 18)
	box.add_child(leave)

func guide(box: VBoxContainer, item: Dictionary, current: Dictionary) -> void:
	if not current.has("go"): return
	var go := MoonUI.button("Go to %s" % current.go, app.go_to.bind(str(current.go), ""))
	go.name = "TaleGo_" + item.id
	go.add_theme_font_size_override("font_size", 18)
	box.add_child(go)

func add_button(box: VBoxContainer, text: String, action: Callable, node_name: String) -> void:
	var button := MoonUI.button(text, action, app.store.writable)
	button.name = node_name
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(button)

func kept_text(item: Dictionary) -> String:
	var parts: Array = []
	var reward: Dictionary = item.reward
	if reward.has("palette"): parts.append("the colour " + str(MoonWandering.shared_data().palettes[reward.palette].name))
	if reward.has("look"): parts.append("the look " + str(app.wardrobe.look(reward.look).name))
	if reward.has("light"): parts.append("the light " + str(app.sanctuary.atmosphere(reward.light).name))
	if reward.has("note"): parts.append("a story about " + str(familiar(item).name))
	if parts.size() <= 1: return "".join(parts)
	return ", ".join(parts.slice(0, parts.size() - 1)) + " and " + str(parts.back())

# --- Conversations -------------------------------------------------------

# Opens whatever this tale has to say now: the offer, a conversation or a
# choice. Gather and give stages are continued from their card.
func open(id: String) -> void:
	var item := domain.tale(id)
	match domain.status(id):
		"available": offer(item)
		"active":
			var current := domain.stage(id)
			match str(current.type):
				"choose": choose(item, current)
				"talk": talk(item, current)
				"conversation": converse(id, domain.resume_beat(id))
				"arrange": arrange(id)
				"keeper": cast(id)
				"name": name_it(id)
				"experiment": experiment(id)
				"stars": sky(id)
				_: app.show_page("Journal")

func scene(item: Dictionary, footer: String, footer_action: Callable = Callable(), portrait_height: float = 206, beat_pose: String = "") -> VBoxContainer:
	var box: VBoxContainer = app.moment(app.dialog(item.name, footer, footer_action))
	box.name = "TaleDialog"
	if app.store.unsaved:
		# Behind this page, the line that usually says so cannot be seen.
		var note := MoonUI.label("This could not be saved just now. Your place is kept while the game stays open, and each step tries again.", 17, Color("e7a3c0"))
		note.name = "TaleUnsaved"
		box.add_child(note)
	if portrait_height <= 0.0: return box
	var holder := CenterContainer.new()
	box.add_child(holder)
	# A part of the tale may show the familiar in a pose of its own, and a
	# beat may change it from there on (TALE_AUTHORING.md, "poses").
	var pose := beat_pose if not beat_pose.is_empty() else str(domain.stage(str(item.get("id", ""))).get("pose", ""))
	var portrait := MoonUI.image(pose if ResourceLoader.exists(pose) else familiar(item).portrait, Vector2(portrait_height * 0.92, portrait_height))
	portrait.name = "TalePortrait"
	portrait.set_meta("art", pose if ResourceLoader.exists(pose) else familiar(item).portrait)
	holder.add_child(portrait)
	return box

# An illustration: a picture file, or a tale's arranged scene, drawn layer
# by layer. Layers that fill the frame line up by themselves; a scene with a
# canvas keeps its proportions, and places each piece that has an `at`.
# A missing file is left out (and reported), never drawn as a stand-in over
# the rest of the scene.
#
# `arrangement` and `phase` draw the scene some other way than it stands.
func picture(id: String, scene_id: String, height: float, path: String = "", arrangement: Dictionary = {}, phase: String = "") -> Control:
	var frame := Control.new()
	frame.name = "TaleScene_" + (scene_id if path.is_empty() else "picture")
	frame.custom_minimum_size = Vector2(0, height)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var layers: Array = [{"art": path, "tint": Color.WHITE}] if not path.is_empty() else domain.scene_layers(id, scene_id, arrangement, phase)
	var canvas := Vector2.ZERO if not path.is_empty() else MoonTales.scene_canvas(scene_id)
	var holder: Control = frame
	if canvas != Vector2.ZERO:
		var fit := AspectRatioContainer.new()
		fit.name = "SceneCanvas"
		fit.ratio = canvas.x / canvas.y
		fit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(fit)
		holder = Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fit.add_child(holder)
	for layer in layers:
		if layer.has("keeper"):
			holder.add_child(framed_keeper(layer, canvas))
			continue
		if not ResourceLoader.exists(str(layer.art)):
			push_warning("Missing scene art, left out: " + str(layer.art))
			continue
		var image := MoonUI.image(str(layer.art), Vector2.ZERO)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if canvas != Vector2.ZERO and layer.has("at") and image.texture != null:
			# Its own size, at its own place, scaled with the whole.
			var corner: Vector2 = layer.at / canvas
			var far: Vector2 = (layer.at + image.texture.get_size()) / canvas
			image.anchor_left = corner.x
			image.anchor_top = corner.y
			image.anchor_right = far.x
			image.anchor_bottom = far.y
			image.offset_left = 0
			image.offset_top = 0
			image.offset_right = 0
			image.offset_bottom = 0
			image.stretch_mode = TextureRect.STRETCH_SCALE
		image.modulate = layer.tint
		image.set_meta("art", layer.art)
		holder.add_child(image)
	return frame

# A Keeper inside a painted frame: fills the opening, cut off at its edges as a
# picture is by its frame. Drawn by the Atelier's own code.
func framed_keeper(layer: Dictionary, canvas: Vector2) -> Control:
	var opening := Control.new()
	opening.name = "SceneKeeper_" + str(layer.keeper)
	opening.clip_contents = true
	opening.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var far: Vector2 = (layer.at + layer.size) / canvas
	opening.anchor_left = layer.at.x / canvas.x
	opening.anchor_top = layer.at.y / canvas.y
	opening.anchor_right = far.x
	opening.anchor_bottom = far.y
	var portrait := MoonKeeperPortrait.new()
	var frame: Array = portrait.registry.entry("bases", layer.appearance.base).canvas
	var fill := AspectRatioContainer.new()
	fill.ratio = float(frame[0]) / float(frame[1])
	fill.stretch_mode = AspectRatioContainer.STRETCH_COVER
	# What has to go goes from below: never the hair.
	fill.alignment_vertical = AspectRatioContainer.ALIGNMENT_BEGIN
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	portrait.set_appearance(layer.appearance)
	var surface: Dictionary = layer.get("surface", {})
	if surface.is_empty():
		opening.add_child(fill)
		fill.add_child(portrait)
		return opening
	# Codex's recipe (Selene's gallery): the Keeper is drawn off screen at the
	# opening's size, then shown through a shader that lets a little of the
	# painted wall through, warms and cools it faintly, and keeps it inside the
	# arch's mask. The saved Keeper and the painting are never changed.
	var drawn := SubViewport.new()
	drawn.transparent_bg = true
	drawn.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	drawn.add_child(fill)
	fill.add_child(portrait)
	var shown := TextureRect.new()
	shown.name = "SceneKeeperSurface"
	shown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shown.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shown.stretch_mode = TextureRect.STRETCH_SCALE
	shown.add_child(drawn)
	shown.texture = drawn.get_texture()
	var look := ShaderMaterial.new()
	look.shader = SURFACE
	look.set_shader_parameter("wall", load(str(surface.wall)))
	look.set_shader_parameter("mask", load(str(surface.mask)))
	look.set_shader_parameter("region", Vector4(layer.at.x / canvas.x, layer.at.y / canvas.y, layer.size.x / canvas.x, layer.size.y / canvas.y))
	look.set_shader_parameter("canvas", canvas)
	look.set_shader_parameter("portrait", float(surface.get("portrait", 1.0)))
	var warm: Array = surface.get("warm", [0, 0, 0])
	var cool: Array = surface.get("cool", [0, 0, 0])
	look.set_shader_parameter("warm", Vector3(warm[0], warm[1], warm[2]))
	look.set_shader_parameter("cool", Vector3(cool[0], cool[1], cool[2]))
	look.set_shader_parameter("soften", float(surface.get("soften", 0.0)))
	shown.material = look
	# Laid out at the size it is shown, however the page is laid out, but
	# drawn at twice the screen's own pixels and smoothed down to them: the
	# Keeper's large layers shrunk straight into a small frame step their edges
	# against the painted stone (Codex, MSG-0125). The saved Keeper, mask and
	# recipe are unchanged.
	drawn.size_2d_override_stretch = true
	shown.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var fit := func() -> void:
		var pixels: Vector2 = shown.size * shown.get_global_transform_with_canvas().get_scale().abs() * 2.0
		drawn.size_2d_override = Vector2i(maxi(1, ceili(shown.size.x)), maxi(1, ceili(shown.size.y)))
		drawn.size = Vector2i(clampi(ceili(pixels.x), 1, 2048), clampi(ceili(pixels.y), 1, 2048))
	shown.item_rect_changed.connect(fit)
	opening.add_child(shown)
	return opening

# The height that shows a scene as large as the screen comfortably allows. Most
# are wide and 250 suits them. A tall painting, or one whose changes are small,
# takes the width of the page and is never cropped to a wide frame.
func roomy(scene_id: String) -> float:
	var canvas := MoonTales.scene_canvas(scene_id)
	if canvas == Vector2.ZERO or (canvas.y <= canvas.x and not MoonTales.scene_def(scene_id).has("growth")): return 250.0
	var page: Vector2 = app.get_viewport_rect().size
	return clampf((page.x - 60.0) * canvas.y / canvas.x, 170.0, page.y * 0.46)

static func grows(scene_id: String) -> bool:
	return MoonTales.scene_def(scene_id).has("growth")

# As large as the page allows for what grows, whose changes are small.
# A growing scene, or a painting taller than it is wide (Wisp's Moonwater), is
# shown large; anything else at the size asked for.
func shown_height(scene_id: String, otherwise: float) -> float:
	if grows(scene_id): return roomy(scene_id)
	var canvas := MoonTales.scene_canvas(scene_id)
	# A little less than a garden: these pages carry a few lines and a button too.
	return minf(roomy(scene_id), app.get_viewport_rect().size.y * 0.4) if canvas.y > canvas.x else otherwise

# Something that has just grown: as it was, giving way to as it is. Under
# reduced motion it is simply as it is.
func grown_picture(id: String, scene_id: String, phase: String) -> Control:
	var now := picture(id, scene_id, roomy(scene_id), "", {}, phase)
	var earlier := MoonTales.phase_before(scene_id, phase)
	if calm() or earlier.is_empty(): return now
	var before := picture(id, scene_id, 0, "", {}, earlier)
	before.name = "TaleGrewFrom"
	before.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	now.add_child(before)
	now.ready.connect(func() -> void:
		var turning := before.create_tween()
		turning.tween_interval(0.35)
		turning.tween_property(before, "modulate:a", 0.0, 1.1).set_trans(Tween.TRANS_SINE)
		turning.tween_callback(before.queue_free), CONNECT_ONE_SHOT)
	return now

# --- A sky that wakes (Nyx) ------------------------------------------------

# A sky as it stands: the painting, the awake groups' trails, one layer of
# stars, each registered in the painting's own pixels and scaled with it.
# `touch` (given while stars are waiting) hears a tap, in
# the painting's pixels. The newest group fades in unless motion is reduced.
func sky_picture(entry: Dictionary, shape: String, awake: int, height: float, touch: Callable = Callable(), arriving_group: bool = false) -> Control:
	var sky := MoonTales.sky_def(str(entry.sky))
	var canvas := Vector2(sky.canvas[0], sky.canvas[1])
	var frame := Control.new()
	frame.name = "TaleSky"
	frame.custom_minimum_size = Vector2(0, height)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fit := AspectRatioContainer.new()
	fit.ratio = canvas.x / canvas.y
	fit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(fit)
	var holder := Control.new()
	holder.name = "SkyCanvas"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fit.add_child(holder)
	var layers := MoonTales.sky_layers(entry, shape, awake)
	var before := MoonTales.sky_layers(entry, shape, awake - 1) if arriving_group and awake > 0 and not calm() else []
	for index in layers.size():
		var layer: Dictionary = layers[index]
		var image := sky_layer(layer, canvas)
		if image == null: continue
		holder.add_child(image)
		# The new trail and stars arrive; the stars before them give way.
		if not before.is_empty() and (index == layers.size() - 1 or index == awake):
			image.modulate.a = 0.0
			image.ready.connect(func() -> void: image.create_tween().tween_property(image, "modulate:a", 1.0, 1.1).set_trans(Tween.TRANS_SINE), CONNECT_ONE_SHOT)
	if not before.is_empty():
		var old := sky_layer(before.back(), canvas)
		if old != null:
			old.name = "SkyStarsBefore"
			holder.add_child(old)
			old.ready.connect(func() -> void:
				var going := old.create_tween()
				going.tween_property(old, "modulate:a", 0.0, 1.1).set_trans(Tween.TRANS_SINE)
				going.tween_callback(old.queue_free), CONNECT_ONE_SHOT)
	if touch.is_valid():
		var hearing := Control.new()
		hearing.name = "SkyTouch"
		hearing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hearing.mouse_filter = Control.MOUSE_FILTER_STOP
		holder.add_child(hearing)
		hearing.gui_input.connect(func(event: InputEvent) -> void:
			# A touch, not a hold or a drag: one group for one tap (Nyx contract 3).
			var pressed: bool = (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.pressed)
			if not pressed or hearing.size.x <= 0.0: return
			hearing.accept_event()
			touch.call(event.position / hearing.size * canvas))
	return frame

func sky_layer(layer: Dictionary, canvas: Vector2) -> TextureRect:
	if not ResourceLoader.exists(str(layer.art)):
		push_warning("Missing sky art, left out: " + str(layer.art))
		return null
	var image := MoonUI.image(str(layer.art), Vector2.ZERO)
	if image.texture == null: return null
	var corner := Vector2(layer.at[0], layer.at[1])
	image.anchor_left = corner.x / canvas.x
	image.anchor_top = corner.y / canvas.y
	image.anchor_right = (corner.x + image.texture.get_size().x) / canvas.x
	image.anchor_bottom = (corner.y + image.texture.get_size().y) / canvas.y
	image.offset_left = 0
	image.offset_top = 0
	image.offset_right = 0
	image.offset_bottom = 0
	image.stretch_mode = TextureRect.STRETCH_SCALE
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.set_meta("art", layer.art)
	return image

# As large as the page comfortably allows, leaving room for a line and the
# buttons. `share` of the page's height: less where more must fit below it
# (three shapes to choose from; a few lines and a button).
func sky_height(entry: Dictionary, share: float = 0.42) -> float:
	var sky := MoonTales.sky_def(str(entry.sky))
	var page: Vector2 = app.get_viewport_rect().size
	return clampf((page.x - 60.0) * float(sky.canvas[1]) / float(sky.canvas[0]), 170.0, page.y * share)

# A finished sky from an earlier part of this tale, every star awake.
func kept_sky_picture(id: String, stage_id: String, height: float = -1.0, share: float = 0.3) -> Control:
	var kept := domain.kept_sky(id, stage_id)
	if kept.is_empty():
		# Still being told: the sky as it stands, all awake by now.
		for entry in domain.tale(id).get("stages", []):
			if entry.get("id") == stage_id and domain.active(id):
				var shape := str(domain.record().active[id].picks.get(stage_id, ""))
				if not shape.is_empty(): kept = {"entry": entry, "shape": shape, "awake": MoonTales.sky_groups(entry, shape)}
	if kept.is_empty(): return Control.new()
	return sky_picture(kept.entry, kept.shape, kept.awake, height if height > 0.0 else sky_height(kept.entry, share))

# The sky part: choose a shape, then wake it a group at a time. The
# instruction stays until every group is awake; nothing can be done wrong.
func sky(id: String, said_lines: Array = [], woke: bool = false) -> void:
	var item := domain.tale(id)
	var current := domain.sky_stage(id)
	if current.is_empty(): return
	var shape := domain.sky_choice(id)
	var awake := domain.stars_awake(id)
	var groups := MoonTales.sky_groups(current, shape) if not shape.is_empty() else 0
	var box := scene(item, "Not now", Callable(), 96)
	box.get_parent().name = "TaleSkyView"
	if shape.is_empty() and said_lines.is_empty(): lines(box, domain.say(id, MoonTales.as_lines(current.get("prompt", []))))
	var listening := not shape.is_empty() and awake < groups
	box.add_child(sky_picture(current, shape, awake, sky_height(current, 0.42 if not shape.is_empty() else 0.24), touch_sky.bind(id, str(current.id), awake + 1) if listening else Callable(), woke))
	for line in said_lines:
		var said_line := MoonUI.label(str(line), 20, Color("e7a3c0"))
		said_line.name = "TaleSkyLine"
		box.add_child(said_line)
	if shape.is_empty():
		var ask := MoonUI.label(domain.format_line(id, str(current.ask)), 21, MoonUI.GOLD)
		ask.name = "TaleAsk"
		box.add_child(ask)
		for option in current.options:
			add_button(box, str(option.text), pick_sky.bind(id, str(current.id), str(option.id)), "TaleSkyShape_%s_%s" % [id, option.id])
		return
	if listening:
		var told := MoonUI.label(str(current.instruction), 19, MoonUI.GOLD)
		told.name = "TaleSkyInstruction"
		box.add_child(told)
		if awake > 0:
			var count := MoonUI.label("Group %d of %d" % [awake, groups], 17, Color("bfb0cc"))
			count.name = "TaleSkyCount"
			box.add_child(count)
		add_button(box, str(current.wake), wake_sky.bind(id, str(current.id), awake + 1), "TaleSkyWake_" + id)
		if awake == 0: add_button(box, str(current.again), again_sky.bind(id, str(current.id)), "TaleSkyAgain_" + id)
		return
	var count_done := MoonUI.label("Group %d of %d" % [groups, groups], 17, Color("bfb0cc"))
	count_done.name = "TaleSkyCount"
	box.add_child(count_done)
	add_button(box, str(current.get("done", "Carry on")), advance.bind(id, "", str(current.id)), "TaleSkyDone_" + id)

func pick_sky(id: String, stage_id: String, option_id: String) -> void:
	if str(domain.stage(id).get("id", "")) != stage_id: return
	var result := domain.choose_sky(id, option_id)
	if not result.ok:
		app.toast.text = result.message
		return
	keep()
	app.audio.play_cue("select")
	sky(id, result.lines)

func again_sky(id: String, stage_id: String) -> void:
	if str(domain.stage(id).get("id", "")) != stage_id: return
	if not domain.clear_sky(id).ok: return
	keep()
	sky(id)

# A tap near the stars that wake next. Anywhere else, nothing.
func touch_sky(point: Vector2, id: String, stage_id: String, group: int) -> void:
	var current := domain.sky_stage(id)
	if current.is_empty() or str(current.id) != stage_id: return
	if MoonTales.sky_hears(current, domain.sky_choice(id), group - 1, point): wake_sky(id, stage_id, group)

func wake_sky(id: String, stage_id: String, group: int) -> void:
	if str(domain.stage(id).get("id", "")) != stage_id: return
	var result := domain.wake_stars(id, group)
	if not result.ok: return
	keep()
	app.audio.play_cue("discovery" if int(result.awake) >= MoonTales.sky_groups(domain.sky_stage(id), domain.sky_choice(id)) else "craft")
	sky(id, result.lines, true)

# What a finished tale looks like: its last scene as it was arranged, its
# closing picture, or the cauldron that goes on being used. Null if none.
func illustration(item: Dictionary, height: float) -> Control:
	var found := domain.discovery(item.id, str(item.get("ending_discovery", "")))
	if not found.is_empty(): return found_there(str(item.ending_discovery), found, height)
	if item.has("ending_sky"): return kept_sky_picture(item.id, str(item.ending_sky), height)
	# As the tale keeps it: never a redesign, open or confirmed.
	if item.has("ending_scene"):
		# A fixed scene is as it was painted, with whoever was hung in it.
		if MoonTales.scene_def(str(item.ending_scene)).get("fixed", false): return picture(item.id, str(item.ending_scene), height)
		var kept := domain.kept_arrangement(item.id, str(item.ending_scene))
		return picture(item.id, str(item.ending_scene), height, "", kept) if not kept.is_empty() else null
	if item.has("ending_picture"): return picture(item.id, "", height, str(item.ending_picture))
	if item.has("practice") and not domain.practice_scene(item.id).is_empty(): return picture(item.id, domain.practice_scene(item.id), height)
	return null

# The approved painting of how a tale ended, as its record has it (Treatment
# B, Eren, December 24), or "" to leave the page as it was: no such art, an
# answer the record does not hold, or a missing file. Chosen as the page is
# drawn, so no save changes. `stage` is a conversation being shown; "" is the
# ending page, its retelling and the Memory.
func ending_painting(id: String, stage: String = "") -> String:
	var art: Dictionary = domain.tale(id).get("ending_art", {})
	if art.is_empty() or (not stage.is_empty() and stage != str(art.get("from", ""))): return ""
	var path := str(art.get("picture", ""))
	if art.has("by"): path = str(art.by.get(domain.recorded_option(id, str(art.scene), str(art.category)), ""))
	return path if not path.is_empty() and ResourceLoader.exists(path) else ""

# The painting across the page, PAINTING_INSET from its sides (safe areas
# kept), and below it the words set in to the usual PROSE_INSET: the box
# returned is where they go. The whole frame shows, never cropped.
const PAINTING_INSET := 18
const PROSE_INSET := 28
func painted(box: VBoxContainer, path: String) -> VBoxContainer:
	app.dialog_margin.set_meta("sides", PAINTING_INSET)
	app.apply_safe_area()
	var plate := MoonUI.image(path, Vector2.ZERO)
	plate.name = "TaleEndingArt"
	plate.set_meta("art", path)
	plate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ratio := float(plate.texture.get_height()) / float(plate.texture.get_width())
	plate.resized.connect(func() -> void:
		var tall := minf(roundf(plate.size.x * ratio), 480.0)
		if absf(plate.custom_minimum_size.y - tall) >= 1.0: plate.custom_minimum_size.y = tall)
	box.add_child(plate)
	var inset := MarginContainer.new()
	inset.name = "TaleProse"
	inset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right"]: inset.add_theme_constant_override("margin_" + side, PROSE_INSET - PAINTING_INSET)
	box.add_child(inset)
	var prose := VBoxContainer.new()
	prose.add_theme_constant_override("separation", box.get_theme_constant("separation"))
	inset.add_child(prose)
	return prose

func calm() -> bool:
	return bool(app.state.value.settings.reduced_motion)

# What was found at the workbench: the notebook's own page, or a small still
# picture of it with its name where there is only room for that.
func found_there(experiment_id: String, found: Dictionary, height: float) -> Control:
	var of := MoonExperiments.def(experiment_id)
	if height > 200: return MoonNotebookPage.new(of, found, calm())
	var small := VBoxContainer.new()
	small.name = "TaleDiscovery"
	var holder := CenterContainer.new()
	small.add_child(holder)
	var shown := MoonWorkbenchPicture.new(of, true, height)
	shown.show_discovery(found)
	holder.add_child(shown)
	var called := MoonUI.label(MoonExperiments.word(of, found, "name"), 19, MoonUI.GOLD)
	called.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	small.add_child(called)
	return small

# Everything laid out on the bench, each with what is known of it.
func specimens(box: VBoxContainer, experiment_id: String) -> void:
	for specimen in MoonExperiments.def(experiment_id).specimens:
		var row := HBoxContainer.new()
		row.name = "TaleSpecimen_" + specimen.id
		box.add_child(row)
		row.add_child(MoonUI.image(str(specimen.art), Vector2(66, 77)))
		var text := VBoxContainer.new()
		text.add_theme_constant_override("separation", 2)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(text)
		text.add_child(MoonUI.label(str(specimen.name), 19, MoonUI.GOLD))
		text.add_child(MoonUI.label(str(specimen.about), 18))

# The bench as it was when the player chose what to remember, going quiet.
func fading(box: VBoxContainer, id: String, experiment_id: String) -> void:
	var shown := MoonWorkbenchPicture.new(MoonExperiments.def(experiment_id), calm())
	shown.name = "TaleFading"
	box.add_child(shown)
	var found := domain.discovery(id, experiment_id)
	if found.is_empty(): return
	shown.show_discovery(found)
	shown.fade_away()

func experiment(id: String) -> void:
	MoonWorkbenchView.new(self).open(id)

# From one part straight into the next, where nothing needs saying between.
func go_on(id: String, result: Dictionary) -> void:
	if not result.ok:
		app.toast.text = str(result.message)
		return
	app.close_overlay()
	app.act(result)
	open(id)

func lines(box: VBoxContainer, text: Array) -> void:
	for line in text:
		var label := MoonUI.label(str(line), 21)
		label.name = "TaleLine"
		box.add_child(label)

func offer(item: Dictionary) -> void:
	var box := scene(item, str(item.get("decline", "Not now")), decline.bind(item.familiar))
	lines(box, domain.say(item.id, item.opening))
	add_button(box, str(item.accept), begin.bind(item.id), "TaleAccept_" + item.id)

func decline(familiar_id: String) -> void:
	if familiar_id not in declined: declined.append(familiar_id)
	app.close_overlay()

func begin(id: String) -> void:
	var result := domain.start(id)
	if not result.ok:
		app.close_overlay()
		app.status = result.message
		app.toast.text = result.message
		return
	result["cue"] = "discovery"
	app.close_overlay()
	app.act(result)
	var item := domain.tale(id)
	# A first part that happens with the familiar carries straight on: they have
	# just been answered, and a page that only says so would keep them waiting.
	if str(domain.stage(id).type) in MoonTales.TALK_TYPES:
		open(id)
		return
	var box := scene(item, "Back to the journal", back_to_journal)
	lines(box, ["%s begins." % item.name])
	var first := MoonUI.label("First: " + str(domain.stage(id).title), 21, MoonUI.GOLD)
	first.name = "TaleFirstStep"
	box.add_child(first)
	if domain.stage(id).has("hint"): box.add_child(MoonUI.label(domain.hint(id, domain.stage(id)), 18, Color("d8cce4")))

func back_to_journal() -> void:
	app.close_overlay()
	app.show_page("Journal")

func talk(item: Dictionary, current: Dictionary) -> void:
	var box := scene(item, "Not now")
	if current.has("picture"): box.add_child(picture(item.id, "", 220, str(current.picture)))
	lines(box, [current.title])
	add_button(box, "Listen", advance.bind(item.id, ""), "TaleListen_" + item.id)

func choose(item: Dictionary, current: Dictionary, reply: String = "") -> void:
	var box := scene(item, "Not now")
	if current.has("picture"): box.add_child(picture(item.id, "", 220, str(current.picture)))
	if current.has("scene"): box.add_child(picture(item.id, str(current.scene), shown_height(str(current.scene), 220)))
	lines(box, domain.say(item.id, MoonTales.as_lines(current.prompt)))
	if not reply.is_empty():
		var answer := MoonUI.label(reply, 20, Color("e7a3c0"))
		answer.name = "TaleReply"
		box.add_child(answer)
	for option in current.options:
		add_button(box, str(option.text), pick.bind(item.id, str(option.id)), "TaleOption_%s_%s" % [item.id, option.id])

# The pose a beat shows: the last one a beat up to here gave, if any.
static func pose_at(beats: Array, index: int) -> String:
	for back in range(mini(index, beats.size() - 1), -1, -1):
		if beats[back].has("pose"): return str(beats[back].pose)
	return ""

# A conversation, one beat at a time: lines, and sometimes a question.
# Every answer moves it on and is saved at once, so leaving mid-way loses
# nothing; it picks up after the last answer given.
func converse(id: String, index: int, reply: Array = []) -> void:
	var item := domain.tale(id)
	var current := domain.stage(id)
	var beats: Array = current.get("beats", [])
	index = domain.next_beat(id, index)
	var opened := str(current.get("id", ""))
	if index >= beats.size():
		# A conversation that ends on a question: the reply first, then on.
		if not reply.is_empty():
			var last := scene(item, "Not now", Callable(), 206, pose_at(beats, beats.size() - 1))
			for line in reply:
				var answer := MoonUI.label(str(line), 20, Color("e7a3c0"))
				answer.name = "TaleReply"
				last.add_child(answer)
			if beats.back().has("scene"):
				last.add_child(picture(id, str(beats.back().scene), roomy(str(beats.back().scene))))
				last.move_child(last.get_child(-1), last.get_child_count() - 1 - reply.size())
			add_button(last, "Carry on", turn.bind(id, opened, beats.size()), "TaleBeatNext_" + id)
			return
		advance(id, "")
		return
	var beat: Dictionary = beats[index]
	# Where the ending painting is first shown (Wisp at home), it is the picture.
	var painting := ending_painting(id, opened)
	var box := scene(item, "Not now", Callable(), 0 if beat.has("page") or not painting.is_empty() else (116 if beat.has("specimens") or beat.has("fading") or beat.has("scene") or beat.has("sky") else 206), pose_at(beats, index))
	# Each beat arrives softly, like a page turning.
	app.effects.enter(box)
	if not painting.is_empty(): box = painted(box, painting)
	# Growing is heard as well as seen; the last of it more fully.
	var grew: bool = index == 0 and arriving == opened and current.has("grown")
	if beat.has("cue"): app.audio.play_cue(str(beat.cue))
	elif grew: app.audio.play_cue("discovery" if MoonTales.full_grown(MoonTales.scene_def(str(current.grown.scene)), str(current.grown.phase)) else "craft")
	elif index > 0 or not reply.is_empty(): app.audio.play_cue("page")
	if beat.has("picture"): box.add_child(picture(id, "", 206, str(beat.picture)))
	# Smaller where a question and its answers follow, so they fit beneath it.
	if beat.has("sky"): box.add_child(kept_sky_picture(id, str(beat.sky), -1.0, 0.24 if beat.has("options") else 0.3))
	# What was made together, as it stands.
	if beat.has("scene"):
		# Something that grew just now is seen growing. Smaller where a
		# question and its answers follow (Selene's gallery), so they fit.
		arriving = ""
		box.add_child(grown_picture(id, str(beat.scene), str(current.grown.phase)) if grew else picture(id, str(beat.scene), shown_height(str(beat.scene), 120 if beat.has("options") else 220)))
	for line in reply:
		var answer := MoonUI.label(str(line), 20, Color("e7a3c0"))
		answer.name = "TaleReply"
		box.add_child(answer)
	if beat.has("fading"): fading(box, id, str(beat.fading))
	if beat.has("page"): box.add_child(found_there(str(beat.page), domain.discovery(id, str(beat.page)), 250))
	lines(box, domain.say(id, beat.get("lines", [])))
	if beat.has("specimens"): specimens(box, str(beat.specimens))
	if beat.has("options"):
		var ask := MoonUI.label(str(domain.format_line(id, str(beat.ask))), 21, MoonUI.GOLD)
		ask.name = "TaleAsk"
		box.add_child(ask)
		for option in beat.options:
			var action := write_name.bind(id, index, str(option.id)) if option.get("write", false) else answer_beat.bind(id, index, str(option.id))
			add_button(box, domain.format_line(id, str(option.text)) if beat.has("names") else str(option.text), action, "TaleAnswer_%s_%s_%s" % [id, beat.id, option.id])
	else:
		add_button(box, str(beat.get("next", "Carry on")), turn.bind(id, opened, index + 1), "TaleBeatNext_" + id)

# The part just reached, while its first beat has yet to be shown; and until
# when a tap is the tail of the one before. Where one growth follows another
# in the same place, a double tap must not be two of them.
var arriving := ""
var quiet_until := 0
const QUIET := 450

# On to a beat, or past the last, if the part is still the one the button was for.
func turn(id: String, stage_id: String, index: int) -> void:
	if str(domain.stage(id).get("id", "")) != stage_id or Time.get_ticks_msec() < quiet_until: return
	converse(id, index)

func answer_beat(id: String, index: int, option_id: String, written: String = "") -> void:
	if index >= domain.stage(id).get("beats", []).size(): return
	var beat: Dictionary = domain.stage(id).beats[index]
	var result := domain.answer(id, str(beat.id), option_id, written)
	if not result.ok:
		app.toast.text = result.message
		return
	keep()
	converse(id, index + 1, result.lines)

static func field_style(field: LineEdit) -> void:
	for state in ["normal", "focus"]: field.add_theme_stylebox_override(state, MoonUI.style(Color("231e2c"), MoonUI.GOLD if state == "focus" else Color("56465f")))

# A name of the player's own for what they found, shown afterwards exactly as
# they wrote it. The names offered before are one tap back.
func write_name(id: String, index: int, option_id: String) -> void:
	var beat: Dictionary = domain.stage(id).beats[index]
	var option := MoonTales.option_of(beat, option_id)
	var box := scene(domain.tale(id), "Not now", Callable(), 150)
	box.name = "TaleWriteName"
	var asked := MoonUI.label(domain.format_line(id, str(option.prompt)), 21, Color("e7a3c0"))
	asked.name = "TaleReply"
	box.add_child(asked)
	var field := LineEdit.new()
	field.name = "DiscoveryNameField"
	field.max_length = MoonExperiments.MAX_NAME
	field.placeholder_text = "Up to %d letters" % MoonExperiments.MAX_NAME
	field_style(field)
	field.custom_minimum_size.y = 66
	field.add_theme_font_size_override("font_size", 23)
	box.add_child(field)
	var refused := MoonUI.label("", 18, Color("e7a3c0"))
	refused.name = "DiscoveryNameRefused"
	refused.hide()
	var settle_on := func() -> void:
		var name := MoonExperiments.tidy_name(field.text)
		if not MoonExperiments.valid_name(name):
			refused.text = "Nothing is written yet. Anything you like will do, or go back to the other names." if name.is_empty() else "Anything from one to %d letters, on one line." % MoonExperiments.MAX_NAME
			refused.show()
			return
		DisplayServer.virtual_keyboard_hide()
		answer_beat(id, index, option_id, name)
	field.text_submitted.connect(func(_text: String) -> void: settle_on.call())
	add_button(box, "That's what we'll call it", settle_on, "DiscoveryNameDone")
	box.add_child(refused)
	app.memories_view.link(box, "Back to the other names", "DiscoveryNameBack", func() -> void:
		DisplayServer.virtual_keyboard_hide()
		converse(id, index))

# Arranging a scene with the familiar: every category at once, the picture
# redrawn after each choice, and the familiar's reaction. Each choice is
# saved as it is made. There is no score and no wrong arrangement.
func arrange(id: String, reaction: String = "", chose: bool = false) -> void:
	var item := domain.tale(id)
	var redesigning := domain.redesigning(id) and not domain.active(id)
	var practising := not domain.active(id) and not redesigning
	var scene_data := MoonTales.scene_def(domain.arranging(id))
	if scene_data.is_empty(): return
	var at := 0
	if is_instance_valid(app.overlay) and app.overlay.has_meta("arranging") and app.overlay.get_meta("arranging") == id:
		at = (app.overlay.find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer).scroll_vertical
	var leave := leave_redesign.bind(id) if redesigning else Callable()
	# The more there is to choose, the smaller what stands above it, so that
	# the last choice and the way on are on the screen with the first.
	var crowded: bool = scene_data.categories.any(func(category: Dictionary) -> bool: return category.has("colors"))
	var box := scene(item, "Done" if practising else (domain.redesign_word(id, "cancel") if redesigning else "Not now"), leave, 90 if practising or redesigning or grows(str(scene_data.id)) else (76 if crowded else 112))
	app.overlay.set_meta("arranging", id)
	if redesigning:
		app.overlay.set_meta("back", leave)
		box.get_parent().name = "TaleRedesignView"
	if practising: box.get_parent().name = "TalePracticeView"
	var prompt := str(item.practice.prompt) if practising else ""
	# The prompt once, on arriving; after a choice, only what is said of it.
	if reaction.is_empty() and not chose:
		if redesigning: lines(box, [domain.redesign_word(id, "invite")] if not domain.redesign_word(id, "invite").is_empty() else [])
		else: lines(box, [domain.format_line(id, prompt)] if practising else domain.say(id, MoonTales.as_lines(domain.stage(id).prompt)))
	# A draft of something that grows starts small again, until it is previewed.
	var phases: Array = scene_data.get("growth", []) if redesigning else []
	# Every choice, and the way on, in reach below it on the phone, under the
	# space it keeps for its camera (seen on the Moto G, Playtest 53).
	var tall := minf(roomy(str(scene_data.id)), 225.0) if grows(str(scene_data.id)) else roomy(str(scene_data.id))
	if crowded and not practising: tall = minf(tall, 202.0)
	box.add_child(picture(id, scene_data.id, tall, "", {}, str(phases[0].id) if not phases.is_empty() else ""))
	if not reaction.is_empty():
		var said_line := MoonUI.label(reaction, 20, Color("e7a3c0"))
		said_line.name = "TaleReaction"
		box.add_child(said_line)
	if practising:
		# Beside the picture, so what a spell does is seen where it is cast.
		var tries := HBoxContainer.new()
		box.add_child(tries)
		app.memories_view.link(tries, str(item.practice.get("cast_button", "Cast it")), "TaleCastSpell", cast_spell.bind(id))
		app.memories_view.link(tries, "Surprise me", "TaleSpellSurprise", func() -> void:
			domain.surprise_practice(id)
			cast_spell(id))
	# Choosing redraws the dialog; it stays where the player had it.
	if at > 0: box.get_parent().set_deferred("scroll_vertical", at)
	var chosen := domain.selection(id, scene_data.id)
	for category in scene_data.categories:
		box.add_child(MoonUI.label(str(category.name), 22, MoonUI.GOLD))
		var grid := GridContainer.new()
		# Four sit in one row: a fourth on its own reads as something apart.
		grid.columns = 4 if category.options.size() == 4 else 3
		grid.name = "TaleSceneOptions_" + category.id
		box.add_child(grid)
		for option in category.options:
			var choice := MoonUI.button(("✓ " if chosen[category.id].option == option.id else "") + str(option.name), choose_part.bind(id, str(category.id), str(option.id), ""), app.store.writable or not domain.active(id))
			choice.name = "TaleSceneOption_%s_%s" % [category.id, option.id]
			choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			choice.add_theme_font_size_override("font_size", 17)
			choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(choice)
		if category.has("colors"):
			if category.has("colors_name"): box.add_child(MoonUI.label(str(category.colors_name), 20, MoonUI.GOLD))
			var colours := GridContainer.new()
			# Six colours sit in two even rows; four in one.
			colours.columns = 3 if category.colors.size() % 3 == 0 and category.colors.size() % 4 != 0 else 4
			colours.name = "TaleSceneColours_" + category.id
			box.add_child(colours)
			for entry in category.colors:
				var swatch := MoonUI.button(("✓ " if chosen[category.id].color == entry.id else "") + str(entry.name), choose_part.bind(id, str(category.id), str(chosen[category.id].option), str(entry.id)), app.store.writable or not domain.active(id))
				swatch.name = "TaleSceneColour_%s_%s" % [category.id, entry.id]
				swatch.add_theme_font_size_override("font_size", 16)
				swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var chip := ColorRect.new()
				chip.color = Color(entry.rgba[0], entry.rgba[1], entry.rgba[2])
				chip.custom_minimum_size = Vector2(0, 6)
				chip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
				chip.offset_top = -10
				chip.offset_bottom = -4
				chip.offset_left = 10
				chip.offset_right = -10
				chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
				swatch.add_child(chip)
				colours.add_child(swatch)
	if redesigning:
		add_button(box, domain.redesign_word(id, "preview"), preview_redesign.bind(id), "TaleRedesignPreview_" + id)
		return
	if not practising:
		add_button(box, str(domain.stage(id).get("done", "That's it")), advance.bind(id, "", str(domain.stage(id).get("id", ""))), "TaleArrangeDone_" + id)
		return
	var seen: Array = domain.seen_effects.get(id, [])
	if not seen.is_empty():
		var noted := MoonUI.label("So far this evening: " + ", ".join(seen) + ".", 17, Color("bfb0cc"))
		noted.name = "TaleSpellsSeen"
		box.add_child(noted)

# --- What a finished tale made, as it stands now --------------------------------

# The last arrangement confirmed, or else the first. The memory is elsewhere
# (Remember it) and is never changed from here. `word` is the redesign word
# said on arriving, if the tale has one for it.
func visit(id: String, back: Callable = Callable(), word: String = "greeting") -> void:
	domain.cancel_redesign(id)
	var item := domain.tale(id)
	var scene_id := domain.redesign_scene(id)
	if scene_id.is_empty(): return
	var title := domain.redesign_word(id, "current_title")
	var box := scene(item.merged({"name": title}, true) if not title.is_empty() else item, domain.redesign_word(id, "close"), back, 116)
	if back.is_valid(): app.overlay.set_meta("back", back)
	box.name = "TaleVisit"
	if not domain.redesign_word(id, word).is_empty(): lines(box, [domain.redesign_word(id, word)])
	box.add_child(picture(id, scene_id, roomy(scene_id), "", domain.current_arrangement(id)))
	add_button(box, domain.redesign_word(id, "redesign"), redesign.bind(id, back), "TaleRedesign_" + id)
	app.memories_view.link(box, domain.redesign_word(id, "remember"), "TaleVisitMemory", remember.bind(id, visit.bind(id, back)))

# Where a redesign goes back to, by tale id.
var visiting_from := {}

# A draft over what stands now.
func redesign(id: String, back: Callable = Callable()) -> void:
	if not domain.begin_redesign(id): return
	visiting_from[id] = back
	arrange(id)

func preview_redesign(id: String) -> void:
	if not domain.preview_redesign(id): return
	quiet_until = Time.get_ticks_msec() + QUIET
	var box := scene(domain.tale(id), domain.redesign_word(id, "cancel"), leave_redesign.bind(id), 90)
	box.name = "TaleRedesignPreview"
	app.overlay.set_meta("back", leave_redesign.bind(id))
	var scene_id := domain.arranging(id)
	box.add_child(picture(id, scene_id, roomy(scene_id)))
	lines(box, [domain.redesign_word(id, "preview_line")])
	add_button(box, domain.redesign_word(id, "confirm"), confirm_redesign.bind(id), "TaleRedesignConfirm_" + id)
	app.memories_view.link(box, domain.redesign_word(id, "edit"), "TaleRedesignKeepArranging", arrange.bind(id))

# Only what has been saved is said to be kept.
func confirm_redesign(id: String) -> void:
	if Time.get_ticks_msec() < quiet_until: return
	var before: Dictionary = domain.record().done.get(id, {}).duplicate(true)
	var result := domain.confirm_redesign(id)
	if not result.ok: return
	if result.changed:
		if not keep():
			domain.record().done[id] = before
			visit(id, visiting_from.get(id, Callable()), "")
			lines(app.overlay.find_child("TaleVisit", true, false), ["That could not be saved, so everything is as it was."])
			return
		app.audio.play_cue("craft")
	visit(id, visiting_from.get(id, Callable()), str(result.kept))

func leave_redesign(id: String) -> void:
	domain.cancel_redesign(id)
	visit(id, visiting_from.get(id, Callable()), "")

# A finished tale's practice scene: try any combination, as often as you
# like. Nothing is saved, spent or given; every combination works.
func practise_with(id: String) -> void:
	if domain.begin_visit(id):
		experiment(id)
		return
	if domain.begin_practice(id): arrange(id)

# The same arrangement, set off: the picture answers in the manner of the
# way it was cast, and Hex (or whoever it is) says what happened.
func cast_spell(id: String) -> void:
	var scene_data := MoonTales.scene_def(domain.practice_scene(id))
	if scene_data.is_empty(): return
	var happened := domain.cast_practice(id)
	arrange(id, str(happened.line))
	app.audio.play_cue("discovery" if not happened.names.is_empty() else "craft")
	var drawn: Control = app.overlay.find_child("TaleScene_" + str(scene_data.id), true, false)
	if drawn != null: app.effects.cast(drawn, manner(id, scene_data))

# How the last option that names a `manner` would have it: "soft", "lilting"
# or "turning".
func manner(id: String, scene_data: Dictionary) -> String:
	var found := ""
	var chosen := domain.selection(id, str(scene_data.id))
	for category in scene_data.categories:
		found = str(MoonTales.scene_option(scene_data, str(category.id), str(chosen[category.id].option)).get("manner", found))
	return found

func choose_part(id: String, category_id: String, option_id: String, color_id: String) -> void:
	var result := domain.arrange(id, category_id, option_id, color_id)
	if not result.ok:
		app.toast.text = result.message
		return
	if domain.active(id): keep()
	app.audio.play_cue("select")
	arrange(id, str(result.reaction), true)

# A finished tale, remembered: the scene as it was arranged, what the player
# chose, and how it ended. Nothing is given again and nothing changes.
func remember(id: String, back: Callable = Callable()) -> void:
	var item := domain.tale(id)
	var memory := domain.memory(id)
	if memory.is_empty(): return
	var box: VBoxContainer = app.moment(app.linked(item.name, back, "Close"))
	box.name = "TaleDialog"
	box.get_parent().name = "TaleMemory"
	var painting := ending_painting(id)
	var shown := illustration(item, 250 if painting.is_empty() else 180)
	if not painting.is_empty(): box = painted(box, painting)
	elif shown != null: box.add_child(shown)
	show_guest(box, memory.keeper, str(memory.keeper_now))
	if not memory.lines.is_empty():
		var chosen := MoonUI.card(box)
		chosen.add_child(MoonUI.label("As you told it", 18, Color("e7a3c0")))
		for line in memory.lines:
			var remembered := MoonUI.label(str(line), 20, MoonUI.GOLD)
			remembered.name = "TaleRemembered"
			chosen.add_child(remembered)
	for line in memory.ending: box.add_child(MoonUI.passage(str(line), 20, Color("e4d9ee")))
	# Beside the painting, the arrangement as it was made stays to be seen.
	if not painting.is_empty() and shown != null: box.add_child(shown)
	var here := remember.bind(id, back)
	var links: Control = app.memories_view.row_of(box)
	app.memories_view.link(links, "%s's page" % familiar(item).name, "MemoryToFriend", app.show_profile.bind(str(item.familiar), here))
	app.memories_view.link(links, "Carry on telling it" if half_told(id) else ("Tell it again" if not item.has("edition") else "Hear the new story"), "MemoryTellAgain", tell_again.bind(id, here))
	if str(memory.keeper_now) in ["same", "changed"]:
		app.memories_view.link(links, "%s now" % MoonTales.guest_name(memory.keeper).capitalize() if str(memory.keeper.get("name", "")).is_empty() else "%s now" % memory.keeper.name, "MemoryToKeeper", func() -> void:
			app.close_overlay()
			app.atelier_view.keeper_view.view(str(memory.keeper.id)))
	# On its own line: a garden is somewhere to go, not a footnote.
	if not domain.redesign_scene(id).is_empty() and not back.is_valid():
		app.memories_view.link(box, domain.redesign_word(id, "visit"), "MemoryToVisit", visit.bind(id, here))
	if item.reward.has("look") or item.reward.has("palette"):
		app.memories_view.link(links, "Collections", "MemoryToCollections", func() -> void:
			app.close_overlay()
			app.show_page("Collections"))

# A finished tale from the beginning, over a copy: see MoonTellingView.
func half_told(id: String) -> bool:
	return tellings.has(id) and not tellings[id].ended

func tell_again(id: String, back: Callable) -> void:
	if half_told(id):
		tellings[id].back = back
		tellings[id].open(id)
		return
	tellings[id] = MoonTellingView.new(app, domain, id, back)
	tellings[id].begin_telling()

# --- Naming something ------------------------------------------------------

# The player names something for the tale to remember: a suggestion, one tap,
# or anything of their own. It is kept in this save and nowhere else.
func name_it(id: String) -> void:
	var item := domain.tale(id)
	var current := domain.stage(id)
	var box := scene(item, "Not now", Callable(), 90 if current.has("scene") else 150)
	box.name = "TaleNaming"
	if current.has("scene"): box.add_child(picture(id, str(current.scene), shown_height(str(current.scene), 200)))
	if current.has("picture"): box.add_child(picture(id, "", 200, str(current.picture)))
	lines(box, domain.say(id, MoonTales.as_lines(current.prompt)))
	var field := LineEdit.new()
	field.name = "TaleNameField"
	field.max_length = MoonTales.MAX_GIVEN_NAME
	field.placeholder_text = "A name of your own"
	field_style(field)
	field.custom_minimum_size.y = 66
	field.add_theme_font_size_override("font_size", 25)
	var ideas := HFlowContainer.new()
	ideas.alignment = FlowContainer.ALIGNMENT_CENTER
	for index in current.suggestions.size():
		app.memories_view.link(ideas, str(current.suggestions[index]), "TaleNameIdea_%d" % index, func() -> void: field.text = str(current.suggestions[index]))
	box.add_child(ideas)
	box.add_child(field)
	var refused := MoonUI.label("", 18, Color("e7a3c0"))
	refused.name = "TaleNameRefused"
	refused.hide()
	var settle_on := func() -> void:
		if not MoonTales.valid_given_name(field.text.strip_edges()):
			refused.text = "Anything from one to %d letters, or one of the ideas above." % MoonTales.MAX_GIVEN_NAME
			refused.show()
			return
		DisplayServer.virtual_keyboard_hide()
		advance(id, field.text.strip_edges(), str(current.id))
	field.text_submitted.connect(func(_text: String) -> void: settle_on.call())
	add_button(box, "That's its name", settle_on, "TaleNameDone_" + id)
	box.add_child(refused)
	pass_button(box, item, current)

# --- Keepers in tales ----------------------------------------------------

# Who comes along: every Keeper in the sketchbook, in sketchbook order.
# Any choice is right; none is used up or changed.
func cast(id: String) -> void:
	var item := domain.tale(id)
	var current := domain.stage(id)
	var box := scene(item, "Not now")
	if current.has("picture"): box.add_child(picture(id, "", 220, str(current.picture)))
	lines(box, domain.say(id, MoonTales.as_lines(current.prompt)))
	var keepers: Array = domain.state.value.atelier.get("keeper_designs", [])
	if keepers.is_empty():
		box.add_child(MoonUI.label("Make a Keeper in the Atelier first; any Keeper will do.", 18, Color("d8cce4")))
		add_button(box, "Go to the Atelier", func() -> void:
			app.close_overlay()
			app.go_to("Atelier", ""), "TaleGo_" + id)
		pass_button(box, item, current)
		return
	# Only the portraits on the screen are drawn, however many Keepers there are.
	var shelf: MoonKeeperShelf = app.sketchbook_view.shelf_in(box)
	for keeper in keepers:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		box.add_child(row)
		var place := Control.new()
		place.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(place)
		shelf.add(place, 132, app.atelier_view.keeper_view.miniature.bind(keeper.appearance, 132, "TaleCastPortrait_" + str(keeper.id)))
		var side := VBoxContainer.new()
		side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		side.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(side)
		side.add_child(MoonUI.label(app.atelier_view.keeper_view.title(keeper), 22, MoonUI.GOLD))
		var button := MoonUI.button("Bring them", advance.bind(id, str(keeper.id)), app.store.writable)
		button.name = "TaleCast_%s_%s" % [id, keeper.id]
		side.add_child(button)
	if current.get("atelier", false):
		app.memories_view.link(box, "Make another in the Atelier", "TaleGoAtelier", func() -> void:
			app.close_overlay()
			app.go_to("Atelier", ""))
	pass_button(box, item, current)

# A remembered Keeper, framed, as they were when chosen. `now` says how they
# compare with the sketchbook today; the memory never changes either way.
func show_guest(box: VBoxContainer, snapshot: Dictionary, now: String) -> void:
	if snapshot.is_empty(): return
	var holder := CenterContainer.new()
	holder.name = "TaleGuest"
	box.add_child(holder)
	var mount := PanelContainer.new()
	mount.mouse_filter = Control.MOUSE_FILTER_PASS
	mount.add_theme_stylebox_override("panel", MoonUI.style(Color("17131f"), MoonUI.GOLD, 14))
	holder.add_child(mount)
	mount.add_child(app.atelier_view.keeper_view.portrait(snapshot.appearance, 230, "TaleGuestPortrait"))
	var caption := MoonTales.guest_name(snapshot)
	caption = caption.substr(0, 1).to_upper() + caption.substr(1) + ", as they came."
	match now:
		"changed": caption += " They have changed since; this is how they were."
		"gone": caption += " They are no longer in your sketchbook; the memory keeps them."
	var label := MoonUI.label(caption, 18, Color("d8cce4"))
	label.name = "TaleGuestCaption"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)

# Now and then (every third tap), a familiar mentions a finished tale. Each
# line once per session; a story about to be told comes first.
func afterword(familiar_id: String) -> String:
	if app.companions.content(familiar_id) and not app.companions.note_known(familiar_id): return ""
	taps[familiar_id] = int(taps.get(familiar_id, 0)) + 1
	if int(taps[familiar_id]) % 3 != 2: return ""
	for line in domain.afterwords(familiar_id):
		if not said.has(line):
			said[line] = true
			return line
	return ""

func pick(id: String, option_id: String) -> void:
	var result := domain.advance(id, option_id)
	if result.ok and not result.get("changed", false):
		# A gentle miss: say why, keep every option open, spend nothing.
		app.audio.play_cue("tap")
		choose(domain.tale(id), domain.stage(id), str(result.message))
		return
	app.close_overlay()
	show_result(id, result)

# `from` is the part a button belongs to: pressed again once that part is
# done, it must not finish the next one too.
func advance(id: String, choice: String, from: String = "") -> void:
	if not from.is_empty() and str(domain.stage(id).get("id", "")) != from: return
	var naming := str(domain.stage(id).get("type", "")) == "name"
	app.close_overlay()
	after(id, domain.advance(id, choice), naming)

# What is said of a name is said in the conversation it leads into, if it
# leads into one; every other part says its closing lines on a page of their own.
func after(id: String, result: Dictionary, naming: bool) -> void:
	if naming and result.ok and not result.get("finished", false) and str(domain.stage(id).get("type", "")) == "conversation":
		settle_in(id, result)
		converse(id, 0, result.lines)
		return
	show_result(id, result)

# Saved, and the next part is new.
func settle_in(id: String, result: Dictionary) -> void:
	app.act(result)
	arriving = str(domain.stage(id).get("id", ""))
	if domain.stage(id).has("grown"): quiet_until = Time.get_ticks_msec() + QUIET

func show_result(id: String, result: Dictionary) -> void:
	if not result.ok:
		app.status = result.message
		app.toast.text = result.message
		return
	settle_in(id, result)
	var item := domain.tale(id)
	var finished: bool = result.get("finished", false)
	# A part that ends without a word goes straight on to the next, as when the
	# tale is told again. There would be nothing on the page but a button.
	if not finished and result.lines.is_empty() and str(domain.stage(id).get("type", "")) in MoonTales.TALK_TYPES:
		open(id)
		return
	var onward := Callable()
	# One way on at a time: beside "Carry on talking", the footer leaves.
	var talking := not finished and str(domain.stage(id).get("type", "")) in MoonTales.TALK_TYPES
	if app.page == "Journal":
		# A finished tale has just moved to Memories; go there with it.
		onward = back_to_journal if not finished else func() -> void:
			app.close_overlay()
			app.journal_view.open_at(id)
	# The ending painting, where there is one, stands for the familiar and the
	# scene: above the closing words, with no portrait (Treatment B).
	var painting := ending_painting(id) if finished else ""
	var box := scene(item, ("Not now" if talking else "Carry on") if not onward.is_valid() else ("See it in Memories" if finished else "Back to the journal"), onward, 0 if not painting.is_empty() else (116 if finished and grows(str(item.get("ending_scene", ""))) else 206), str(item.get("ending_pose", "")) if finished else "")
	if not painting.is_empty(): box = painted(box, painting)
	lines(box, result.lines)
	if finished:
		if not painting.is_empty(): pass
		elif item.has("ending_scene"): box.add_child(picture(id, str(item.ending_scene), shown_height(str(item.ending_scene), 250)))
		elif item.has("ending_picture"): box.add_child(picture(id, "", 250, str(item.ending_picture)))
		elif item.has("ending_discovery"): box.add_child(illustration(item, 250))
		if item.has("ending_keeper"): show_guest(box, domain.guest(id, str(item.ending_keeper)), "")
		for line in result.rewards:
			var reward := MoonUI.label("✦ " + line, 19, MoonUI.GOLD)
			reward.name = "TaleReward"
			box.add_child(reward)
		app.journal_view.reward_preview(box, str(item.reward.get("palette", "")))
		var where: Array = []
		if item.reward.has("palette") or item.reward.has("look"): where.append("try it on any Keeper in the Atelier")
		if item.reward.has("light"): where.append("choose the light in Decor")
		if item.reward.has("note"): where.append("read the story in the Grimoire")
		if not where.is_empty():
			var sentence: String = "; ".join(where)
			box.add_child(MoonUI.label(sentence.substr(0, 1).to_upper() + sentence.substr(1) + ".", 17, Color("bfb0cc")))
		return
	var next := domain.stage(id)
	# The part just closed may show what it made (Selene's frame, as chosen).
	var walked := domain.path(id)
	var closed: Dictionary = walked[walked.find(next) - 1] if walked.find(next) > 0 else {}
	if closed.has("shows"): box.add_child(picture(id, str(closed.shows), shown_height(str(closed.shows), 220)))
	if not next.is_empty():
		var step := MoonUI.label("Next: " + str(next.title), 21, MoonUI.GOLD)
		step.name = "TaleNextStep"
		box.add_child(step)
		if next.type in MoonTales.TALK_TYPES:
			add_button(box, "Carry on talking", open.bind(id), "TaleOnward_" + id)
		elif next.has("hint"):
			box.add_child(MoonUI.label(domain.hint(id, next), 18, Color("d8cce4")))

# Home: tapping a familiar with something to tell opens it, unless the
# player already said "Not now" to that familiar this session.
func wants_to_talk(familiar_id: String) -> bool:
	var id := domain.talk_for(familiar_id)
	if id.is_empty(): return false
	# A friend about to reveal what they love says that first; the tale
	# waits for the next tap.
	if app.companions.content(familiar_id) and not app.companions.note_known(familiar_id): return false
	return not (domain.status(id) == "available" and familiar_id in declined)
