extends Control

var catalog := MoonCatalog.new()
var store: MoonSaveStore
var state: MoonState
var foraging: MoonForaging
var progression: MoonProgression
var audio: MoonAudio
var effects: MoonEffects
var presented_dust := 0
var pending_placement := ""
# A folded recipe the player opened, until they leave the page.
var opened_recipe := ""
var page := "Home"
var selected := -1
var trail := "botanical"
var content: VBoxContainer
var body: VBoxContainer
var action_bar: VBoxContainer
var dust_label: Label
var header: HBoxContainer
var forage_background: TextureRect
var toast: Label
var overlay: Control
var scroll: ScrollContainer
const RESTING_LINE := "Nothing here will mind how long you’ve been away."
var status := RESTING_LINE
# The line already shown on an earlier page: news is said once, where it
# happened, and does not follow the player around.
var status_seen := ""
var household: MoonHousehold
# Who rests where, until the household changes or the player has been away
# from Home for a while. Never saved.
var seating := {}
var seating_key := ""
var last_home := 0
var forage_status := "Choose a trail. Tap matching tiles to merge."
var save_path := "user://moonburrow.json"
var exiting := false
var smoke_test := false
var navigation_buttons: Dictionary = {}
var personalization: Dictionary = {}
var atelier: MoonAtelier
var atelier_view: MoonAtelierView
var wandering: MoonWandering
var wander_view: MoonWanderView
var companions: MoonCompanions
var journal: MoonJournal
var journal_view: MoonJournalView
var tales: MoonTales
var tales_view: MoonTalesView
var memories_view: MoonMemoriesView
var company_view: MoonCompanyView
var tales_ready_seen := 0
# Journal projects already announced as ready (session only).
var journal_ready_seen := 0
var sanctuary: MoonSanctuary
var sanctuary_view: MoonSanctuaryView
# Earlier arrangements this session, for Undo (not saved).
var placement_history: Array = []
var wardrobe: MoonWardrobe
var sketchbook: MoonSketchbook
var sketchbook_view: MoonSketchbookView
var ideas: MoonIdeas
var ideas_hidden := false  # "Not now" hides the ideas card until the next launch
var collections_view: MoonCollectionsView
# The phone's own safe area (MoonSafeArea), and what is laid out by it.
var safe: Dictionary = MoonSafeArea.none()
var safe_wait := 0.0
var page_margin: MarginContainer
var dialog_margin: MarginContainer

func _ready() -> void:
	get_tree().auto_accept_quit = false
	# Mobile Back otherwise quits at SceneTree level before our overlay/page
	# navigation can keep the app open. Window-close policy is separate.
	get_tree().quit_on_go_back = false
	smoke_test = OS.is_debug_build() and "--smoke-test" in OS.get_cmdline_user_args()
	if smoke_test:
		save_path = "user://test-packaged-smoke.json"
	theme = MoonUI.theme()
	MoonUI.kept_too = catalog.data.presentation.environment
	var personal_content = JSON.parse_string(FileAccess.get_file_as_string("res://content/personalization.json"))
	if personal_content is Dictionary:
		personalization = personal_content
	store = MoonSaveStore.new(catalog, save_path)
	state = store.load_state()
	foraging = MoonForaging.new(state, catalog)
	progression = MoonProgression.new(state, catalog)
	atelier = MoonAtelier.new(state, store)
	sketchbook = MoonSketchbook.new(atelier)
	atelier_view = MoonAtelierView.new(self, atelier)
	sketchbook_view = MoonSketchbookView.new(self, sketchbook)
	wandering = MoonWandering.new(state, catalog)
	wander_view = MoonWanderView.new(self, wandering)
	companions = MoonCompanions.new(state, catalog)
	journal = MoonJournal.new(state, catalog, companions)
	journal_view = MoonJournalView.new(self, journal)
	journal_ready_seen = journal.ready_count()
	tales = MoonTales.new(state, catalog, journal)
	tales_view = MoonTalesView.new(self, tales)
	memories_view = MoonMemoriesView.new(self, wandering)
	company_view = MoonCompanyView.new(self)
	household = MoonHousehold.new(state, catalog, companions, tales)
	tales_ready_seen = tales_view.ready_count()
	sanctuary = MoonSanctuary.new(state)
	sanctuary_view = MoonSanctuaryView.new(self, sanctuary)
	wardrobe = MoonWardrobe.new(state, catalog)
	collections_view = MoonCollectionsView.new(self, wardrobe)
	ideas = MoonIdeas.new(state, catalog, wandering, journal, wardrobe)
	audio = MoonAudio.new()
	add_child(audio)
	audio.apply_settings(state.value.settings)
	if not catalog.validate().is_empty():
		push_error("Invalid Moonburrow content: " + str(catalog.validate()))
		return
	if not wandering.validate(catalog).is_empty():
		push_error("Invalid Wanderings content: " + str(wandering.validate(catalog)))
		return
	if not companions.validate(catalog, wandering).is_empty():
		push_error("Invalid companionship content: " + str(companions.validate(catalog, wandering)))
		return
	if not journal.validate(catalog, wandering).is_empty():
		push_error("Invalid journal content: " + str(journal.validate(catalog, wandering)))
		return
	if not sanctuary.validate(journal).is_empty():
		push_error("Invalid sanctuary content: " + str(sanctuary.validate(journal)))
		return
	if not wardrobe.validate().is_empty():
		push_error("Invalid wardrobe content: " + str(wardrobe.validate()))
		return
	if not sketchbook.validate(catalog, wandering).is_empty():
		push_error("Invalid sketchbook ideas: " + str(sketchbook.validate(catalog, wandering)))
		return
	if not tales.validate(catalog, wandering).is_empty():
		push_error("Invalid Familiar Tales content: " + str(tales.validate(catalog, wandering)))
		return
	if not household.validate(wandering).is_empty():
		push_error("Invalid household content: " + str(household.validate(wandering)))
		return
	safe = MoonSafeArea.read(get_viewport_rect().size)
	build_shell()
	get_viewport().size_changed.connect(check_safe_area)
	effects = MoonEffects.new()
	MoonUI.answer_press = tapping
	add_child(effects)
	show_page("Home")
	if not store.notice.is_empty():
		show_message("A note about your save", store.notice)
	elif int(state.value.tutorial) == 0:
		show_intro()
	if smoke_test:
		call_deferred("run_smoke_test")

func run_smoke_test() -> void:
	await get_tree().create_timer(0.2).timeout
	print("PACKAGED SMOKE: catalogue, save schema, fonts, art, audio and main scene loaded")
	await exit_game()

# The on-screen keyboard covers the bottom of the screen; Godot does not
# resize the viewport for it. When it opens, or focus moves, with a text
# field focused inside a scroller, scroll that field into the space above
# it, with room added at the end of the list so the last fields can rise
# too. Only on a change, so the player can still scroll freely meanwhile.
var keyboard_pixels := 0
var keyboard_focus: Control
var keyboard_room: Control

var keyboard_supported := DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD)

# Pages and dialogs stay clear of the camera. The phone may answer only once
# the window is up, and may change its answer (a fold, a display setting).
func check_safe_area() -> void:
	var now := MoonSafeArea.read(get_viewport_rect().size)
	if now == safe: return
	safe = now
	apply_safe_area()

func apply_safe_area() -> void:
	keep_clear(page_margin, {"left": 20, "top": 24, "right": 20, "bottom": 20})
	# A page with an ending painting sets its sides nearer (MoonTalesView.painted).
	if is_instance_valid(dialog_margin):
		var sides: int = dialog_margin.get_meta("sides", 28)
		keep_clear(dialog_margin, {"left": sides, "top": 28, "right": sides, "bottom": 28})
	var room := content.get_node_or_null("Room") as Control
	if room != null: room.custom_minimum_size.y = room_height()

func keep_clear(margin: MarginContainer, usual: Dictionary) -> void:
	for side in usual: margin.add_theme_constant_override("margin_" + side, MoonSafeArea.margin(usual[side], safe[side]))

func _process(delta: float) -> void:
	note_turning()
	safe_wait += delta
	if safe_wait >= 1.0:
		safe_wait = 0.0
		check_safe_area()
	if not keyboard_supported: return
	var pixels := DisplayServer.virtual_keyboard_get_height()
	var focus := get_viewport().gui_get_focus_owner()
	if pixels == keyboard_pixels and focus == keyboard_focus: return
	keyboard_pixels = pixels
	keyboard_focus = focus
	var visible := get_viewport().get_visible_rect().size.y
	var window := float(DisplayServer.window_get_size().y)
	lift_above_keyboard(visible - pixels * visible / window if pixels > 0 and window > 0 else INF)

func lift_above_keyboard(keyboard_top: float) -> void:
	var field := get_viewport().gui_get_focus_owner()
	var scroller: Node = field
	while scroller and not scroller is ScrollContainer: scroller = scroller.get_parent()
	var list: Node = scroller.get_child(0) if scroller and scroller.get_child_count() else null
	while list and not list is VBoxContainer: list = list.get_child(0) if list.get_child_count() else null
	var area := (scroller as Control).get_global_rect() if scroller else Rect2()
	var overlap := area.end.y - keyboard_top
	if not (field is LineEdit or field is TextEdit) or list == null or overlap <= 0:
		if is_instance_valid(keyboard_room): keyboard_room.get_parent().remove_child(keyboard_room); keyboard_room.queue_free()
		keyboard_room = null
		return
	if is_instance_valid(keyboard_room) and keyboard_room.get_parent() != list:
		keyboard_room.get_parent().remove_child(keyboard_room); keyboard_room.queue_free()
	if not is_instance_valid(keyboard_room):
		keyboard_room = Control.new()
		keyboard_room.name = "KeyboardRoom"
		keyboard_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
		list.add_child(keyboard_room)
	list.move_child(keyboard_room, -1)
	keyboard_room.custom_minimum_size.y = overlap
	for frame in 2: await get_tree().process_frame
	if not is_instance_valid(field) or not is_instance_valid(scroller) or not field.is_visible_in_tree(): return
	var rect := field.get_global_rect()
	var low := area.position.y + 8
	var high := keyboard_top - 12
	var shift := 0.0
	if rect.end.y > high: shift = rect.end.y - high
	if rect.position.y - shift < low: shift = rect.position.y - low
	(scroller as ScrollContainer).scroll_vertical += int(ceil(shift)) if shift > 0 else int(floor(shift))

# A scroll that starts on a button cancels the press but leaves the button
# focused, outlined in gold as if it had been chosen. Keyboard focus, which
# never drags, is left alone.
func _input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed and tail_of_a_tap(event.position):
		get_viewport().set_input_as_handled()
		return
	if finger_only and event is InputEventScreenTouch and event.index == 0 and not event.pressed: pointer_away.call_deferred()
	if not event is InputEventScreenDrag: return
	var focused := get_viewport().gui_get_focus_owner()
	if focused is BaseButton and not (focused as BaseButton).is_pressed(): focused.release_focus()

# A hurried double tap is one tap. A page that answers the first is gone by
# the second, which would land on whatever came to rest in the same place: a
# line nobody read, or an answer to a question nobody saw, kept for good. So
# a second tap in the same spot counts only if the button it began with is
# still there. Pages outside dialogs change in place and are left alone:
# foraging quickly is foraging quickly.
const TAIL := 350
const SETTLING := 200
const SAME_SPOT := 60.0
var tapped: Button
var tapped_at := Vector2.ZERO
var tapped_when := -TAIL
var tapped_over := 0
var turning := 0
var turned_when := -SETTLING

func overlay_id() -> int:
	return int(overlay.get_instance_id()) if is_instance_valid(overlay) else 0

# Once a frame: when the dialog last changed, as the player sees it.
func note_turning() -> void:
	if turning == overlay_id(): return
	turning = overlay_id()
	turned_when = Time.get_ticks_msec()

func tapping(button: Button, down: bool) -> void:
	effects.press(button, down)
	if not down: return
	tapped = button
	tapped_at = button.get_global_mouse_position()
	tapped_when = Time.get_ticks_msec()
	tapped_over = overlay_id()

