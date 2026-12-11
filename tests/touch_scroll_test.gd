extends SceneTree

var app: Control
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: ",message)

func settle() -> void:
	for frame in 5: await process_frame

func swipe(start: Vector2, movement: Vector2) -> void:
	var transform := root.get_stretch_transform()
	# Explicitly position the emulated pointer in this injected-event harness.
	# Native Android dispatch is verified separately through ADB.
	var hover := InputEventMouseMotion.new()
	hover.position = transform * start
	Input.parse_input_event(hover)
	await process_frame
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.position = transform * start
	press.pressed = true
	Input.parse_input_event(press)
	await process_frame
	var previous := press.position
	for step in range(1,17):
		var drag := InputEventScreenDrag.new()
		drag.index = 0
		drag.position = transform * (start + movement * float(step)/16.0)
		drag.relative = drag.position - previous
		drag.screen_relative = drag.relative
		previous = drag.position
		Input.parse_input_event(drag)
		await process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.position = previous
	release.pressed = false
	Input.parse_input_event(release)
	await settle()

func reset_page(destination: String, money: int = 1000) -> void:
	app.close_overlay()
	app.state.value = MoonState.new().value
	app.state.value.tutorial = 6
	app.state.value.familiars = ["button"]
	app.state.value.recipes = ["clover_biscuit"]
	app.state.value.milestones = ["sanctuary_0","sanctuary_1"]
	app.state.value.settings.reduced_motion = true
	for channel in ["music","ambience","sfx"]: app.state.value.settings[channel] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.state.value.dust = money
	app.status = "Touch regression baseline"
	app.show_page(destination)
	await settle()
	if "--zero-deadzone" in OS.get_cmdline_user_args():
		app.scroll.scroll_deadzone = 0
	if "--legacy-stop" in OS.get_cmdline_user_args():
		for control in app.content.find_children("*","Control",true,false):
			if control is Button or control is PanelContainer or control.name == "Room":
				control.mouse_filter = Control.MOUSE_FILTER_STOP
	check(app.store.save(app.state),"save isolated baseline")

func check_drag(target: Control, message: String, scroller: ScrollContainer = null) -> void:
	if scroller == null: scroller = app.scroll
	scroller.ensure_control_visible(target)
	await settle()
	var before: Dictionary = app.state.value.duplicate(true)
	var bytes := FileAccess.get_file_as_bytes(app.save_path)
	var overlay_before: Control = app.overlay
	var initial: int = scroller.scroll_vertical
	var available := maxi(0,int(scroller.get_v_scroll_bar().max_value-scroller.get_v_scroll_bar().page)-initial)
	check(scroller.get_global_rect().grow(1).has_point(target.get_global_rect().get_center()),message+" starts inside viewport")
	await swipe(target.get_global_rect().get_center(),Vector2(0,-100))
	if available > 0:
		check(scroller.scroll_vertical >= initial+mini(40,available),message+" scrolls within its available range")
	else:
		check(scroller.scroll_vertical == initial,message+" stays at its bound when content fits")
	check(app.state.value == before,message+" does not trigger a gameplay action")
	check(app.overlay == overlay_before,message+" does not open/close a profile/dialog")
	check(FileAccess.get_file_as_bytes(app.save_path) == bytes,message+" does not write the save")
	# A switch that is on keeps its outline; releasing it could not be told from a held press.
	if available > 0 and target is BaseButton and not (target as BaseButton).button_pressed:
		check(not target.has_focus(),message+" is not left outlined as if chosen")

# Whatever would swallow a swipe: a picture frame or colour bar inside a
# scrolling page must let the touch through. Text fields and sliders use it.
func let_through(where: String) -> void:
	await settle()
	var blocking: Array = []
	var front: Node = app.overlay if is_instance_valid(app.overlay) else app
	for scroller in front.find_children("*","ScrollContainer",true,false):
		for node in scroller.find_children("*","Control",true,false):
			if node is LineEdit or node is TextEdit or node is Range: continue
			if node.is_visible_in_tree() and node.mouse_filter == Control.MOUSE_FILTER_STOP: blocking.append("%s (%s)" % [node.name,node.get_class()])
	check(blocking.is_empty(),where+" scrolls from anywhere; blocked by " + ", ".join(blocking))

