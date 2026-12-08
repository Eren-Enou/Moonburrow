extends SceneTree

var checks := 0
var failures := 0
var registry := MoonKeeperCatalog.new()

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var errors := registry.validate()
	check(errors.is_empty(), "Portrait content/frames/anchors/layers resolve: " + str(errors))
	var resources: Dictionary = {}
	var rgba_bytes := 0
	for section in ["bases", "parts"]:
		for entry in registry.data[section]:
			for contribution in entry.layers:
				if resources.has(contribution.art): continue
				resources[contribution.art] = true
				var texture := load(contribution.art) as Texture2D
				check(texture != null and texture.get_width() > 0 and texture.get_height() > 0 and maxi(texture.get_width(), texture.get_height()) <= 512, "Actual imported portrait resource/cap: " + contribution.art)
				if texture: rgba_bytes += texture.get_width() * texture.get_height() * 4
	print("KEEPER TEXTURES: %d unique layers; %.1f MiB estimated RGBA if all loaded (not measured GPU/PSS)" % [resources.size(), rgba_bytes / 1048576.0])
	for look in registry.data.review_looks:
		check(registry.valid_appearance(look.appearance, [], true), "Review layers compose: " + look.name)
	var appearance := registry.default_appearance()
	check(registry.valid_appearance(appearance, []), "Generous free Keeper appearance")
	appearance.parts.necklace = "keeper_keepsake"
	check(not registry.valid_appearance(appearance, []) and registry.valid_appearance(appearance, [], true), "Locked cosmetic preview is not ownership")
	check(registry.valid_appearance(appearance, ["moon_pendant"]), "Profile-specific art maps to shared existing entitlement")
	for bad in [null, [], [1, 1, 1, 0], [true, 0, 0, 1], [NAN, 1, 1, 1], [1.1, 0, 0, 1]]:
		appearance = registry.default_appearance()
		appearance.colors.skin = bad
		check(not registry.valid_appearance(appearance, []), "Malformed skin RGBA rejected")
	appearance = registry.default_appearance()
	appearance.parts.eyes = "rear_waves"
	check(not registry.valid_appearance(appearance, []), "Different slot cannot masquerade as facial feature")
	appearance = registry.default_appearance()
	appearance.parts.erase("clothing")
	check(not registry.valid_appearance(appearance, []), "Required portrait layer cannot disappear silently")
	appearance = registry.default_appearance()
	appearance.colors["unexpected"] = [1, 1, 1, 1]
	check(not registry.valid_appearance(appearance, []), "Unknown color channel rejected")
	for id in ["rear_waves", "rear_crop", "rear_curls", "rear_bob"]:
		appearance = registry.default_appearance()
		appearance.parts.rear_hair = id
		check(registry.valid_appearance(appearance, []), "Rear style independent of front/fringe: " + id)
	var first := MoonKeeperPortrait.new()
	var second := MoonKeeperPortrait.new()
	root.add_child(first)
	root.add_child(second)
	first.size = Vector2(256, 320)
	second.size = first.size
	appearance = registry.default_appearance()
	first.set_appearance(appearance)
	second.set_appearance(appearance)
	check(first.canvas.get_child_count() > 15, "Real independent layers instantiated")
	check(first.canvas.size == Vector2(256, 320), "Portrait frame scales without animal pivot assumptions")
	for i in first.canvas.get_child_count():
		var a: TextureRect = first.canvas.get_child(i)
		var b: TextureRect = second.canvas.get_child(i)
		check(a.texture == b.texture, "Source texture shared: " + str(i))
		check(maxi(a.texture.get_width(), a.texture.get_height()) <= 512, "Imported layer obeys 512px mobile cap: " + str(i))
		check(a.material == null if a.get_meta("color_channel") == "" else a.material != b.material, "Colored materials private, fixed ink untouched: " + str(i))
	appearance.colors.hair_primary = registry.data.palettes.teal.duplicate()
	check(first.appearance.colors.hair_primary != appearance.colors.hair_primary, "Renderer never aliases mutable source recipe")
	for channel in ["eye_left", "eye_right", "hair_primary", "skin", "cloth_primary"]:
		var found := false
		for child in first.canvas.get_children():
			if child.get_meta("color_channel") == channel: found = true
		check(found, "Independent color channel is actually rendered: " + channel)
	first.queue_free()
	second.queue_free()
	await process_frame
	await process_frame
	if "--render" in OS.get_cmdline_user_args(): await render_contact_sheet()
	print("KEEPER PORTRAIT: %d checks; %d failures; pilot only, no saved Keeper or human art approval" % [checks, failures])
	quit(1 if failures else 0)