func tail_of_a_tap(at: Vector2) -> bool:
	if tapped_when < 0 or at.distance_to(tapped_at) > SAME_SPOT: return false
	if tapped_over == 0 and overlay_id() == 0: return false
	var now := Time.get_ticks_msec()
	if is_instance_valid(tapped) and tapped.is_visible_in_tree() and tapped.get_global_rect().has_point(at):
		# Still there: the same thing again, unless again would undo it.
		return tapped.has_meta("toggles") and now - tapped_when < TAIL
	# A page slow to open is still opening, however long ago the tap was.
	return now - tapped_when < TAIL or turning != overlay_id() or (tapped_over != overlay_id() and now - turned_when < SETTLING)

# The pointer leaves the screen with the finger. Left where a scroll ended,
# it lit up whatever came to rest under it, as if that had been chosen.
var finger_only := OS.has_feature("mobile")

func pointer_away() -> void:
	if not is_inside_tree(): return
	var away := InputEventMouseMotion.new()
	away.position = Vector2(-4096, -4096)
	away.global_position = away.position
	get_viewport().push_input(away)

func _exit_tree() -> void:
	MoonUI.let_go()

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		atelier_view.flush()
		store.save(state)
	if what == NOTIFICATION_APPLICATION_PAUSED:
		audio.set_paused(true)
		MoonUI.let_go()
	if what == NOTIFICATION_APPLICATION_RESUMED:
		audio.set_paused(false)
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if keyboard_supported and DisplayServer.virtual_keyboard_get_height() > 0:
			var field := get_viewport().gui_get_focus_owner()
			if field: field.release_focus()
			DisplayServer.virtual_keyboard_hide()
			return
		if is_instance_valid(overlay):
			if overlay.has_meta("back"): overlay.get_meta("back").call()
			else: close_overlay()
		elif page == "Place" or (page == "Forage" and int(state.value.tutorial) >= 6):
			show_page("Wander")
		elif page == "Collections":
			show_page("Journal")
		elif page != "Home":
			show_page("Home")
		else:
			show_exit()
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		exit_game()

func build_shell() -> void:
	var background := ColorRect.new()
	background.color = MoonUI.INK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	forage_background = MoonUI.image(catalog.data.presentation.forage_environment, Vector2.ZERO)
	forage_background.name = "ForageBackground"
	forage_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	forage_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	forage_background.modulate.a = 0.65
	add_child(forage_background)
	page_margin = MarginContainer.new()
	page_margin.name = "PageMargin"
	page_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(page_margin)
	body = VBoxContainer.new()
	page_margin.add_child(body)
	header = HBoxContainer.new()
	body.add_child(header)
	var title := MoonUI.label("☾  MOONBURROW", 24, MoonUI.GOLD)
	header.add_child(title)
	var settings := MoonUI.button("☷", show_settings)
	settings.text = ""
	settings.icon = MoonUI.texture("res://assets/ui/settings.svg")
	settings.expand_icon = true
	settings.add_theme_constant_override("icon_max_width", 30)
	settings.size_flags_horizontal = Control.SIZE_SHRINK_END
	settings.custom_minimum_size.x = 54
	settings.tooltip_text = "Settings"
	header.add_child(settings)
	dust_label = MoonUI.label("", 18, MoonUI.GOLD)
	body.add_child(dust_label)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	action_bar = VBoxContainer.new()
	body.add_child(action_bar)
	toast = MoonUI.label(status, 17, Color("cbbbdc"))
	toast.custom_minimum_size.y = 45
	toast.max_lines_visible = 2
	body.add_child(toast)
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 6)
	body.add_child(navigation)
	for destination in ["Home", "Wander", "Craft", "Grimoire", "Decor"]:
		var button := MoonUI.button("", navigate.bind(destination))
		button.name = destination
		button.tooltip_text = destination
		button.custom_minimum_size.y = 84
		var column := VBoxContainer.new()
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		column.offset_top = 8
		column.offset_bottom = -6
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_theme_constant_override("separation", 4)
		button.add_child(column)
		var icon_name: String = {"Wander": "forage"}.get(destination, destination.to_lower())
		column.add_child(MoonUI.image("res://assets/ui/" + icon_name + ".svg", Vector2(30, 30)))
		var caption := MoonUI.label(destination, 16)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(caption)
		navigation.add_child(button)
		navigation_buttons[destination] = button
	add_child(MoonMoreBelow.new(scroll, MoonUI.INK))
	apply_safe_area()

func clear_content() -> void:
	for child in content.get_children():
		child.hide()
		# Release stable sibling names immediately, while keeping bound tweens
		# in-tree until deferred deletion completes after the current signal.
		child.name = "Retired_" + str(child.get_instance_id())
		child.queue_free()
	for child in action_bar.get_children():
		child.hide()
		child.name = "Retired_" + str(child.get_instance_id())
		child.queue_free()

func show_page(destination: String, preserve_scroll: bool = false) -> void:
	if page == "Atelier" and destination != "Atelier" and atelier_view and atelier_view.editing():
		atelier_view.request_leave(destination)
		return
	var position := scroll.scroll_vertical if preserve_scroll else 0
	var changed := page != destination
	# The journal opens on what is happening now, unless a link asked for
	# something remembered.
	if changed and destination == "Journal" and journal_view.wanted.is_empty() and page != "Collections": journal_view.tab = "now"
	if changed and status == status_seen: status = RESTING_LINE
	if changed and destination != "Craft": opened_recipe = ""
	effects.clear()
	effects.enabled = not state.value.settings.reduced_motion
	page = destination
	forage_background.visible = page == "Forage"
	dust_label.add_theme_stylebox_override("normal", MoonUI.text_backing() if page == "Forage" else StyleBoxEmpty.new())
	header.visible = page != "Forage"
	toast.visible = page != "Forage"
	for key in navigation_buttons:
		navigation_buttons[key].add_theme_stylebox_override("normal", MoonUI.style(Color("493b58"), MoonUI.GOLD) if key == nav_key(page) else MoonUI.style(MoonUI.PLUM, Color("56465f")))
	clear_content()
	dust_label.text = "✦ %d Moon Dust     ·     %d / %d friends home" % [int(state.value.dust), state.value.familiars.size(), catalog.section("familiars").size()]
	presented_dust = int(state.value.dust)
	match page:
		"Home": home()
		"Forage": forage_screen()
		"Craft": craft_screen()
		"Grimoire": grimoire_screen()
		"Decor": decor_screen()
		"Wander": wander_view.map()
		"Place": wander_view.scene()
		"Journal": journal_view.render()
		"Collections": collections_view.render()
		"Atelier": atelier_view.render()
	scroll.set_deferred("scroll_vertical", position)
	toast.text = status
	status_seen = status
	if changed:
		effects.enter(content)
		audio.play_cue("page")
	if page == "Home" and not pending_placement.is_empty():
		var id := pending_placement
		pending_placement = ""
		feedback_after_layout("place", "Placed_" + id)

func act(result: Dictionary) -> void:
	var gained := int(state.value.dust) - presented_dust
	status = result.message
	if page == "Forage":
		forage_status = result.message
	if result.ok:
		advance_tutorial()
		if not store.save(state):
			status += "  Saving is paused; check Settings."
		var ready := journal.ready_count()
		if ready > journal_ready_seen and not state.value.familiars.is_empty():
			status += "  ✦ A Moon Journal project is ready to finish."
		journal_ready_seen = ready
		var tales_ready := tales_view.ready_count()
		if tales_ready > tales_ready_seen and not result.has("lines"):
			status += "  ✦ A Familiar Tale can carry on, in the Moon Journal."
		tales_ready_seen = tales_ready
		var cue: String = "arrival" if result.has("discovered") else ("merge" if result.get("merged", false) else str(result.get("cue", "tap")))
		audio.play_cue(cue)
		feel(cue)
	show_page(page, true)
	if result.has("discovered"):
		show_discovery(result.discovered)
	if result.ok and gained > 0:
		feedback_after_layout("reward", "DiscoveryStage" if result.has("discovered") else str(result.get("feedback_target", "")), gained)

# A small touch to go with what happened, if vibration is on: barely there
# for the everyday, a little more for what is rare.
const TOUCHES := {"select": 8, "tap": 10, "merge": 14, "place": 16, "craft": 22, "discovery": 30, "arrival": 45}

func feel(cue: String) -> void:
	if state.value.settings.haptics and OS.get_name() == "Android": Input.vibrate_handheld(int(TOUCHES.get(cue, 10)))

func feedback_after_layout(kind: String, target_name: String, amount: int = 0, scope_name: String = "") -> void:
	var revision := effects.generation
	await get_tree().process_frame
	await get_tree().process_frame
	if revision != effects.generation or not effects.enabled:
		return
	var scope: Node = self if scope_name.is_empty() else find_child(scope_name, true, false)
	if not is_instance_valid(scope): return
	var target: Control = dust_label if target_name.is_empty() else scope.find_child(target_name, true, false) as Control
	if not is_instance_valid(target) or not target.is_visible_in_tree(): return
	var origin := target.get_global_rect().get_center()
	var ancestor := target.get_parent()
	while ancestor:
		if ancestor is ScrollContainer and not ancestor.get_global_rect().has_point(origin): return
		ancestor = ancestor.get_parent()
	if kind == "reward":
		var reward_origin := target.get_global_rect().end - Vector2(70, 28) if target_name == "DiscoveryStage" else origin + Vector2(0, 8)
		effects.reward(reward_origin, amount)
	else:
		effects.burst(origin, kind)

func advance_tutorial() -> void:
	var step := 1
	if state.value.board.count("botanical_1") >= 2:
		step = 2
	if "botanical_2" in state.value.board:
		step = 3
	if int(state.value.inventory.get("botanical_2", 0)) > 0:
		step = 4
	if int(state.value.offerings.get("clover_biscuit", 0)) > 0:
		step = 5
	if "button" in state.value.familiars:
		step = 6
	state.value.tutorial = step

func tutorial_hint() -> String:
	var hints := ["Welcome, Keeper.", "Forage Leaves twice to find two sprouts.", "Tap one sprout, then the other to merge.", "Select Moonleaf and Store in pantry.", "Visit Craft and brew a Clover Biscuit.", "Place your Clover Biscuit at the altar.", ""]
	# Back on the very first page leaves the opening untold; the board still
	# says what to do first.
	return hints[clampi(int(state.value.tutorial), 1, 6)]

func heading(title: String, subtitle: String) -> void:
	content.add_child(MoonUI.label(title, 32, MoonUI.IVORY))
	content.add_child(MoonUI.label(subtitle, 18, Color("bfb0cc")))

# The Wander tab leads straight to the meadow board until the first friend
# arrives (the guided first minutes), then to the map of places.
func navigate(destination: String) -> void:
	if destination == "Wander" and int(state.value.tutorial) < 6:
		show_page("Forage")
	else:
		show_page(destination)

# The tab a page belongs to. The books and the Atelier open from Home, and
# Android's Back leads there again.
func nav_key(destination: String) -> String:
	if destination in ["Place", "Forage"]: return "Wander"
	return "Home" if destination in ["Journal", "Collections", "Atelier"] else destination