func through_checks() -> void:
	await reset_page("Home")
	var value: Dictionary = app.state.value
	value.familiars = app.catalog.section("familiars").map(func(entry: Dictionary) -> String: return str(entry.id))
	for place in app.wandering.data.locations:
		for entry in place.points:
			if entry.id not in value.wander.found: value.wander.found.append(entry.id)
	var made: Dictionary = app.atelier.save_keeper("", "Rosalind", "", app.atelier.keepers.data.review_looks[0].appearance)
	check(made.ok,"a Keeper for the framed pictures")
	var keeper := str(made.id if made.has("id") else app.state.value.atelier.keeper_designs[0].id)
	for page in ["Home","Wander","Forage","Craft","Grimoire","Decor","Journal","Collections","Atelier"]:
		app.show_page(page)
		await let_through(page)
	for place in app.wandering.data.locations:
		app.wander_view.visit(str(place.id))
		await let_through(str(place.id))
		app.store.save(app.state)
		await check_drag(app.content.find_child("PlaceScene",true,false),"the painting of "+str(place.id))
		for entry in place.points:
			app.state.value.wander.found.erase(entry.id)
			app.wander_view.look(str(entry.id))
			await let_through(str(entry.id))
			app.close_overlay()
	app.atelier_view.keeper_view.view(keeper)
	await let_through("the Keeper viewer")
	app.close_overlay()
	app.show_profile("button")
	await let_through("a familiar's page")
	app.close_overlay()
	app.show_settings()
	await let_through("settings")
	app.close_overlay()
	app.tales.record().done["hex_spell"] = {"picks": {}}
	for dialog in [["the first Keeper", app.show_first_keeper], ["a friend arriving", app.show_discovery.bind("button")], ["the credits", app.show_credits],
		["the lights", app.sanctuary_view.preview_lights.bind("candlelit")], ["a nook", app.sanctuary_view.open_nook.bind("wall", "")],
		["a companion", app.choose_companion.bind(keeper)], ["Hex's cauldron", app.tales_view.practise_with.bind("hex_spell")]]:
		dialog[1].call()
		check(is_instance_valid(app.overlay),"opened: "+str(dialog[0]))
		await let_through(str(dialog[0]))
		app.close_overlay()
	# Hex's workbench, with something happening on it, and the notebook.
	app.tales.record().done["hex_spell"] = {"picks": {}, "discoveries": {"singing_stone": {"beside": ["flame", "moss"], "phenomenon": "hearthbloom", "method": "hum", "name": "Ours"}}}
	app.tales_view.practise_with("hex_spell")
	(app.overlay.find_child("ObserveStone", true, false) as Button).pressed.emit()
	await let_through("Hex's workbench")
	app.tales_view.remember("hex_spell")
	await let_through("a page of Hex's notebook")
	app.close_overlay()
	for look in ["hearthside", "moss_wanderer"]:
		app.atelier_view.keeper_view.open_keeper(keeper)
		app.atelier_view.keeper_view.preview_look(look)
		await let_through("trying a look")
		app.close_overlay()
	var tales: MoonTales = app.tales
	tales.record().active["velvet_masquerade"] = {"stage": "guest", "picks": {}}
	app.tales_view.open("velvet_masquerade")
	await let_through("choosing who comes")
	app.tales_view.advance("velvet_masquerade", keeper)
	check(tales.stage("velvet_masquerade").id == "mask","a guest is brought")
	app.tales_view.advance("velvet_masquerade", "moth")
	await let_through("Velvet's ending")
	app.tales_view.remember("velvet_masquerade")
	await let_through("Velvet's memory")
	app.close_overlay()

func find_button(node: Node) -> Button:
	for child in node.get_children():
		if child is Button: return child
		var button := find_button(child)
		if button: return button
	return null