func render_contact_sheet() -> void:
	var output := "res://.tools/keeper-pilot-review"
	DirAccess.make_dir_recursive_absolute(output)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1200, 1240)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var background := ColorRect.new()
	background.color = MoonUI.INK
	background.size = Vector2(1200, 1240)
	viewport.add_child(background)
	var title := MoonUI.label("Keeper portraits · coordinated vector pilot v1", 32, MoonUI.GOLD)
	title.position = Vector2(30, 18)
	title.size = Vector2(1140, 60)
	viewport.add_child(title)
	for i in registry.data.review_looks.size():
		var look: Dictionary = registry.data.review_looks[i]
		var portrait := MoonKeeperPortrait.new()
		portrait.position = Vector2(30 + (i % 3) * 390, 100 + (i / 3) * 535)
		portrait.size = Vector2(360, 450)
		viewport.add_child(portrait)
		portrait.set_appearance(look.appearance)
		var label := MoonUI.label(look.name, 22, MoonUI.IVORY)
		label.position = portrait.position + Vector2(0, 458)
		label.size = Vector2(360, 44)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		viewport.add_child(label)
	var provenance := MoonUI.label("Original AI-assisted SVG source · no personal/reference imagery · not release-approved", 17, Color("c7b8d2"))
	provenance.position = Vector2(30, 1190)
	provenance.size = Vector2(1140, 45)
	viewport.add_child(provenance)
	await process_frame
	await RenderingServer.frame_post_draw
	check(viewport.get_texture().get_image().save_png(output + "/contact-sheet-v1.png") == OK, "Contact sheet exported from actual layered renderer")
	viewport.queue_free()
	await process_frame
	await render_supporting_views(output)

func render_supporting_views(output: String) -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(900, 680)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var background := ColorRect.new()
	background.color = MoonUI.INK
	background.size = Vector2(900, 680)
	viewport.add_child(background)
	var heading := MoonUI.label("Full-frame layers · one recipe, independent channels", 24, MoonUI.GOLD)
	heading.position = Vector2(20, 10)
	heading.size = Vector2(860, 40)
	viewport.add_child(heading)
	for i in 6:
		var portrait := MoonKeeperPortrait.new()
		portrait.position = Vector2(20 + (i % 3) * 295, 65 + (i / 3) * 295)
		portrait.size = Vector2(205, 256)
		viewport.add_child(portrait)
		portrait.set_appearance(registry.data.review_looks[0].appearance)
		for image in portrait.canvas.get_children():
			var order: float = image.get_meta("layer_order")
			image.visible = i == 5 or (i == 0 and order >= 20 and order < 60 and not (order >= 30 and order < 40)) or (i == 1 and order >= 10 and order < 20) or (i == 2 and order >= 100 and order < 120) or (i == 3 and order >= 30 and order < 40) or (i == 4 and order >= 70 and order < 100)
		var caption := MoonUI.label(["Skin / anatomy", "Rear hair", "Front / fringe", "Clothing", "Facial features", "Assembled"][i], 15)
		caption.position = portrait.position + Vector2(0, 258)
		caption.size = Vector2(270, 28)
		viewport.add_child(caption)
	await process_frame
	await RenderingServer.frame_post_draw
	check(viewport.get_texture().get_image().save_png(output + "/layer-breakdown-v1.png") == OK, "Aligned layer study exported")
	viewport.queue_free()
	await process_frame
	viewport = SubViewport.new()
	viewport.size = Vector2i(850, 650)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	background = ColorRect.new()
	background.color = MoonUI.INK
	background.size = Vector2(850, 650)
	viewport.add_child(background)
	var room := MoonUI.image("res://assets/environments/burrow-painted-v2.png", Vector2.ZERO)
	room.position = Vector2(15, 15)
	room.size = Vector2(540, 600)
	viewport.add_child(room)
	var frame := PanelContainer.new()
	frame.position = Vector2(427, 310)
	frame.size = Vector2(88, 118)
	frame.add_theme_stylebox_override("panel", MoonUI.style(Color("302735"), MoonUI.GOLD, 3))
	viewport.add_child(frame)
	var framed := MoonKeeperPortrait.new()
	framed.custom_minimum_size = Vector2(60, 94)
	frame.add_child(framed)
	framed.set_appearance(registry.data.review_looks[0].appearance)
	var upright := MoonKeeperPortrait.new()
	upright.position = Vector2(580, 50)
	upright.size = Vector2(245, 306)
	viewport.add_child(upright)
	upright.set_appearance(registry.data.review_looks[0].appearance)
	var note := MoonUI.label("Framed room study\nIllustrative placement; room integration is not implemented.", 15)
	note.position = Vector2(580, 375)
	note.size = Vector2(245, 200)
	viewport.add_child(note)
	await process_frame
	await RenderingServer.frame_post_draw
	check(viewport.get_texture().get_image().save_png(output + "/room-study-v1.png") == OK, "Illustrative framed-room comparison exported")
	viewport.queue_free()
	await process_frame
	viewport = SubViewport.new()
	viewport.size = Vector2i(888, 210)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	background = ColorRect.new()
	background.color = MoonUI.INK
	background.size = Vector2(888, 210)
	viewport.add_child(background)
	for i in registry.data.review_looks.size():
		var thumbnail := MoonKeeperPortrait.new()
		thumbnail.position = Vector2(10 + i * 148, 10)
		thumbnail.size = Vector2(128, 160)
		viewport.add_child(thumbnail)
		thumbnail.set_appearance(registry.data.review_looks[i].appearance)
		var caption := MoonUI.label("128 × 160", 12)
		caption.position = thumbnail.position + Vector2(0, 165)
		caption.size = Vector2(140, 25)
		viewport.add_child(caption)
	await process_frame
	await RenderingServer.frame_post_draw
	check(viewport.get_texture().get_image().save_png(output + "/thumbnail-study-v1.png") == OK, "Literal 128x160 preview study exported")
	viewport.queue_free()
	await process_frame