func home() -> void:
	var milestone_name := "The Forgotten Burrow"
	for milestone in catalog.section("milestones"):
		if state.value.familiars.size() >= int(milestone.count):
			milestone_name = milestone.name
	heading("Your little refuge", milestone_name)
	# Until the first friend arrives there is one thing to do, so it comes
	# before the empty room rather than below the edge of the screen.
	var alone: bool = state.value.familiars.is_empty()
	if alone: wish_card()
	var doors := HBoxContainer.new()
	content.add_child(doors)
	doors.add_child(door("OpenAtelier", "Keeper’s Atelier", "create & dress", show_page.bind("Atelier")))
	if not alone: doors.add_child(door("OpenJournal", "Moon Journal", journal_view.entry_text(), show_page.bind("Journal")))
	if not alone: wish_line()
	var room := Control.new()
	room.name = "Room"
	room.mouse_filter = Control.MOUSE_FILTER_PASS
	room.custom_minimum_size.y = room_height()
	room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(room)
	var environment := MoonUI.image(catalog.data.presentation.environment, Vector2.ZERO)
	environment.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	room.add_child(environment)
	# All placements use content positions in the same 540 x 600 coordinate space.
	room.resized.connect(layout_room.bind(room))
	for slot in catalog.section("slots"):
		if not state.value.placements.has(slot.id):
			continue
		var decor := catalog.find_entry("decorations", state.value.placements[slot.id])
		var art := MoonUI.image(decor.art, Vector2.ZERO)
		art.name = "Placed_" + decor.id
		art.set_meta("room_position", Vector2(float(slot.position[0]), float(slot.position[1])))
		var dimensions: Array = slot.get("size", [100.0 * float(slot.scale), 100.0 * float(slot.scale)])
		art.set_meta("room_size", Vector2(float(dimensions[0]), float(dimensions[1])))
		art.z_index = int(slot.z)
		room.add_child(art)
		if str(decor.category) == "lighting" and effects.enabled: glow(art)
		# Touching a treasure asks about it. Inside the picture, so whoever
		# sits in front of it is still the one who is tapped.
		var touch := MoonUI.button("", treasure_touched.bind(str(decor.id)))
		touch.name = "Touch_" + decor.id
		touch.flat = true
		touch.tooltip_text = decor.name
		touch.custom_minimum_size = Vector2.ZERO
		touch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for style_name in ["normal", "hover", "pressed", "focus"]: touch.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		art.add_child(touch)
	var seats := resting_places()
	var index := 0
	for familiar_entry in catalog.section("familiars"):
		var id: String = familiar_entry.id
		var custom_id: String = state.value.atelier.displays.get(id, "")
		if id not in state.value.familiars and custom_id.is_empty(): continue
		var familiar := catalog.find_entry("familiars", id)
		var rabbit: BaseButton
		if custom_id.is_empty():
			var original := TextureButton.new()
			original.texture_normal = MoonUI.texture(familiar.art)
			original.ignore_texture_size = true
			original.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			rabbit = original
			rabbit.name = "Familiar_" + id
			rabbit.pressed.connect(interact.bind(id, rabbit))
		else:
			rabbit = Button.new()
			for style_name in ["normal", "hover", "pressed", "focus"]: rabbit.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
			var actor := MoonLayeredActor.new()
			actor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			rabbit.add_child(actor)
			actor.set_appearance(atelier.design(custom_id).appearance)
			rabbit.name = "CustomGuest_" + id
			rabbit.pressed.connect(atelier_guest.bind(custom_id))
		rabbit.mouse_filter = Control.MOUSE_FILTER_PASS
		var stands := MoonHousehold.standing(seats[id], float(familiar.get("sanctuary_scale", 1.0)))
		rabbit.set_meta("room_position", stands.get_center())
		rabbit.set_meta("room_size", stands.size)
		# Whoever sits nearer the front is drawn in front.
		rabbit.z_index = 3 + seats.values().filter(func(spot: Vector2) -> bool: return spot.y < seats[id].y).size()
		rabbit.tooltip_text = familiar.name if custom_id.is_empty() else atelier_view.title(atelier.design(custom_id))
		if custom_id.is_empty() and companions.content(id):
			# Something they love is placed: a quiet heart, nothing to maintain.
			var heart := MoonUI.heart(18)
			heart.name = "Content_" + id
			heart.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			heart.offset_left = -26
			heart.offset_right = -8
			heart.offset_top = 8
			heart.offset_bottom = 26
			rabbit.add_child(heart)
		room.add_child(rabbit)
		if not state.value.settings.reduced_motion:
			breathe(rabbit, household.manner(id) if custom_id.is_empty() else {"breath": 1.6 + index * 0.12, "rise": 0.025})
		index += 1
	for frame in store.frames:
		var keeper_id: String = state.value.atelier.portrait_displays.get(frame.id, "")
		if keeper_id.is_empty() or atelier.keeper(keeper_id).is_empty(): continue
		room.add_child(portrait_frame(frame, atelier.keeper(keeper_id)))
	if state.value.atelier.resident.visible:
		var resident := MoonResident.new()
		resident.z_index = 12
		resident.configure(state.value.placements, state.value.settings.reduced_motion)
		resident.greeted.connect(func() -> void:
			status = "The little cat leans into your hand, then returns to its quiet exploring."
			toast.text = status
			if state.value.atelier.resident.sound: audio.play_resident_cue())
		room.add_child(resident)
	if not state.value.settings.reduced_motion:
		for star_position in [Vector2(223, 103), Vector2(305, 236), Vector2(272, 300)]:
			var star := MoonUI.label("✧", 13, MoonUI.GOLD)
			star.mouse_filter = Control.MOUSE_FILTER_IGNORE
			star.set_meta("room_position", star_position)
			star.set_meta("room_size", Vector2(16, 18))
			room.add_child(star)
			var shimmer := star.create_tween().set_loops()
			shimmer.tween_property(star, "modulate:a", 0.2, 2.0).set_trans(Tween.TRANS_SINE)
			shimmer.tween_property(star, "modulate:a", 0.9, 2.0).set_trans(Tween.TRANS_SINE)
	sanctuary_view.apply_atmosphere(room)
	home_life(room)
	if not state.value.owned_decor.is_empty():
		var changes := HBoxContainer.new()
		content.add_child(changes)
		for entry in [["HomeArrange", "Arrange the room", "room"], ["HomeLight", "Change the light", "lights"]]:
			changes.add_child(sanctuary_view.small(entry[1], entry[0], sanctuary_view.open_section.bind(entry[2])))
	if not alone and next_familiar().is_empty(): wish_card()
	ideas_card()
	if not state.value.atelier.project.is_empty(): atelier_view.project_card(content)
	var companion := MoonUI.card(content)
	companion.add_child(MoonUI.label("A curious visitor", 24, MoonUI.GOLD))
	companion.add_child(MoonUI.button("Invite the little cat" if not state.value.atelier.resident.visible else "Let the cat rest elsewhere", toggle_resident))
	companion.add_child(MoonUI.button("Cat sounds: on" if state.value.atelier.resident.sound else "Cat sounds: off", toggle_resident_sound))
	if personalization.get("enabled", false):
		content.add_child(MoonUI.button("A letter for the Keeper", show_letter))

# Where everyone rests: shared out anew each time the household changes or
# the player comes home from a longer while elsewhere, and steady in between.
func resting_places() -> Dictionary:
	var guests: Array = state.value.atelier.displays.keys().filter(func(id: String) -> bool: return not str(state.value.atelier.displays[id]).is_empty())
	var present: Array = state.value.familiars.duplicate()
	for id in guests:
		if id not in present: present.append(id)
	var key := JSON.stringify([present, guests, state.value.placements])
	var now := Time.get_ticks_msec()
	if seating.is_empty() or seating_key != key or now - last_home > RESEAT_AFTER_MSEC:
		seating = household.seating(present, guests)
		seating_key = key
	last_home = now
	return seating

# Each friend's own small way of keeping still.
# Lamps and candles are never quite still: a slow, shallow brightening that
# no two of them keep the same time with.
func glow(art: Control) -> void:
	var slow := 1.9 + 0.7 * absf(sin(float(str(art.name).hash() % 1000)))
	var light := art.create_tween().set_loops()
	light.tween_property(art, "self_modulate", Color(1.12, 1.09, 1.02), slow).set_trans(Tween.TRANS_SINE)
	light.tween_property(art, "self_modulate", Color(0.96, 0.95, 0.94), slow * 1.3).set_trans(Tween.TRANS_SINE)

func breathe(rabbit: Control, way: Dictionary) -> void:
	var length := float(way.breath)
	var breathing := rabbit.create_tween().set_loops()
	breathing.tween_property(rabbit, "scale:y", 1.0 + float(way.rise), length).set_trans(Tween.TRANS_SINE)
	breathing.tween_property(rabbit, "scale:y", 1.0, length).set_trans(Tween.TRANS_SINE)
	if way.has("sway"):
		var swaying := rabbit.create_tween().set_loops()
		var tilt := deg_to_rad(float(way.sway))
		swaying.tween_property(rabbit, "rotation", tilt, length * 2.3).set_trans(Tween.TRANS_SINE)
		swaying.tween_property(rabbit, "rotation", -tilt, length * 2.3).set_trans(Tween.TRANS_SINE)
	if way.has("fade"):
		var fading := rabbit.create_tween().set_loops()
		fading.tween_property(rabbit, "self_modulate:a", float(way.fade), length * 1.9).set_trans(Tween.TRANS_SINE)
		fading.tween_property(rabbit, "self_modulate:a", 1.0, length * 1.9).set_trans(Tween.TRANS_SINE)

# What the next little soul is hoping for, and the way there.
func wish_card() -> void:
	var next := next_familiar()
	if not next.is_empty():
		var card := MoonUI.card(content)
		card.name = "SmallWish"
		card.add_child(MoonUI.label("A small wish", 22, MoonUI.GOLD))
		var recipe := catalog.find_entry("recipes", next.offering)
		var step := wish_step(next)
		var description := "A visitor is waiting for " + str(recipe.name) + "."
		if state.value.familiars.is_empty(): description = "Something small is scratching at the door. It would love %s, gathered and brewed by you." % MoonCatalog.one(recipe.name)
		var action := "Follow the trail"
		if step == "altar":
			description = str(recipe.name) + " is prepared. A little soul is ready to meet you."
			action = "Visit the altar"
		elif step == "brew":
			description = "Your pantry has everything for " + str(recipe.name) + "."
			action = "Visit the cauldron"
		card.add_child(MoonUI.label(description))
		var wish_action := MoonUI.button(action, follow_wish)
		wish_action.name = "WishAction"
		card.add_child(wish_action)
	else:
		content.add_child(MoonUI.label("Every little soul. One place to belong.", 23, MoonUI.GOLD))

# With friends at home the same wish is one line above the room: below it, the
# next step lay past the edge of the screen.
func wish_line() -> void:
	var next := next_familiar()
	if next.is_empty(): return
	var recipe: String = catalog.find_entry("recipes", next.offering).name
	var line := door("WishAction", "A small wish", {
		"gather": "Gather for %s" % recipe,
		"brew": "Your pantry has everything for %s" % recipe,
		"altar": "%s is prepared; someone is waiting" % recipe}[wish_step(next)], follow_wish)
	content.add_child(line)

# A way into one of the burrow's books: its name, and what waits inside.
func door(node_name: String, title: String, detail: String, action: Callable) -> Button:
	var button := MoonUI.button("%s\n%s" % [title, detail], action)
	button.name = node_name
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_constant_override("line_spacing", 0)
	button.custom_minimum_size = Vector2(0, 76)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return button

# A few optional next things, once the first friend is home. One tap each.
func ideas_card() -> void:
	if state.value.familiars.is_empty() or ideas_hidden: return
	var list := ideas.suggestions(3)
	if atelier_view.keeper_view.sketch_waiting():
		# Whatever was interrupted comes first: it is the player's own work.
		list.push_front({"kind": "sketch", "text": "A Keeper sketch is waiting where you left it", "page": "Atelier", "target": "sketch"})
		list = list.slice(0, 3)
	var tale := tales.suggestion()
	if not tale.is_empty():
		# A collection the player chose to follow keeps first place.
		var place := 1 if not list.is_empty() and list[0].kind in ["follow", "sketch"] else 0
		list.insert(place, {"kind": "tale", "text": str(tale.text), "page": "Journal", "target": str(tale.target)})
		list = list.slice(0, 3)
	if list.is_empty(): return
	var card := MoonUI.card(content)
	card.get_parent().name = "IdeasCard"
	card.add_child(MoonUI.label("Ideas for now", 22, MoonUI.GOLD))
	for index in list.size():
		var idea: Dictionary = list[index]
		var button := MoonUI.button(str(idea.text), go_to.bind(str(idea.page), str(idea.target)))
		button.name = "Idea%d_%s" % [index, idea.kind]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 19)
		button.custom_minimum_size.y = 64
		card.add_child(button)
	var hide := MoonUI.button("Not now", hide_ideas)
	hide.name = "HideIdeas"
	hide.add_theme_font_size_override("font_size", 17)
	hide.custom_minimum_size.y = 56
	card.add_child(hide)

func hide_ideas() -> void:
	ideas_hidden = true
	show_page("Home", true)

