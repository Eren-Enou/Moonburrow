extends SceneTree

# Native contact sheets of existing imported artwork; no image editing or
# approval changes. Usage: --script tools/create_art_review.gd -- familiars 0
func _initialize() -> void:
	call_deferred("render_sheet")

func label_at(parent: Control, text: String, position: Vector2, width: float, font_size: int, color: Color = MoonUI.IVORY) -> void:
	var label := MoonUI.label(text,font_size,color)
	label.position = position
	label.size.x = width
	parent.add_child(label)

func art_at(parent: Control, path: String, position: Vector2, dimensions: Vector2) -> void:
	var art := MoonUI.image(path,dimensions)
	art.position = position
	art.size = dimensions
	parent.add_child(art)

func render_sheet() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Art review sheets require a renderer")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var section: String = args[0] if not args.is_empty() else "familiars"
	var start: int = int(args[1]) if args.size() > 1 else 0
	var catalog := MoonCatalog.new()
	if section not in ["familiars","ingredients","recipes","decorations"] or start < 0 or start >= catalog.section(section).size():
		printerr("Choose an existing art section and valid starting index")
		quit(1)
		return
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1340,1020)
	var canvas := Control.new()
	canvas.theme = MoonUI.theme()
	root.add_child(canvas)
	var background := ColorRect.new()
	background.color = MoonUI.INK
	background.size = root.size
	canvas.add_child(background)
	var title: String = {"familiars":"The eight familiars","ingredients":"Foraged ingredients","recipes":"Magical offerings","decorations":"Sanctuary treasures"}[section]
	label_at(canvas,"Moonburrow · "+title,Vector2(20,10),1300,32,MoonUI.GOLD)
	label_at(canvas,"Current imported designs · large view and literal 64px reference · device readability remains separate",Vector2(20,50),1300,18)
	var displayed: Array[String] = []
	for index in range(start,mini(start+8,catalog.section(section).size())):
		var entry: Dictionary = catalog.section(section)[index]
		var cell := Panel.new()
		cell.position = Vector2(16+((index-start)%4)*331,86+((index-start)/4)*450)
		cell.size = Vector2(315,430)
		cell.add_theme_stylebox_override("panel",MoonUI.style(MoonUI.PLUM,Color("56465f")))
		canvas.add_child(cell)
		label_at(cell,entry.name,Vector2(16,10),283,28,MoonUI.GOLD)
		var subtitle := ""
		match section:
			"familiars": subtitle = str(entry.affinity)+" · "+str(entry.rarity)
			"ingredients": subtitle = str(entry.family).capitalize()+" · Tier "+str(entry.tier)
			"recipes": subtitle = str(entry.category).capitalize()
			"decorations": subtitle = str(entry.collection)+" · "+str(entry.category)
		label_at(cell,subtitle,Vector2(16,48),283,18)
		art_at(cell,entry.art,Vector2(29.5,80),Vector2(256,256))
		art_at(cell,entry.art,Vector2(16,350),Vector2(64,64))
		label_at(cell,"64px reference",Vector2(96,370),203,18)
		displayed.append(entry.id)
	label_at(canvas,"Design review only · no player save or gameplay state used",Vector2(20,988),1300,18,Color("bfb0cc"))
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var capture := root.get_texture().get_image()
	if capture.get_size() != Vector2i(1340,1020):
		printerr("Review capture did not match the requested native pixel dimensions")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute("res://test-results")
	FileAccess.open("res://test-results/.gdignore",FileAccess.WRITE).close()
	var output := "res://test-results/Art-review-%s-%d.png" % [section,start]
	var result := capture.save_png(output)
	print("ART REVIEW SHEET: ",output,"; ",displayed,"; save error ",result)
	canvas.queue_free()
	await process_frame
	quit(0 if result == OK else 1)
