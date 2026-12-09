extends SceneTree

var app: Control
var checks := 0
var failures := 0
var views := 0
var unlock_card_views := 0
var capture_base := "res://test-results"

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ",message)

func settle() -> void:
	for frame in 5: await process_frame

func controls(node: Node, type_name: String) -> Array[Control]:
	var found: Array[Control] = []
	if node.is_class(type_name): found.append(node as Control)
	for child in node.get_children(): found.append_array(controls(child,type_name))
	return found

func texts(node: Node) -> String:
	var parts := PackedStringArray()
	for label in controls(node,"Label"): parts.append(label.text)
	return "\n".join(parts)

func run() -> void:
	app = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-grimoire.json"
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(app.save_path+suffix)
	root.add_child(app)
	await process_frame
	app.close_overlay()
	if not FileAccess.file_exists("res://tests/test_runner.gd"):
		capture_base = "user://test-grimoire-captures"
	DirAccess.make_dir_recursive_absolute(capture_base)
	FileAccess.open(capture_base.path_join(".gdignore"),FileAccess.WRITE).close()
	for dimensions in [Vector2i(540,960),Vector2i(360,640),Vector2i(432,960),Vector2i(600,800)]:
		root.size = dimensions
		for discovered in [false,true]:
			app.state.value = MoonState.new().value
			app.state.value.tutorial = 6
			app.state.value.settings.reduced_motion = true
			app.state.value.settings.music = 0.0
			app.state.value.settings.ambience = 0.0
			app.state.value.settings.sfx = 0.0
			app.audio.apply_settings(app.state.value.settings)
			if discovered:
				for familiar in app.catalog.section("familiars"):
					app.state.value.familiars.append(familiar.id)
					app.state.value.new_familiars.append(familiar.id)
			app.show_page("Grimoire")
			await settle()
			check(("8 of 8 friends · 100%" if discovered else "0 of 8 friends · 0%") in texts(app.content),"collection count and percentage are accurate")
			for portrait in controls(app.content,"TextureRect"):
				check(portrait.material == null if discovered else portrait.material is ShaderMaterial,"journal thumbnails follow discovered/mystery presentation")
			for index in app.catalog.section("familiars").size():
				var familiar: Dictionary = app.catalog.section("familiars")[index]
				var page_buttons: Array[Control] = []
				for button in controls(app.content,"Button"):
					if button.text == ("Read their page" if discovered else "A whisper in the margins"): page_buttons.append(button)
				check(page_buttons.size() == 8,"every familiar has a journal page action")
				app.scroll.ensure_control_visible(page_buttons[index])
				await settle()
				var before: Dictionary = app.state.value.duplicate(true)
				page_buttons[index].pressed.emit()
				await settle()
				check(is_instance_valid(app.overlay),"actual journal button opens profile")
				var shown := texts(app.overlay)
				var pictures := controls(app.overlay,"TextureRect")
				check(pictures.size() == 1 and pictures[0].texture == load(familiar.portrait),"profile uses matching imported portrait")
				if discovered:
					check(familiar.name in shown and familiar.affinity in shown and familiar.rarity in shown and familiar.description in shown and familiar.personality in shown,"found profile contains correct identity, lore and personality")
					check(pictures[0].material == null,"found profile reveals unfiltered artwork")
					before.new_familiars.erase(familiar.id)
					check(app.state.value == before,"opening a page only clears its own NEW marker")
					check(app.store.load_state().value == JSON.parse_string(JSON.stringify(before)),"NEW marker acknowledgement persists with all progress intact")
				else:
					check(familiar.name not in shown and familiar.description not in shown and familiar.personality not in shown,"undiscovered page preserves mysterious identity/lore")
					check(pictures[0].material is ShaderMaterial,"undiscovered profile uses its outline mask")
					check(app.state.value == before,"reading an unknown page never discovers or changes progress")
					if int(familiar.unlock) == 0:
						check("The way is open" in shown and "Welcome 0" not in shown,"first unknown familiar does not ask for an already-met zero threshold")
					elif int(familiar.unlock) == 1:
						check("Welcome 1 more friend to reveal the way." in shown,"one remaining discovery uses singular wording")
				var recipe: Dictionary = app.catalog.find_entry("recipes",familiar.offering)
				check("Favourite offering: "+str(recipe.name) in shown,"every profile includes its useful offering hint")
				var footer := app.overlay.find_child("DialogAction",true,false) as Button
				check(footer != null and app.get_global_rect().encloses(footer.get_global_rect()),"pinned profile close action stays on screen")
				var scroller := pictures[0].get_parent().get_parent() as ScrollContainer
				for label in controls(pictures[0].get_parent(),"Label"):
					scroller.ensure_control_visible(label)
					await process_frame
					check(scroller.get_global_rect().grow(1).encloses(label.get_global_rect()),"profile text can be read without clipping")
				check(app.get_global_rect().encloses(footer.get_global_rect()),"scrolling lore leaves close action reachable")
				scroller.scroll_vertical = 0
				await settle()
				if DisplayServer.get_name() != "headless":
					await RenderingServer.frame_post_draw
					var capture := root.get_texture().get_image()
					check(capture.get_size() == dimensions,"profile capture fills actual window")
					if not discovered: check_silhouette(capture,pictures[0] as TextureRect)
					capture.save_png(capture_base.path_join("Grimoire-%s-%s-%dx%d.png" % [familiar.id,"found" if discovered else "unknown",dimensions.x,dimensions.y]))
				views += 1
				footer.pressed.emit()
				await settle()
				check(not is_instance_valid(app.overlay),"profile closes through its real action")
			if discovered:
				check("NEW" not in texts(app.content),"all read profiles clear their NEW journal indicators")
		await review_partial_unlocks(dimensions)
	print("GRIMOIRE REVIEW: %d checks; %d failures; %d found/unknown profile views and %d lock-card views across four sizes" % [checks,failures,views,unlock_card_views])
	app.audio.stop_all()
	await create_timer(0.12).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)