# Opens what an idea or a collection route names.
func go_to(destination: String, target: String = "") -> void:
	match destination:
		"Place": wander_view.visit(target)
		"Craft":
			opened_recipe = target
			show_page("Craft")
			if not target.is_empty(): focus_recipe(target)
		"Decor":
			if not target.is_empty(): sanctuary_view.section = "treasures" if not catalog.find_entry("decorations", target).is_empty() else "room"
			show_page("Decor")
			if not catalog.find_entry("decorations", target).is_empty():
				sanctuary_view.showing = "all"
				show_page("Decor")
				focus_decoration(target)
			if catalog.section("slots").any(func(slot: Dictionary) -> bool: return slot.id == target):
				sanctuary_view.open_nook(target, "")
		"Atelier":
			if target == "sketch":
				atelier_view.recovery_offered = true
				atelier_view.keeper_view.resume_sketch()
			else: show_page("Atelier")
		"Journal": journal_view.open_at(target)
		_: show_page(destination)

# The sanctuary grows with the screen: whatever height a phone has beyond the
# design's own goes to the room, until the painting fills the column. A short
# screen keeps the original size, so what follows stays within reach.
func room_height() -> float:
	var screen := get_viewport_rect().size
	var column := screen.x - page_margin.get_theme_constant("margin_left") - page_margin.get_theme_constant("margin_right")
	var designed := float(ProjectSettings.get_setting("display/window/size/viewport_height"))
	return clampf(440.0 + screen.y - safe.top - safe.bottom - designed, 440.0, maxf(440.0, column * 600.0 / 540.0))

func layout_room(room: Control) -> void:
	var scale_factor := minf(room.size.x / 540.0, room.size.y / 600.0)
	var origin := (room.size - Vector2(540, 600) * scale_factor) * 0.5
	for child in room.get_children():
		if child.has_meta("room_position"):
			effects.cancel_bounce(child)
			child.size = child.get_meta("room_size") * scale_factor
			child.position = origin + child.get_meta("room_position") * scale_factor - child.size * 0.5
			child.set_meta("rest_position", child.position)
			child.pivot_offset = child.size * 0.5

# A saved Keeper hangs in a procedural candlelit frame at a data-defined spot;
# it never replaces authored guests or the original decor placement map.
func portrait_frame(frame: Dictionary, record: Dictionary) -> Button:
	var holder := Button.new()
	holder.name = "PortraitFrame_" + frame.id
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	var border := MoonUI.style(Color("241d2e"), MoonUI.GOLD, 5)
	border.set_border_width_all(3)
	border.shadow_color = Color(0, 0, 0, 0.45)
	border.shadow_size = 6
	border.shadow_offset = Vector2(2, 4)
	for style_name in ["normal", "hover", "pressed", "focus"]: holder.add_theme_stylebox_override(style_name, border)
	var picture := MoonKeeperPortrait.new()
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	picture.offset_left = 5
	picture.offset_top = 5
	picture.offset_right = -5
	picture.offset_bottom = -5
	holder.add_child(picture)
	picture.set_appearance(record.appearance)
	holder.tooltip_text = atelier_view.keeper_view.title(record)
	holder.set_meta("room_position", Vector2(float(frame.position[0]), float(frame.position[1])))
	holder.set_meta("room_size", Vector2(float(frame.size[0]), float(frame.size[1])))
	holder.z_index = int(frame.z)
	holder.pressed.connect(portrait_visit.bind(record.id))
	var friend := atelier.companion(record.id)
	if not friend.is_empty():
		var badge := MoonUI.image(catalog.find_entry("familiars", friend).portrait, Vector2.ZERO)
		badge.name = "PortraitCompanion"
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		badge.offset_left = -30
		badge.offset_top = -34
		badge.offset_right = 12
		badge.offset_bottom = 10
		holder.add_child(badge)
	return holder

func portrait_visit(id: String) -> void:
	var record := atelier.keeper(id)
	if record.is_empty(): return
	var view: MoonKeeperView = atelier_view.keeper_view
	var box := dialog(view.title(record))
	var stage := CenterContainer.new()
	box.add_child(stage)
	var picture := view.portrait(record.appearance, 460, "PortraitVisitImage")
	picture.detailed = true
	stage.add_child(picture)
	if not str(record.notes).is_empty(): box.add_child(MoonUI.label(record.notes, 18))
	var friend := atelier.companion(id)
	var choose := MoonUI.button("Companion: " + (catalog.find_entry("familiars", friend).name if not friend.is_empty() else "choose a friend"), choose_companion.bind(id), store.writable and not state.value.familiars.is_empty())
	choose.name = "PortraitVisitCompanion"
	box.add_child(choose)
	var open := MoonUI.button("Open in the sketchbook", func() -> void:
		close_overlay()
		view.open_keeper(id))
	open.name = "PortraitVisitEdit"
	box.add_child(open)
	var down := MoonUI.button("Take down this portrait", func() -> void:
		var outcome := atelier.hang_portrait("", atelier.displayed_frame(id))
		status = outcome.message
		close_overlay()
		show_page("Home", true), store.writable)
	down.name = "PortraitVisitTakeDown"
	box.add_child(down)

func choose_companion(keeper_id: String) -> void:
	var record := atelier.keeper(keeper_id)
	var box := dialog("A companion for " + atelier_view.keeper_view.title(record), "Not now")
	box.add_child(MoonUI.label("Who keeps this Keeper company? Their friend will mention them, and sits by their portrait.", 19))
	for familiar_id in state.value.familiars:
		var familiar := catalog.find_entry("familiars", familiar_id)
		var option := MoonUI.button(("✓ " if atelier.companion(keeper_id) == familiar_id else "") + familiar.name, set_companion.bind(keeper_id, familiar_id))
		option.name = "Companion_" + familiar_id
		option.icon = MoonUI.texture(familiar.portrait)
		option.expand_icon = true
		option.add_theme_constant_override("icon_max_width", 44)
		box.add_child(option)
	if not atelier.companion(keeper_id).is_empty():
		var none := MoonUI.button("No companion", set_companion.bind(keeper_id, ""))
		none.name = "Companion_none"
		box.add_child(none)

func set_companion(keeper_id: String, familiar_id: String) -> void:
	var outcome := atelier.set_companion(keeper_id, familiar_id)
	status = outcome.message
	close_overlay()
	show_page(page, true)
	if outcome.ok and page == "Home": portrait_visit(keeper_id)

func atelier_guest(id: String) -> void:
	var design := atelier.design(id)
	var box := dialog(atelier_view.title(design))
	box.add_child(MoonUI.label("A character from your sketchbook, at home beneath the moon."))
	box.add_child(MoonUI.button("Visit the Atelier", func() -> void:
		close_overlay()
		atelier_view.open_design(id)))

func toggle_resident() -> void:
	var preference: Dictionary = state.value.atelier.resident
	var result := atelier.resident(not preference.visible, preference.sound)
	status = result.message
	show_page("Home", true)

func toggle_resident_sound() -> void:
	var preference: Dictionary = state.value.atelier.resident
	var result := atelier.resident(preference.visible, not preference.sound)
	status = result.message
	show_page("Home", true)

func next_familiar() -> Dictionary:
	# Prefer an already prepared offering, then a pantry-ready recipe. Stable
	# catalogue order breaks ties; this is a suggestion, never an action or gate.
	var next: Dictionary = {}
	var best_priority := -1
	for familiar in catalog.section("familiars"):
		if familiar.id not in state.value.familiars and state.value.familiars.size() >= int(familiar.unlock):
			var step := wish_step(familiar)
			var priority := 2 if step == "altar" else (1 if step == "brew" else 0)
			if priority > best_priority:
				next = familiar
				best_priority = priority
	return next

func wish_step(familiar: Dictionary) -> String:
	if int(state.value.offerings.get(familiar.offering, 0)) > 0:
		return "altar"
	return "brew" if progression.can_craft(catalog.find_entry("recipes", familiar.offering)) else "gather"

func follow_wish() -> void:
	# Re-read live state so navigation never follows stale prepared/inventory data.
	var next := next_familiar()
	if next.is_empty():
		return
	if wish_step(next) == "gather":
		show_page("Forage")
	else:
		show_page("Craft")
		focus_recipe(next.offering)

func forage_screen() -> void:
	var trails := HBoxContainer.new()
	content.add_child(trails)
	var families: Array = []
	for item in catalog.section("ingredients"):
		if int(item.tier) == 1 and item.family not in families:
			families.append(item.family)
	for family in families:
		var text: String = {"botanical": "Leaves", "fungal": "Mushrooms", "mineral": "Crystals"}.get(family, str(family).capitalize())
		trails.add_child(MoonUI.button(("• " if trail == family else "") + text, choose_trail.bind(family)))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	content.add_child(grid)
	# Gentle guidance: ✦ on tiles the current wish can use, and a gold edge on
	# every tile the selected one can merge with.
	var wish_ids: Array = []
	var wish_visitor := next_familiar()
	if not wish_visitor.is_empty() and wish_step(wish_visitor) not in ["altar", "brew"]:
		wish_ids = foraging.wanted(catalog.find_entry("recipes", wish_visitor.offering).requirements)
	var selected_id: String = state.value.board[selected] if selected >= 0 else ""
	var can_merge: bool = not selected_id.is_empty() and not str(catalog.ingredient(selected_id).get("next", "")).is_empty()
	for i in 30:
		var id: String = state.value.board[i]
		var tile := Button.new()
		tile.name = "Tile%d" % i
		tile.mouse_filter = Control.MOUSE_FILTER_PASS
		tile.custom_minimum_size = Vector2(0, 72)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.add_theme_stylebox_override("normal", MoonUI.tile_style(MoonUI.PLUM, Color("56465f")))
		tile.add_theme_stylebox_override("hover", MoonUI.tile_style(Color("493b58"), MoonUI.LILAC))
		tile.add_theme_stylebox_override("pressed", MoonUI.tile_style(Color("635173"), MoonUI.GOLD))
		tile.pressed.connect(tile_pressed.bind(i))
		if i == selected:
			tile.add_theme_stylebox_override("normal", MoonUI.tile_style(Color("75608c"), MoonUI.IVORY))
		if not id.is_empty():
			var item := catalog.ingredient(id)
			tile.icon = MoonUI.texture(item.art)
			tile.expand_icon = true
			tile.add_theme_constant_override("icon_max_width", 64)
			tile.tooltip_text = item.name + " · tier " + str(int(item.tier))
			var tier_badge := Label.new()
			tier_badge.name = "Tier"
			tier_badge.text = str(int(item.tier))
			tier_badge.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
			tier_badge.offset_left = -28
			tier_badge.offset_top = -26
			tier_badge.offset_right = -5
			tier_badge.offset_bottom = -3
			tier_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			tier_badge.add_theme_font_size_override("font_size", 18)
			tier_badge.add_theme_color_override("font_color", MoonUI.GOLD)
			tier_badge.add_theme_color_override("font_outline_color", MoonUI.INK)
			tier_badge.add_theme_constant_override("outline_size", 4)
			tier_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tile.add_child(tier_badge)
			if id in wish_ids:
				var mark := Label.new()
				mark.name = "WishMark"
				mark.text = "✦"
				mark.position = Vector2(5, 1)
				mark.add_theme_font_size_override("font_size", 18)
				mark.add_theme_color_override("font_color", Color("e7a3c0"))
				mark.add_theme_color_override("font_outline_color", MoonUI.INK)
				mark.add_theme_constant_override("outline_size", 4)
				mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tile.add_child(mark)
			if can_merge and i != selected and id == selected_id:
				tile.set_meta("merge_partner", true)
				tile.add_theme_stylebox_override("normal", MoonUI.tile_style(Color("4a3d57"), Color("e7c56f")))
		else:
			tile.text = "·"
		grid.add_child(tile)
	var visitor := next_familiar()
	if not visitor.is_empty():
		var recipe := catalog.find_entry("recipes", visitor.offering)
		var requirements := PackedStringArray()
		for id in recipe.requirements:
			requirements.append("%s %d/%d" % [catalog.ingredient(id).name, int(state.value.inventory.get(id, 0)), int(recipe.requirements[id])])
		var wish_text := "Pantry wish · %s\n%s" % [recipe.name, " · ".join(requirements)]
		var step := wish_step(visitor)
		if step == "altar":
			wish_text = "%s is prepared.\nVisit Craft to place it at the altar." % recipe.name
		elif step == "brew":
			wish_text = "Ready to brew · %s\nYour pantry is ready. Visit Craft." % recipe.name
		var wish := MoonUI.backed_label(wish_text, 16)
		wish.name = "PantryWish"
		content.add_child(wish)
	elif visitor.is_empty():
		# Everyone is home: say what gathering is still for.
		var purpose := MoonUI.backed_label("Everyone is home. Gather for treats to share, or harvest Moon Dust for treasures.", 16)
		purpose.name = "BoardPurpose"
		content.add_child(purpose)
	var selected_name := tutorial_hint() if int(state.value.tutorial) < 6 else forage_status
	if selected >= 0 and not state.value.board[selected].is_empty():
		var item := catalog.ingredient(state.value.board[selected])
		selected_name = "%s · Tier %d · Harvest +%d Dust" % [item.name, int(item.tier), int(item.harvest)]
	action_bar.add_child(MoonUI.backed_label(selected_name, 17))
	var actions := HBoxContainer.new()
	action_bar.add_child(actions)
	actions.add_child(MoonUI.button("Forage +1", do_forage))
	var pantry_button := MoonUI.button("Store", collect_selected.bind(false), selected >= 0)
	pantry_button.tooltip_text = "Store selected ingredient in your pantry for recipes"
	actions.add_child(pantry_button)
	var harvest_button := MoonUI.button("Harvest", collect_selected.bind(true), selected >= 0)
	harvest_button.tooltip_text = "Consume selected ingredient for Moon Dust"
	actions.add_child(harvest_button)
	var helpers := HBoxContainer.new()
	action_bar.add_child(helpers)
	var tidy := MoonUI.button("Tidy", tidy_board)
	tidy.name = "TidyBoard"
	tidy.tooltip_text = "Put like ingredients side by side"
	tidy.custom_minimum_size.y = 56
	helpers.add_child(tidy)
	var pairs := MoonUI.button("Pair up", pair_up)
	pairs.name = "PairUp"
	pairs.tooltip_text = "Merge every matching pair once, as if you tapped each"
	pairs.custom_minimum_size.y = 56
	helpers.add_child(pairs)
	# Two more helpers once the first friend has arrived, so the first
	# minutes stay simple. Both only do several taps at once.
	if int(state.value.tutorial) >= 6:
		var handful := MoonUI.button("Handful", forage_handful)
		handful.name = "ForageHandful"
		handful.tooltip_text = "Forage five at once on this trail"
		helpers.add_child(handful)
		if not wish_ids.is_empty():
			var keep := MoonUI.button("Store ✦", store_wanted, not foraging.storable(catalog.find_entry("recipes", wish_visitor.offering).requirements).is_empty())
			keep.name = "StoreWanted"
			keep.tooltip_text = "Store every finished ingredient the wish still needs"
			helpers.add_child(keep)
		for helper in helpers.get_children():
			helper.custom_minimum_size.y = 56
			helper.add_theme_font_size_override("font_size", 20)