func run() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-touch-scroll.json"
	for suffix in ["", ".bak", ".tmp", ".keeper-draft", ".keeper-draft.tmp", ".animal-draft", ".atelier-draft"]: DirAccess.remove_absolute(app.save_path+suffix)
	root.add_child(app)
	await settle()
	for dimensions in [Vector2i(540,960),Vector2i(360,640),Vector2i(720,1600),Vector2i(600,800)]:
		root.size = dimensions
		for money in [1000,0]:
			await reset_page("Decor",money)
			var buy := app.content.find_child("Buy",true,false) as Button
			await check_drag(buy,"purchase button, funds %d, %s" % [money,dimensions])
		await reset_page("Decor")
		await check_drag(app.content.find_child("DecorArt",true,false),"painted card interior %s" % dimensions)
		await reset_page("Grimoire")
		await check_drag(find_button(app.content),"journal page button %s" % dimensions)
		await reset_page("Craft")
		app.state.value.inventory["botanical_2"] = 1
		app.show_page("Craft")
		await settle()
		app.store.save(app.state)
		await check_drag(app.content.find_child("BrewAction",true,false),"ready brew button %s" % dimensions)
		await reset_page("Decor")
		var buy := app.content.find_child("Buy",true,false) as Button
		app.scroll.ensure_control_visible(buy)
		await settle()
		var expected: Dictionary = app.state.value.duplicate(true)
		expected.dust -= 15
		expected.owned_decor.append("crescent_mirror")
		await swipe(buy.get_global_rect().get_center(),Vector2(2,-2))
		check(app.state.value == expected,"small touch jitter buys exactly once %s" % dimensions)
		check(JSON.parse_string(FileAccess.get_file_as_string(app.save_path)) == JSON.parse_string(JSON.stringify(expected)),"ordinary touch purchase persists %s" % dimensions)
		await reset_page("Home")
		var room := app.content.find_child("Room",true,false) as Control
		if app.content.size.y > app.scroll.size.y+50:
			await check_drag(room,"sanctuary room %s" % dimensions)
			var rabbit := room.find_children("*","TextureButton",true,false)[0] as TextureButton
			await check_drag(rabbit,"familiar portrait %s" % dimensions)
			app.scroll.ensure_control_visible(rabbit)
			await settle()
			# An ordinary tap: any tale offer was set aside ("Not now") this session.
			app.tales_view.declined = app.state.value.familiars.duplicate()
			await swipe(rabbit.get_global_rect().get_center(),Vector2(2,-2))
			check(not app.status.is_empty() and app.content.find_child("SpeechBubble",true,false) != null,"ordinary familiar tap responds %s" % dimensions)
		# Keeper thumbnails open the gallery on a tap, never on a scroll.
		await reset_page("Atelier")
		var looks: Array = app.atelier.keepers.data.review_looks
		for index in 3: app.atelier.save_keeper("", "Keeper %d" % index, "", looks[index].appearance)
		app.show_page("Atelier", true)
		await settle()
		var opener := app.content.find_child("KeeperThumbOpen_" + str(app.state.value.atelier.keeper_designs[1].id), true, false) as Button
		await check_drag(opener, "keeper thumbnail %s" % dimensions)
		app.scroll.ensure_control_visible(opener)
		await settle()
		await swipe(opener.get_global_rect().get_center(), Vector2(2, -2))
		check(app.overlay != null and app.overlay.find_child("KeeperViewer", true, false) != null, "a keeper thumbnail tap opens the gallery %s" % dimensions)
		await reset_page("Home")
		app.show_settings()
		await settle()
		var toggle := app.overlay.find_children("*","CheckButton",true,false)[0] as CheckButton
		if "--legacy-stop" in OS.get_cmdline_user_args(): toggle.mouse_filter = Control.MOUSE_FILTER_STOP
		await check_drag(toggle,"settings toggle %s" % dimensions,toggle.get_parent().get_parent() as ScrollContainer)
	await through_checks()
	# On a touchscreen nothing stays lit where the finger left the page.
	for finger in [false, true]:
		await reset_page("Decor")
		app.finger_only = finger
		app.state.value.owned_decor = app.catalog.section("decorations").map(func(entry: Dictionary) -> String: return str(entry.id))
		app.show_page("Decor", true)
		await settle()
		# Ends where the largest nook comes to rest, at the foot of the page.
		var nook := app.find_child("Nook_wall", true, false) as Control
		var bar: VScrollBar = app.scroll.get_v_scroll_bar()
		var rest: Vector2 = nook.get_global_rect().get_center() - Vector2(0, bar.max_value - bar.page)
		rest.y = clampf(rest.y, app.scroll.global_position.y + 8, 900)
		var before: int = app.scroll.scroll_vertical
		var start := Vector2(rest.x, app.scroll.get_global_rect().end.y - 10)
		await swipe(start, rest - start)
		await settle()
		check(app.scroll.scroll_vertical > before, "The page moved under the finger")
		var lit := app.find_children("*", "BaseButton", true, false).filter(func(node: BaseButton) -> bool: return node.is_hovered())
		check(lit.is_empty() == finger, "Nothing is lit after the finger has gone" if finger else "With a mouse, what lies under it is lit")
	print("TOUCH SCROLL: %d checks; %d failures; four sizes, buttons/art/room/familiars/toggles, no accidental actions, ordinary jitter taps" % [checks,failures])
	app.audio.stop_all()
	await create_timer(.15).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