func review_partial_unlocks(dimensions: Vector2i) -> void:
	app.state.value = MoonState.new().value
	app.state.value.familiars = ["button"]
	app.state.value.tutorial = 6
	app.state.value.settings.reduced_motion = true
	for channel in ["music", "ambience", "sfx"]: app.state.value.settings[channel] = 0.0
	app.audio.apply_settings(app.state.value.settings)
	app.show_page("Grimoire")
	await settle()
	var before: Dictionary = app.state.value.duplicate(true)
	for sample in [{"id":"morel", "hint":"The way is open. Its favourite offering can call it home."}, {"id":"hex", "hint":"Welcome 1 more friend to reveal the way."}]:
		app.show_profile(sample.id)
		await settle()
		var shown := texts(app.overlay)
		check(sample.hint in shown,"partial roster profile gives the actual remaining prerequisite")
		if sample.id == "morel": check("Welcome" not in shown,"met prerequisite does not ask for another discovery")
		check(app.catalog.find_entry("familiars",sample.id).name not in shown,"meeting a threshold does not reveal undiscovered identity")
		var pictures := controls(app.overlay,"TextureRect")
		check(pictures.size() == 1 and pictures[0].material is ShaderMaterial,"partial-roster unknown profile retains its silhouette")
		check(app.state.value == before,"unlock guidance never grants or changes saved progress")
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(capture_base.path_join("Grimoire-partial-%s-%dx%d.png" % [sample.id,dimensions.x,dimensions.y]))
		views += 1
		app.overlay.find_child("DialogAction",true,false).pressed.emit()
		await settle()
	app.show_page("Craft")
	await settle()
	for sample in [{"id":"midnight_macaron", "hint":"Welcome 1 more friend to unseal this recipe."}, {"id":"eclipse_charm", "hint":"Welcome 6 more friends to unseal this recipe."}]:
		var card: Node = app.content.find_child("Recipe_"+sample.id,true,false)
		check(card != null,"expected locked recipe card exists for the partial roster")
		if card != null: check(sample.hint in texts(card),"recipe uses remaining count and matching singular/plural")
	check(app.state.value == before,"locked-recipe guidance is read-only")
	var first_locked: Control = app.content.find_child("Recipe_midnight_macaron",true,false)
	if first_locked != null: app.scroll.ensure_control_visible(first_locked)
	await settle()
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(capture_base.path_join("Craft-unlock-count-%dx%d.png" % [dimensions.x,dimensions.y]))
	unlock_card_views += 1

func check_silhouette(capture: Image, portrait: TextureRect) -> void:
	var source := portrait.texture.get_image()
	var drawn := portrait.texture.get_size()*minf(portrait.size.x/portrait.texture.get_width(),portrait.size.y/portrait.texture.get_height())
	var origin := portrait.global_position+(portrait.size-drawn)*0.5
	var minimum := Color.WHITE
	var maximum := Color.BLACK
	var samples := 0
	for y in range(8,source.get_height()-8,8):
		for x in range(8,source.get_width()-8,8):
			# Use >=99% opaque interior samples, with a wide filter margin,
			# so the check measures facial/fur color removal, not antialiasing.
			# Imported painted interiors vary by 1-2 alpha codes; requiring
			# all five probes to equal 255 would leave no valid neighborhoods.
			var opaque := true
			for offset in [Vector2i.ZERO,Vector2i(-4,0),Vector2i(4,0),Vector2i(0,-4),Vector2i(0,4)]:
				if source.get_pixelv(Vector2i(x,y)+offset).a < 0.99: opaque = false
			if not opaque: continue
			var point := root.get_stretch_transform()*(origin+Vector2(x+0.5,y+0.5)/Vector2(source.get_size())*drawn)
			var pixel := capture.get_pixelv(Vector2i(point))
			minimum = Color(minf(minimum.r,pixel.r),minf(minimum.g,pixel.g),minf(minimum.b,pixel.b))
			maximum = Color(maxf(maximum.r,pixel.r),maxf(maximum.g,pixel.g),maxf(maximum.b,pixel.b))
			samples += 1
	check(samples > 20,"silhouette has enough real opaque interior samples")
	check(maximum.r-minimum.r < 0.012 and maximum.g-minimum.g < 0.012 and maximum.b-minimum.b < 0.012,"unknown portrait interior is a single flat color, not dimmed facial artwork")
	check(minimum.r > 0.2 and minimum.b > 0.2,"silhouette remains visible against the mystery-page backing")