func choose_trail(family: String) -> void:
	trail = family
	show_page("Forage", true)

func do_forage() -> void:
	act(foraging.forage(trail))

func tile_pressed(index: int) -> void:
	if selected < 0:
		if state.value.board[index] != "":
			selected = index
		show_page("Forage", true)
	elif selected == index:
		selected = -1
		show_page("Forage", true)
	else:
		var result := foraging.move(selected, index)
		selected = -1
		act(result)
		if result.ok and result.get("merged", false):
			feedback_after_layout("merge", "Tile%d" % index)

func tidy_board() -> void:
	selected = -1
	act(foraging.tidy())

func pair_up() -> void:
	selected = -1
	act(foraging.pair_up())

func forage_handful() -> void:
	selected = -1
	act(foraging.handful(trail))

func store_wanted() -> void:
	selected = -1
	var visitor := next_familiar()
	if not visitor.is_empty(): act(foraging.store_wanted(catalog.find_entry("recipes", visitor.offering).requirements))

func collect_selected(harvest: bool) -> void:
	var result := foraging.collect(selected, harvest)
	if result.ok and harvest:
		result["feedback_target"] = "Tile%d" % selected
	selected = -1
	act(result)

func craft_screen() -> void:
	heading("The cauldron", "Store board ingredients in your pantry. Every offering calls one particular friend.")
	var ordered_recipes: Array = []
	var locked_recipes: Array = []
	for recipe in catalog.section("recipes"):
		if progression.available(recipe):
			ordered_recipes.append(recipe)
		else:
			locked_recipes.append(recipe)
	# What can happen now comes first: an offering ready for the altar, then
	# one that can be brewed for someone, then who is still to be called, then
	# treats with an untold story. Finished pages follow, folded small.
	var ranks := {}
	for recipe in ordered_recipes: ranks[recipe.id] = recipe_rank(recipe) * 100 + ordered_recipes.find(recipe)
	ordered_recipes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return ranks[a.id] < ranks[b.id])
	ordered_recipes.append_array(locked_recipes)
	var projects_added := false
	for recipe in ordered_recipes:
		if not projects_added and not progression.available(recipe):
			atelier_view.project_card(content)
			projects_added = true
		var card := MoonUI.card(content)
		card.name = "Recipe_" + recipe.id
		var unlocked := progression.available(recipe)
		if not unlocked:
			card.add_child(MoonUI.label("A sealed page", 24, MoonUI.GOLD))
			card.add_child(MoonUI.label("Welcome %s to unseal this recipe." % remaining_friend_phrase(int(recipe.unlock))))
			continue
		if recipe_rank(recipe) == 4 and recipe.id != opened_recipe:
			folded_recipe(card, recipe)
			continue
		var preview := VBoxContainer.new()
		preview.name = "OfferingPreview"
		card.add_child(preview)
		var row := HBoxContainer.new()
		preview.add_child(row)
		var art := MoonUI.image(recipe.art, Vector2(112, 112))
		art.name = "OfferingArt"
		row.add_child(art)
		var description := VBoxContainer.new()
		description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(description)
		description.add_child(MoonUI.label(recipe.name, 24, MoonUI.GOLD))
		description.add_child(MoonUI.label(recipe.description, 18))
		var owned := int(state.value.offerings.get(recipe.id, 0))
		if owned > 0:
			preview.add_child(MoonUI.label("%d offering%s prepared" % [owned, "" if owned == 1 else "s"], 18, MoonUI.GOLD))
			for familiar in catalog.section("familiars"):
				if familiar.offering == recipe.id and familiar.id not in state.value.familiars:
					var altar := MoonUI.button("Place at the altar", summon.bind(familiar.id), state.value.familiars.size() >= int(familiar.unlock))
					altar.add_theme_stylebox_override("normal", MoonUI.style(Color("493b58"), MoonUI.GOLD))
					altar.add_theme_color_override("font_color", MoonUI.GOLD)
					altar.set_meta("summon_id", familiar.id)
					preview.add_child(altar)
		card.add_child(MoonUI.label("In your pantry", 16, Color("bfb0cc")))
		var still_calling := false
		for familiar in catalog.section("familiars"):
			if familiar.offering == recipe.id and (familiar.id not in state.value.familiars or not companions.treat_known(familiar.id)): still_calling = true
		for id in recipe.requirements:
			var requirement_row := HBoxContainer.new()
			card.add_child(requirement_row)
			requirement_row.add_child(MoonUI.image(catalog.ingredient(id).art, Vector2(32, 32)))
			requirement_row.add_child(MoonUI.label("%s   %d / %d" % [catalog.ingredient(id).name, int(state.value.inventory.get(id, 0)), int(recipe.requirements[id])], 18))
			if still_calling and int(state.value.inventory.get(id, 0)) < int(recipe.requirements[id]):
				var route := MoonUI.label("↳ " + route_text(id), 16, Color("bfb0cc"))
				route.name = "Route_" + id
				card.add_child(route)
		var brew := MoonUI.button("Brew another" if owned > 0 else "Brew offering", craft.bind(recipe.id), progression.can_craft(recipe))
		brew.name = "BrewAction"
		brew.set_meta("recipe_id", recipe.id)
		card.add_child(brew)
		if still_calling and not progression.can_craft(recipe):
			var gather := MoonUI.button("Gather on the board", gather_for.bind(recipe.id))
			gather.name = "GatherFor_" + recipe.id
			gather.custom_minimum_size.y = 56
			card.add_child(gather)
		for familiar in catalog.section("familiars"):
			if familiar.offering == recipe.id and familiar.id in state.value.familiars:
				card.add_child(MoonUI.label(familiar.name + " has found a home here.", 17, Color("b9cbb9")))
				if owned > 0:
					var share_button := MoonUI.button("Share one with " + str(familiar.name), share_treat.bind(familiar.id), store.writable)
					share_button.name = "Share_" + familiar.id
					card.add_child(share_button)
				elif not companions.treat_known(familiar.id):
					card.add_child(MoonUI.label("%s would love to share one with you. There is a story in it." % familiar.name, 17, Color("e7a3c0")))
	if not projects_added: atelier_view.project_card(content)

# 0 ready for the altar, 1 can be brewed for someone, 2 someone still to
# call, 3 a treat with a story not yet told, 4 nothing new to see.
func recipe_rank(recipe: Dictionary) -> int:
	var friend: Dictionary = {}
	for familiar in catalog.section("familiars"):
		if familiar.offering == recipe.id: friend = familiar
	var prepared := int(state.value.offerings.get(recipe.id, 0)) > 0
	if friend.id not in state.value.familiars:
		if prepared: return 0
		return 1 if progression.can_craft(recipe) else 2
	if not companions.treat_known(friend.id): return 1 if prepared or progression.can_craft(recipe) else 3
	return 4

# A recipe whose friend is home and whose story is told: one line, opened
# when the player wants it.
func folded_recipe(card: VBoxContainer, recipe: Dictionary) -> void:
	var row := HBoxContainer.new()
	card.add_child(row)
	row.add_child(MoonUI.image(recipe.art, Vector2(56, 56)))
	var owned := int(state.value.offerings.get(recipe.id, 0))
	var text := MoonUI.label(recipe.name + (" · %d prepared" % owned if owned > 0 else ""), 20, MoonUI.GOLD)
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(text)
	var open := MoonUI.button("Open", open_recipe.bind(recipe.id))
	open.name = "OpenRecipe_" + recipe.id
	open.size_flags_horizontal = Control.SIZE_SHRINK_END
	open.custom_minimum_size = Vector2(110, 56)
	open.add_theme_font_size_override("font_size", 20)
	row.add_child(open)

func open_recipe(id: String) -> void:
	opened_recipe = id
	show_page("Craft", true)

# How to make an ingredient, in one line: forage the first tier, merge two of
# the tier below for the rest.
func route_text(id: String) -> String:
	var item := catalog.ingredient(id)
	var trail_name: String = {"botanical": "Leaves", "fungal": "Mushrooms", "mineral": "Crystals"}.get(item.family, str(item.family).capitalize())
	if int(item.tier) <= 1: return "Forage the %s trail on the board" % trail_name
	var below := catalog.ingredient("%s_%d" % [item.family, int(item.tier) - 1])
	var plural: String = below.name if str(below.name).ends_with("s") else below.name + "s"
	return "Merge two %s (%s trail), then Store" % [plural, trail_name]

# Opens the board on the trail of the first ingredient still needed.
func gather_for(recipe_id: String) -> void:
	var recipe := catalog.find_entry("recipes", recipe_id)
	for id in recipe.requirements:
		if int(state.value.inventory.get(id, 0)) < int(recipe.requirements[id]):
			trail = catalog.ingredient(id).family
			break
	show_page("Forage")

func craft(id: String) -> void:
	opened_recipe = id
	var result := progression.craft(id)
	act(result)
	if result.ok:
		focus_recipe(id, true)

func focus_recipe(id: String, newly_prepared: bool = false) -> void:
	# Let deferred cleanup/layout finish before focusing this recipe's useful
	# action. Only an actual craft gets the preparation effect.
	var revision := effects.generation
	await get_tree().process_frame
	await get_tree().process_frame
	if revision != effects.generation or page != "Craft" or (newly_prepared and int(state.value.offerings.get(id, 0)) < 1):
		return
	var card := content.find_child("Recipe_" + id, true, false) as Control
	if card:
		var target_name := "OfferingPreview" if int(state.value.offerings.get(id, 0)) > 0 else "BrewAction"
		var target := card.find_child(target_name, true, false) as Control
		if target:
			var panel := card.get_parent() as Control
			# Show the whole card with its rounded frame when it fits. On a
			# shorter viewport, focus the brew button or prepared art/altar group.
			scroll.ensure_control_visible(panel if panel and panel.size.y <= scroll.size.y else target)
			if newly_prepared:
				feedback_after_layout("craft", "OfferingArt", 0, "Recipe_" + id)

func summon(id: String) -> void:
	var closed: Array = wandering.data.locations.filter(func(item: Dictionary) -> bool: return not wandering.open(item.id))
	var result := progression.summon(id)
	if result.ok:
		for item in closed:
			if wandering.open(item.id): result.message += "\nA new path opens: " + item.name + " (Wander)"
	act(result)

func grimoire_screen() -> void:
	var shelves := HBoxContainer.new()
	content.add_child(shelves)
	var sketchbook := MoonUI.button("Atelier sketchbook", show_page.bind("Atelier"))
	sketchbook.name = "OpenSketchbook"
	var memories := MoonUI.button("Memories", journal_view.open_memories)
	memories.name = "OpenMemories"
	for shelf in [sketchbook, memories]:
		shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		shelves.add_child(shelf)
	heading("The familiar grimoire", "%d of %d friends · %d%% of a little constellation" % [state.value.familiars.size(), catalog.section("familiars").size(), roundi(float(state.value.familiars.size()) / catalog.section("familiars").size() * 100)])
	for familiar in catalog.section("familiars"):
		var found: bool = familiar.id in state.value.familiars
		var card := MoonUI.card(content)
		var row := HBoxContainer.new()
		card.add_child(row)
		var art := MoonUI.image(familiar.portrait, Vector2(78, 90), not found)
		row.add_child(art)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		text.add_child(MoonUI.label((familiar.name + (" · NEW" if familiar.id in state.value.new_familiars else "")) if found else "An unknown friend", 22, MoonUI.GOLD))
		text.add_child(MoonUI.label((familiar.affinity + " · " + familiar.rarity) if found else "Drawn to " + catalog.find_entry("recipes", familiar.offering).name, 17))
		for tale in tales.data.tales:
			if tale.familiar != familiar.id or tales.status(tale.id) not in ["available", "active"]: continue
			var waiting := MoonUI.label("Has something to tell you" if tales.available(tale.id) else "In the middle of “%s”" % tales.tale(tale.id).name, 17, Color("e7a3c0"))
			waiting.name = "GrimoireTale_" + str(tale.id)
			text.add_child(waiting)
		card.add_child(MoonUI.button("Read their page" if found else "A whisper in the margins", show_profile.bind(familiar.id)))

func decor_screen() -> void:
	sanctuary_view.screen()

func buy(id: String) -> void:
	act(progression.buy(id))
	if page == "Decor": focus_decoration(id)

func place(slot: String, id: String, move: bool = false) -> void:
	var previous := str(state.value.placements.get(slot, ""))
	var before := room_snapshot()
	var result := progression.place(slot, id, move)
	if result.ok:
		remember_room(before)
		pending_placement = id
		result["cue"] = "place"
	act(result)
	focus_decoration(id if not id.is_empty() else previous)
	if result.ok and not id.is_empty():
		if sanctuary_view.current_section() == "room": feedback_after_layout("place", "Preview_" + id, 0, "ArrangingRoom")
		else: feedback_after_layout("place", "DecorArt", 0, "Decor_" + id)

# From the nook picker: the chosen treasure moves here if it was elsewhere.
func arrange(slot: String, id: String) -> void:
	close_overlay()
	var wistful: Array = state.value.familiars.filter(func(friend: String) -> bool: return not companions.content(friend))
	place(slot, id, true)
	# Say who it made happy, so arranging has somebody in it.
	var delighted: Array = wistful.filter(func(friend: String) -> bool: return companions.content(friend))
	if not delighted.is_empty():
		status += " " + MoonUI.names(delighted.map(func(friend: String) -> String: return str(catalog.find_entry("familiars", friend).name))) + (" is" if delighted.size() == 1 else " are") + " delighted."
		toast.text = status

func undo_placement() -> void:
	if placement_history.is_empty(): return
	var before: Dictionary = placement_history.pop_back()
	state.value.placements = before.placements
	if before.atmosphere.is_empty(): state.value.erase("atmosphere")
	else: state.value["atmosphere"] = before.atmosphere
	# Portraits too, where the change had moved them; only Keepers who are
	# still in the sketchbook go back on the wall.
	if before.has("portraits"): state.value.atelier.portrait_displays = {}
	for frame in before.get("portraits", {}):
		if not atelier.keeper(str(before.portraits[frame])).is_empty(): state.value.atelier.portrait_displays[frame] = before.portraits[frame]
	act({"ok": true, "message": "Put back the way it was.", "cue": "place"})

# The room as it is: what is out, and the light. Undo covers both.
# Portraits only when asked for: a treasure moved back must not take down a
# portrait hung since.
func room_snapshot(with_portraits: bool = false) -> Dictionary:
	if with_portraits: return room_snapshot().merged({"portraits": state.value.atelier.portrait_displays.duplicate()})
	return {"placements": state.value.placements.duplicate(), "atmosphere": str(state.value.get("atmosphere", ""))}

func remember_room(before: Dictionary) -> void:
	if before == room_snapshot(before.has("portraits")): return
	placement_history.append(before)
	if placement_history.size() > 20: placement_history.pop_front()

func choose_atmosphere(id: String) -> void:
	var before := room_snapshot()
	var result := sanctuary.choose(id)
	if result.ok: remember_room(before)
	act(result)

# A short name, asked for in a dialog. `confirm` is given the text and says
# whether it would do.
func ask_name(title: String, current: String, confirm: Callable, after: Callable = Callable(), refuse: String = "Keep the old name") -> void:
	var box := dialog(title, refuse)
	box.name = "AskName"
	var field := LineEdit.new()
	field.name = "AskNameField"
	field.max_length = MoonSaveStore.MAX_NAME
	field.text = current
	field.select_all_on_focus = true
	field.custom_minimum_size.y = 66
	field.add_theme_font_size_override("font_size", 25)
	box.add_child(field)
	var done := func() -> void:
		DisplayServer.virtual_keyboard_hide()
		var outcome: Dictionary = confirm.call(field.text)
		if not outcome.ok:
			status = outcome.message
			toast.text = status
			return
		close_overlay()
		if after.is_valid(): after.call(outcome)
		else: act(outcome)
	var save := MoonUI.button("Save the name", done, store.writable)
	save.name = "AskNameSave"
	box.add_child(save)
	field.text_submitted.connect(func(_text: String) -> void: done.call())

func focus_decoration(id: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if page != "Decor":
		return
	var card := content.find_child("Decor_" + id, true, false) as Control
	if card:
		scroll.ensure_control_visible(card.get_parent())

# The household notices you: once per session a friend welcomes you home,
# and while you linger, now and then someone says something unprompted. Only
# words: nothing is saved, owed or revealed, and nothing waits on the player.
const AMBIENT_SECONDS := 28.0
const AMBIENT_PER_VISIT := 3
const EXCHANGE_CHANCE := 0.6
const RESEAT_AFTER_MSEC := 180000

func home_life(room: Control) -> void:
	var greeting := companions.welcome()
	if not greeting.is_empty() and room.get_node_or_null("Familiar_" + str(greeting.familiar)) != null:
		# After the room has been laid out, so the bubble sits above them.
		get_tree().create_timer(0.6).timeout.connect(say_welcome.bind(str(greeting.familiar), str(greeting.text)))
	var ticker := Timer.new()
	ticker.name = "AmbientLife"
	ticker.wait_time = AMBIENT_SECONDS
	ticker.set_meta("remaining", AMBIENT_PER_VISIT)
	room.add_child(ticker)
	ticker.timeout.connect(ambient_line.bind(room, ticker))
	ticker.start()

# Looked up when the moment comes: the player may already have moved on.
func say_welcome(familiar_id: String, text: String) -> void:
	if page != "Home" or is_instance_valid(overlay): return
	var room := content.get_node_or_null("Room") as Control
	var greeter := room.get_node_or_null("Familiar_" + familiar_id) as Control if room != null else null
	if greeter != null: speech_bubble(greeter, text)

func ambient_line(room: Control, ticker: Timer) -> void:
	var remaining := int(ticker.get_meta("remaining", 0))
	if remaining <= 0 or page != "Home" or is_instance_valid(overlay) or room.get_node_or_null("SpeechBubble") != null: return
	var present: Array = room.get_children().filter(func(node: Node) -> bool: return str(node.name).begins_with("Familiar_"))
	if present.is_empty(): return
	var here: Array = present.map(func(node: Node) -> String: return str(node.name).trim_prefix("Familiar_"))
	# Sometimes two of them have something to say to each other instead.
	if here.size() > 1 and household.rng.randf() < EXCHANGE_CHANCE:
		var exchange := household.next_moment(here)
		if not exchange.is_empty():
			ticker.set_meta("remaining", remaining - 1)
			play_exchange(room, exchange, 0)
			return
	var friend := present[randi() % present.size()] as Control
	var line := companions.ambient(str(friend.name).trim_prefix("Familiar_"))
	if line.is_empty(): return
	ticker.set_meta("remaining", remaining - 1)
	speech_bubble(friend, line)

# One line at a time, each after the last has had time to be read. It stops
# the moment the player taps anyone, opens anything or leaves.
func play_exchange(room: Control, exchange: Dictionary, index: int) -> void:
	var line: Dictionary = exchange.lines[index]
	var speaker := room.get_node_or_null("Familiar_" + str(line.by)) as Control
	if speaker == null: return
	var bubble := speech_bubble(speaker, str(line.text))
	if bubble == null: return
	if not state.value.settings.reduced_motion: lean(speaker, room, exchange)
	if index + 1 >= exchange.lines.size(): return
	# A timer of the bubble's own: if anything replaces the bubble, or the
	# player leaves, the rest of the exchange goes with it.
	var pause := Timer.new()
	pause.one_shot = true
	pause.wait_time = MoonHousehold.reading_time(str(line.text)) * 0.75
	pause.timeout.connect(func() -> void:
		if page == "Home" and not is_instance_valid(overlay): play_exchange(room, exchange, index + 1))
	bubble.add_child(pause)
	pause.start()

# A small tilt toward whoever is being spoken to, and back.
func lean(speaker: Control, room: Control, exchange: Dictionary) -> void:
	for id in MoonHousehold.speakers(exchange):
		var other := room.get_node_or_null("Familiar_" + str(id)) as Control
		if other == null or other == speaker: continue
		var tilt := deg_to_rad(4.0 if other.position.x > speaker.position.x else -4.0)
		var leaning := speaker.create_tween()
		leaning.tween_property(speaker, "rotation", tilt, 0.35).set_trans(Tween.TRANS_SINE)
		leaning.tween_interval(1.4)
		leaning.tween_property(speaker, "rotation", 0.0, 0.5).set_trans(Tween.TRANS_SINE)

# The player has just done something here: let it be quiet for a while.
func quiet_now() -> void:
	var ticker := content.get_node_or_null("Room/AmbientLife") as Timer
	if ticker != null and ticker.is_inside_tree(): ticker.start()

func treasure_touched(decor_id: String) -> void:
	var room := content.get_node_or_null("Room") as Control
	var art := room.get_node_or_null("Placed_" + decor_id) as Control if room != null else null
	if art == null: return
	quiet_now()
	var here: Array = state.value.familiars.filter(func(id: String) -> bool: return room.get_node_or_null("Familiar_" + id) != null)
	var said := household.about_treasure(decor_id, here)
	if said.is_empty(): return
	var speaker: Control = null
	if not str(said.familiar).is_empty(): speaker = room.get_node_or_null("Familiar_" + str(said.familiar)) as Control
	status = said.text
	toast.text = status
	speech_bubble(speaker if speaker != null else art, said.text)
	audio.play_cue("tap" if speaker == null else "familiar")
	if speaker != null: effects.bounce(speaker)

func interact(id: String, rabbit: Control) -> void:
	var familiar := catalog.find_entry("familiars", id)
	quiet_now()
	if tales_view.wants_to_talk(id):
		audio.play_cue("familiar")
		effects.bounce(rabbit)
		tales_view.open(tales.talk_for(id))
		return
	# Turning to someone who was just talking carries on from there.
	var remembered: String = household.follow(id)
	if remembered.is_empty(): remembered = tales_view.afterword(id)
	if not remembered.is_empty():
		status = remembered
		toast.text = remembered
		speech_bubble(rabbit, remembered)
		audio.play_cue("familiar")
		effects.bounce(rabbit)
		return
	var said := companions.speak(id)
	status = said.text if not said.text.is_empty() else familiar.name + ": “" + str(familiar.dialogue[0]) + "”"
	if not said.note.is_empty() and said.note not in state.value.wander.notes:
		state.value.wander.notes.append(said.note)
		store.save(state)
		status += "\n✎ Something new about %s, in the Grimoire." % familiar.name
	toast.text = status
	speech_bubble(rabbit, said.text)
	audio.play_cue("familiar")
	effects.bounce(rabbit)

# The familiar's line, in full, just above them. One at a time; it fades on
# its own and never blocks a tap.
func speech_bubble(rabbit: Control, text: String) -> Label:
	var room := rabbit.get_parent() as Control
	if room == null or text.is_empty(): return null
	var previous := room.get_node_or_null("SpeechBubble")
	if previous != null:
		room.remove_child(previous)
		previous.queue_free()
	var bubble := MoonUI.label(text, 16, MoonUI.IVORY)
	bubble.name = "SpeechBubble"
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.z_index = 20
	var style := MoonUI.style(Color(MoonUI.INK, 0.94), Color("e7a3c0"), 12)
	style.set_content_margin_all(10)
	bubble.add_theme_stylebox_override("normal", style)
	# As wide as the words need, up to three lines' worth on the narrowest phone.
	var written := bubble.get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 26.0
	var width := clampf(written, 120.0, maxf(120.0, minf(room.size.x - 16.0, 320.0)))
	bubble.custom_minimum_size.x = width
	bubble.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	room.add_child(bubble)
	bubble.size = Vector2(width, 0)
	bubble.reset_size()
	var above := rabbit.get_meta("rest_position", rabbit.position) as Vector2
	var tall := bubble.get_combined_minimum_size().y
	var spot := bubble_spot(room, rabbit, Vector2(width, tall))
	var x := spot.x
	var y := spot.y
	bubble.position = spot
	# A point toward whoever is speaking: with eight friends close together, a
	# box alone does not say whose words they are. Lifted clear of the faces
	# behind, the point reaches down to the speaker, unless it would cross
	# somebody else's face; then it is a short point leaning their way.
	var below := y > above.y
	var middle := above.x + rabbit.size.x * 0.5 - x
	var base := clampf(middle, 18.0, width - 18.0)
	var reach := maxf(9.0, above.y - (y + tall) + 2.0) if not below else 9.0
	if reach > 9.0:
		var start := Vector2(x + base, y + tall)
		var end := Vector2(x + base + clampf(middle - base, -24.0, 24.0), y + tall + reach)
		for face in faces_besides(room, rabbit):
			for step in 11:
				if face.grow(-2.0).has_point(start.lerp(end, step / 10.0)): reach = 9.0
	var tip := Polygon2D.new()
	tip.name = "Tail"
	tip.color = Color("e7a3c0")
	tip.polygon = PackedVector2Array([Vector2(-7, 0), Vector2(7, 0), Vector2(clampf(middle - base, -24.0, 24.0) if reach > 9.0 else 0.0, -9 if below else reach)])
	tip.position = Vector2(base, 0.0 if below else tall)
	bubble.add_child(tip)
	var fade := bubble.create_tween()
	fade.tween_interval(MoonHousehold.reading_time(text))
	fade.tween_property(bubble, "modulate:a", 0.0, 0.6)
	fade.tween_callback(bubble.queue_free)
	return bubble

# Where a bubble of this size goes: above the speaker if that hides no other
# friend's face, otherwise the nearest place that hides the least, within the
# room. Faces are the top half of each friend at rest.
static func faces_besides(room: Control, rabbit: Control) -> Array[Rect2]:
	var faces: Array[Rect2] = []
	for other in room.get_children():
		if other != rabbit and other is Control and str(other.name).begins_with("Familiar_"):
			var at := other.get_meta("rest_position", other.position) as Vector2
			faces.append(Rect2(at, Vector2(other.size.x, other.size.y * 0.5)).abs())
	return faces

static func bubble_spot(room: Control, rabbit: Control, size: Vector2) -> Vector2:
	var above := rabbit.get_meta("rest_position", rabbit.position) as Vector2
	var faces := faces_besides(room, rabbit)
	var high := 4.0
	var low := maxf(high, room.size.y - size.y - 4.0)
	var right := maxf(8.0, room.size.x - size.x - 8.0)
	var centre := above.x + rabbit.size.x * 0.5
	var first := Vector2(clampf(centre - size.x * 0.5, 8.0, right), above.y - size.y - 4.0)
	# Nothing above a high shelf: say it beneath instead.
	if first.y < high: first.y = clampf(above.y + rabbit.size.y + 4.0, high, low)
	var xs := [first.x, clampf(centre - 24.0, 8.0, right), clampf(centre + 24.0 - size.x, 8.0, right)]
	var ys := [first.y]
	for face in faces:
		var lifted := face.position.y - size.y - 4.0
		if lifted < first.y and lifted >= high: ys.append(lifted)
	var best := first
	var least := INF
	for y: float in ys:
		for x: float in xs:
			var box := Rect2(Vector2(x, y), size).abs()
			var hidden := 0.0
			for face in faces:
				hidden += box.intersection(face).get_area()
			var cost := hidden * 100.0 + absf(y - first.y) + absf(x - first.x)
			if cost < least:
				least = cost
				best = Vector2(x, y)
	return best

func dialog(title: String, footer_text: String = "Carry on", footer_action: Callable = Callable()) -> VBoxContainer:
	# The same dialog drawn again after a choice simply changes in place.
	var again: bool = is_instance_valid(overlay) and overlay.get_meta("title", "") == title
	close_overlay()
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 30
	overlay.set_meta("title", title)
	add_child(overlay)
	var veil := ColorRect.new()
	veil.color = Color(0.04, 0.03, 0.07, 1.0)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(veil)
	dialog_margin = MarginContainer.new()
	dialog_margin.name = "DialogMargin"
	dialog_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dialog_margin)
	apply_safe_area()
	var column := VBoxContainer.new()
	dialog_margin.add_child(column)
	column.add_child(MoonUI.label(title, 30, MoonUI.GOLD))
	var scroller := ScrollContainer.new()
	scroller.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroller.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroller)
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroller.add_child(inner)
	var action := footer_action if footer_action.is_valid() else close_overlay
	var footer := MoonUI.button(footer_text, action)
	footer.name = "DialogAction"
	column.add_child(footer)
	overlay.add_child(MoonMoreBelow.new(scroller, veil.color))
	if not again: effects.enter(scroller)
	return inner

# A dialog reached from another one. Its footer, and Android's Back, return
# there; opened on its own it simply closes.
func linked(title: String, back: Callable, otherwise: String = "Carry on") -> VBoxContainer:
	var box := dialog(title, "Back" if back.is_valid() else otherwise, back)
	if back.is_valid(): overlay.set_meta("back", back)
	return box

# A reward or story moment: short content sits in the middle of the screen
# instead of under the title with a tall empty gap above the footer. Long
# content still scrolls from the top. Pickers and forms stay top-aligned.
func moment(box: VBoxContainer) -> VBoxContainer:
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.set_meta("moment", true)
	# The title joins the centred group, so the moment reads as one piece
	# rather than a heading stranded at the top of an empty screen.
	var column := box.get_parent().get_parent()
	var title := column.get_child(0) as Label
	if title != null:
		column.remove_child(title)
		title.name = "MomentTitle"
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(title)
		box.move_child(title, 0)
	return box

func close_overlay() -> void:
	effects.clear()
	if is_instance_valid(overlay):
		overlay.hide()
		overlay.queue_free()
		overlay = null

# Shares a friend's favourite offering. The first time is a small story.
func share_treat(id: String) -> void:
	var result := companions.share(id)
	act(result)
	if result.ok and not str(result.note).is_empty():
		var familiar := catalog.find_entry("familiars", id)
		var box := moment(dialog(str(familiar.name), "How lovely"))
		box.name = "TreatStory"
		var art := MoonUI.image(familiar.art, Vector2(0, 220))
		box.add_child(art)
		box.add_child(MoonUI.label(str(result.text), 22))
		var story := MoonUI.label("✎ " + str(wandering.note(result.note).text), 21, MoonUI.GOLD)
		story.name = "TreatNote"
		box.add_child(story)
		box.add_child(MoonUI.label("Kept in the Grimoire, on %s's page." % familiar.name, 17, Color("bfb0cc")))
		effects.reveal(art)

func show_message(title: String, text: String) -> void:
	moment(dialog(title)).add_child(MoonUI.label(text, 22))

func show_intro() -> void:
	var box := dialog("A little island waits", "Become the Keeper", begin_tutorial)
	var logo := MoonUI.image(catalog.data.presentation.logo, Vector2(0, 140))
	logo.name = "OpeningLogo"
	box.add_child(logo)
	var island := MoonUI.image(catalog.data.presentation.splash, Vector2(0, 340))
	island.name = "OpeningIsland"
	box.add_child(island)
	box.add_child(MoonUI.label("Somewhere beyond the waking world, where forgotten things drift beneath an endless moon, a little island waits.\n\nIts lanterns have gone dark.\nIts gardens have fallen quiet.\nAnd something small is scratching at the door.\n\nPerhaps all it needs is someone to call it home.", 22))

func begin_tutorial() -> void:
	state.value.tutorial = 1
	store.save(state)
	if state.value.atelier.keeper_designs.is_empty(): show_first_keeper()
	else: finish_opening()

# A first creative choice in minute one: who keeps this island? Optional,
# and everything stays changeable in the Atelier.
func show_first_keeper() -> void:
	var box := moment(dialog("Who keeps this island?", "Decide later", decide_later))
	box.name = "FirstKeeper"
	box.add_child(MoonUI.label("Choose a first look for your Keeper. Their face, hair, name and everything else are yours to change in the Atelier, any time.", 21))
	var grid := GridContainer.new()
	grid.columns = 2
	box.add_child(grid)
	var base := atelier.keepers.default_appearance()
	for item in wardrobe.data.looks:
		if not wardrobe.available(item): continue
		var look: Dictionary = wardrobe.apply(base, item)
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(column)
		# The picture answers a tap as the name below it does.
		var picture := atelier_view.keeper_view.portrait(look, 260)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var opener := MoonUI.button("", choose_first_keeper.bind(item.id))
		opener.name = "FirstPicture_" + item.id
		opener.tooltip_text = str(item.name)
		opener.flat = true
		opener.custom_minimum_size = picture.custom_minimum_size
		opener.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		for state_name in ["normal", "hover", "pressed", "focus", "disabled"]: opener.add_theme_stylebox_override(state_name, StyleBoxEmpty.new())
		opener.add_child(picture)
		column.add_child(opener)
		var choose := MoonUI.button(str(item.name), choose_first_keeper.bind(item.id))
		choose.name = "FirstLook_" + item.id
		choose.custom_minimum_size.y = 56
		column.add_child(choose)

func choose_first_keeper(look_id: String) -> void:
	var look: Dictionary = wardrobe.apply(atelier.keepers.default_appearance(), wardrobe.look(look_id))
	var made := atelier.save_keeper("", "", "", look)
	if made.ok and not store.frames.is_empty(): atelier.hang_portrait(made.id, store.frames[0].id)
	status = "Your Keeper’s portrait hangs at home. Name them in the Atelier whenever you like." if made.ok else made.message
	finish_opening()

# The opening ends at home, not in a manual: the small wish says what is at
# the door, and each step's hint appears where it is needed. The full field
# guide stays in Settings.
func finish_opening() -> void:
	state.value.tutorial = maxi(int(state.value.tutorial), 1)
	store.save(state)
	close_overlay()
	show_page("Home")

func decide_later() -> void:
	status = "Something small is scratching at the door. Your Keeper can wait in the Atelier."
	finish_opening()

func show_tutorial() -> void:
	var box := dialog("Keeper’s field guide", "Into the wilds", finish_guide)
	box.add_child(MoonUI.label("1. Choose Leaves and Forage twice.\n\n2. Tap one sprout, then the other. Together they become Moonleaf.\n\n3. Select the Moonleaf and Store in pantry.\n\n4. Visit Craft. Brew a Clover Biscuit, then place it at the altar.\n\n5. Meet Button. Their welcome gift can buy your first decoration.\n\nHarvest any tile for Moon Dust when you need room. Nothing expires, and there is no hurry.", 22))

func finish_guide() -> void:
	state.value.tutorial = maxi(int(state.value.tutorial), 1)
	store.save(state)
	close_overlay()
	show_page("Forage")

func show_profile(id: String, back: Callable = Callable()) -> void:
	var familiar := catalog.find_entry("familiars", id)
	var found: bool = id in state.value.familiars
	if found and id in state.value.new_familiars:
		state.value.new_familiars.erase(id)
		store.save(state)
		if page == "Grimoire": show_page("Grimoire", true)
	var box := moment(linked(familiar.name if found else "A whisper in the margins", back))
	var here := show_profile.bind(id, back)
	var art := MoonUI.image(familiar.portrait, Vector2(240, 260), not found)
	box.add_child(art)
	if found:
		box.add_child(MoonUI.label(familiar.affinity + " · " + familiar.rarity + " · " + familiar.species.capitalize(), 20, MoonUI.GOLD))
		box.add_child(MoonUI.passage(familiar.description + " " + familiar.personality, 20))
		memories_view.link(box, "Sit with %s a while" % familiar.name, "ProfileCompany", company_view.sit.bind(id, here))
		var noticed: Array = wandering.data.notes.filter(func(entry: Dictionary) -> bool: return entry.familiar == id)
		var known: Array = noticed.filter(func(entry: Dictionary) -> bool: return entry.id in state.value.wander.notes)
		if not noticed.is_empty():
			box.add_child(MoonUI.label("Things you have noticed · %d of %d" % [known.size(), noticed.size()], 20, MoonUI.GOLD))
			for entry in known:
				var line := MoonUI.passage("✎ " + entry.text, 19)
				line.name = "FamiliarNote"
				box.add_child(line)
			if known.size() < noticed.size():
				box.add_child(MoonUI.label("Wander the island, and spend time with " + familiar.name + ", to learn more.", 17, Color("bfb0cc")))
		var bond := companions.profile(id)
		var loves: String = bond.favorite_label if companions.note_known(id) else "something you have not noticed yet"
		box.add_child(MoonUI.label("Loves: " + loves, 19, Color("e7a3c0")))
		var keeper := companions.companion_of(id)
		if not keeper.is_empty():
			var together := HBoxContainer.new()
			together.name = "ProfileKeeper"
			together.add_theme_constant_override("separation", 14)
			box.add_child(together)
			together.add_child(atelier_view.keeper_view.portrait(keeper.appearance, 120))
			var beside := MoonUI.label("Keeps company with " + atelier_view.keeper_view.title(keeper), 19, MoonUI.GOLD)
			beside.size_flags_vertical = Control.SIZE_EXPAND_FILL
			beside.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			together.add_child(beside)
		for tale in tales.data.tales:
			if tale.familiar != id: continue
			# A tale to hear or go on with, which else only Home and the Journal knew.
			if tales.status(tale.id) in ["available", "active"]:
				var words := "Hear %s out" % familiar.name if tales.available(tale.id) else "Go on with “%s”" % tales.tale(tale.id).name
				memories_view.link(box, words, "ProfileTaleNow_" + tale.id, tell_tale.bind(str(tale.id)))
			if tales.done(tale.id): memories_view.link(box, "Remember “%s”" % tales.tale(tale.id).name, "ProfileTale_" + tale.id, tales_view.remember.bind(str(tale.id), here))
		if wandering.open(bond.place):
			var haunt: String = wandering.location(bond.place).name
			if wandering.progress(bond.place).x > 0: memories_view.link(box, "Often found at %s" % haunt, "ProfilePlace", memories_view.album.bind(str(bond.place), here))
			else: box.add_child(MoonUI.label("Often found at: " + haunt, 19))
	box.add_child(MoonUI.label("Favourite offering: " + catalog.find_entry("recipes", familiar.offering).name, 22))
	if found:
		if int(state.value.offerings.get(familiar.offering, 0)) > 0:
			var share_button := MoonUI.button("Share %s" % MoonCatalog.one(catalog.find_entry("recipes", familiar.offering).name), share_treat.bind(id), store.writable)
			share_button.name = "ProfileShare"
			box.add_child(share_button)
		elif not companions.treat_known(id):
			box.add_child(MoonUI.label("Brew one in Craft to share with %s. There is a story in it." % familiar.name, 18, Color("e7a3c0")))
	if not found:
		var hint := "The way is open. Its favourite offering can call it home."
		if state.value.familiars.size() < int(familiar.unlock):
			hint = "Welcome %s to reveal the way." % remaining_friend_phrase(int(familiar.unlock))
		box.add_child(MoonUI.label(hint, 20))

# From a familiar's page into their tale. A part that is gathered or given is
# done from its card in the Journal.
func tell_tale(id: String) -> void:
	if tales.available(id) or str(tales.stage(id).type) in MoonTales.TALK_TYPES:
		tales_view.open(id)
		return
	close_overlay()
	journal_view.open_at(id)

func remaining_friend_phrase(required: int) -> String:
	var remaining := maxi(0, required - state.value.familiars.size())
	return "%d more %s" % [remaining, "friend" if remaining == 1 else "friends"]

func show_discovery(id: String) -> void:
	var familiar := catalog.find_entry("familiars", id)
	var box := moment(dialog("A new soul finds you"))
	var stage := Control.new()
	stage.name = "DiscoveryStage"
	stage.mouse_filter = Control.MOUSE_FILTER_PASS
	stage.custom_minimum_size.y = 320
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.clip_contents = true
	box.add_child(stage)
	var backdrop := MoonUI.image(catalog.data.presentation.discovery_environment, Vector2.ZERO)
	backdrop.name = "DiscoveryBackground"
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	stage.add_child(backdrop)
	var art := MoonUI.image(familiar.art, Vector2.ZERO)
	art.name = "DiscoveryFamiliar"
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.offset_top = 16
	art.offset_bottom = -8
	stage.add_child(art)
	box.add_child(MoonUI.label(familiar.name, 42, MoonUI.GOLD))
	box.add_child(MoonUI.label(familiar.description, 23))
	box.add_child(MoonUI.label("“" + familiar.dialogue[0] + "”", 22))
	var reward_text := MoonUI.label(status, 18, MoonUI.GOLD)
	reward_text.name = "DiscoveryReward"
	box.add_child(reward_text)
	var home_button := MoonUI.button("See %s at home" % familiar.name, func() -> void:
		close_overlay()
		show_page("Home"))
	home_button.name = "DiscoveryHome"
	box.add_child(home_button)
	effects.reveal(art)

func show_letter() -> void:
	if personalization.get("enabled", false):
		show_message("For the Keeper", str(personalization.get("letter", "")))

func show_settings() -> void:
	var box := dialog("A quieter kind of magic")
	for key in ["music", "ambience", "sfx"]:
		var sound_name: String = {"music":"Music", "ambience":"Ambience", "sfx":"Sound effects"}[key]
		var level := MoonUI.label("", 22)
		level.name = "Level_" + key
		var write := func(value: float) -> void: level.text = sound_name + (" · off" if value <= 0.0 else " · %d%%" % roundi(value * 100.0))
		write.call(float(state.value.settings[key]))
		box.add_child(level)
		var slider := HSlider.new()
		slider.name = "Volume_" + key
		slider.min_value = 0
		slider.max_value = 1
		slider.step = 0.05
		slider.value = state.value.settings[key]
		slider.custom_minimum_size.y = 72
		box.add_child(slider)
		# Heard as it moves; written once it is let go.
		slider.value_changed.connect(func(value: float) -> void:
			write.call(value)
			state.value.settings[key] = value
			audio.apply_settings(state.value.settings)
			settings_changed = true
			if key == "sfx": audio.play_cue("craft"))
		slider.drag_ended.connect(func(_moved: bool) -> void: save_settings())
	overlay.tree_exiting.connect(save_settings)
	for key in ["reduced_motion", "haptics"]:
		var toggle := CheckButton.new()
		toggle.mouse_filter = Control.MOUSE_FILTER_PASS
		toggle.text = {"reduced_motion": "Less movement", "haptics": "Gentle vibration"}[key]
		toggle.name = "Toggle_" + key
		toggle.button_pressed = state.value.settings[key]
		toggle.custom_minimum_size.y = 72
		box.add_child(toggle)
		toggle.toggled.connect(set_setting.bind(key))
		box.add_child(MoonUI.label({"reduced_motion": "Friends sit still, pages change at once, and nothing drifts or sparkles.", "haptics": "A small touch when something happens. Phones only."}[key], 16, Color("bfb0cc")))
	box.add_child(MoonUI.button("Read the field guide again", show_tutorial))
	box.add_child(MoonUI.button("Credits & a little gratitude", show_credits))
	box.add_child(MoonUI.label("Progress saves automatically after each action.\n" + ("Your save is safe." if store.writable else store.notice), 18))
	box.add_child(MoonUI.button("Start a new sanctuary…", confirm_reset))

func show_credits() -> void:
	var box := dialog("Made beneath the moon")
	box.add_child(MoonUI.label("Moonburrow\nA little world to call your own.\n\nBuilt with Godot Engine.\nType: Cormorant Garamond & Nunito Sans.\nMusic: Moonlit Refuge.\nOriginal music and sound.\n\nMay your lantern always find a friend.", 22))
	box.add_child(MoonUI.button("Licenses", show_licenses))

func show_licenses() -> void:
	var box := dialog("Credits & licenses")
	for path in ["res://THIRD_PARTY_NOTICES.txt", "res://assets/licenses/GODOT-LICENSE.txt", "res://assets/fonts/cormorantgaramond-OFL.txt", "res://assets/fonts/nunitosans-OFL.txt", "res://assets/licenses/GODOT-COPYRIGHT.txt"]:
		box.add_child(MoonUI.label(FileAccess.get_file_as_string(path), 16))

var settings_changed := false

func save_settings() -> void:
	if not settings_changed: return
	settings_changed = false
	store.save(state)

func set_setting(value: Variant, key: String) -> void:
	state.value.settings[key] = value
	audio.apply_settings(state.value.settings)
	settings_changed = false
	store.save(state)
	if key == "haptics" and value: feel("discovery")
	if key == "reduced_motion":
		show_page(page, true)

func confirm_reset() -> void:
	var box := dialog("Start again?")
	box.add_child(MoonUI.label("This will clear your sanctuary, collection, pantry and Moon Dust. A copy of your current save will be kept on this device.", 23))
	box.add_child(MoonUI.button("Keep my sanctuary", close_overlay))
	box.add_child(MoonUI.button("Clear progress and start again", reset_game, store.writable))

func reset_game() -> void:
	if not store.writable:
		return
	store.preserve_file(store.base_path)
	state.value = MoonState.new().value
	store.save(state)
	selected = -1
	pending_placement = ""
	# Nothing half-done in the old sanctuary carries on in the new one.
	opened_recipe = ""
	seating = {}
	tales_view.tellings.clear()
	journal_ready_seen = journal.ready_count()
	tales_ready_seen = tales_view.ready_count()
	status = "A new beginning, beneath the same moon."
	close_overlay()
	show_page("Home")
	show_intro()

func show_exit() -> void:
	var box := dialog("Rest beneath the moon")
	box.add_child(MoonUI.label("Your little world will be here whenever you return.", 23))
	box.add_child(MoonUI.button("Save and close", exit_game))

func exit_game() -> void:
	if exiting:
		return
	exiting = true
	atelier_view.flush()
	store.save(state)
	audio.stop_all()
	# Release mixer playback before engine resource teardown.
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()
