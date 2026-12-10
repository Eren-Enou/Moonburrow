extends SceneTree

# Command line for tools/authoring/layer_kit.gd; run through tools/layer_kit.py.

const LayerKit := preload("res://tools/authoring/layer_kit.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	match args[0]:
		"new": new_kit(args[1], args[2])
		"scene": check(LayerKit.of_scene(args[1]), "", args[2])
		"check": check(JSON.parse_string(FileAccess.get_file_as_string(args[2])), args[1], args[3])

func new_kit(scene_id: String, path: String) -> void:
	var kit := LayerKit.to_paint(scene_id)
	if kit.is_empty() or FileAccess.file_exists(path):
		printerr("There is no scene called %s." % scene_id if kit.is_empty() else "%s is already there; it is left alone." % path)
		quit(2)
		return
	put(path, JSON.stringify(kit, "  ", false) + "\n")
	print("Written: %s (%d pictures to paint)" % [path, kit.layers.size()])
	quit()

func check(kit: Variant, folder: String, out: String) -> void:
	var desk := LayerKit.new()
	var good := desk.run(kit, folder)
	for row in [["MEND", desk.errors], ["LOOK", desk.warnings], ["note", desk.notes]]:
		for text in row[1]: print(row[0], "  ", text)
	print(desk.verdict())
	if not desk.layers.is_empty(): write_pages(desk, out)
	quit(0 if good else 1)

func write_pages(desk: RefCounted, out: String) -> void:
	for layer in desk.layers:
		layer.page = "layer-%s.png" % layer.entry.file.get_file().get_basename()
		layer.image.save_png(out.path_join(layer.page))
	var pictures: Array = []
	if desk.complete():
		var combos: Array = desk.combinations()
		for index in combos.size():
			var name := "combination-%02d.png" % (index + 1)
			desk.picture(combos[index], 480).save_png(out.path_join(name))
			pictures.append([name, desk.label(combos[index])])
	var rows: Array = desk.layers.map(func(layer: Dictionary) -> Dictionary: return {"file": layer.entry.file, "group": layer.entry.group, "option": layer.entry.get("option", ""), "order": int(layer.entry.order), "status": layer.status, "sha256": layer.sha256, "covers": snappedf(layer.seen, 0.001), "box": [layer.box.position.x, layer.box.position.y, layer.box.size.x, layer.box.size.y]})
	put(out.path_join("report.json"), JSON.stringify({"kit": desk.kit.get("kit", ""), "verdict": desk.verdict(), "canvas": [desk.canvas.x, desk.canvas.y], "mend": desk.errors, "look": desk.warnings, "notes": desk.notes, "missing": desk.missing, "combinations": pictures.size(), "layers": rows}, "  ", false))
	put(out.path_join("index.html"), page(desk, pictures))
	print("%d combinations. The page: %s" % [pictures.size(), out.path_join("index.html")])

func put(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

# A page for the artist: findings, a table to lay, the sizes phones show,
# every layer with its name, and every combination. Works from the disk.
func page(desk: RefCounted, pictures: Array) -> String:
	var title := str(desk.kit.get("kit", "Layers")).replace("_", " ").xml_escape()
	var html := PackedStringArray()
	html.append("<!doctype html><meta charset=utf-8><meta name=viewport content='width=device-width'><title>%s</title><style>%s</style>" % [title, STYLE])
	html.append("<h1>%s</h1><p class=verdict>%s</p><p>Frame %d × %d. <b>Mend</b> must be fixed. <b>Look</b> and <b>note</b> are for a person to judge.</p><ul>" % [title, desk.verdict(), desk.canvas.x, desk.canvas.y])
	for row in [["mend", desk.errors], ["look", desk.warnings], ["note", desk.notes]]:
		for text in row[1]: html.append("<li class=%s><b>%s</b> %s</li>" % [row[0], row[0], str(text).xml_escape()])
	html.append("</ul>")
	if not pictures.is_empty():
		html.append("<h2>Try it</h2><div id=choices>")
		var start: Dictionary = desk.defaults()
		for group in desk.groups():
			html.append("<fieldset><legend>%s</legend>" % group)
			for option in desk.options(group): html.append("<label><input type=radio name=%s value=%s%s> %s</label>" % [group, option, " checked" if start[group] == option else "", option.replace("_", " ")])
			html.append("</fieldset>")
		html.append("</div><label><input type=checkbox id=edges> Show the frame and its safe 90%</label>")
		var stack := "".join(desk.in_order(desk.layers).map(func(layer: Dictionary) -> String: return "<img alt='' data-g='%s' data-o='%s' src='%s'>" % [layer.entry.group, layer.entry.get("option", ""), layer.page]))
		for phone in desk.PHONES: html.append("<figure><div class=stack style='width:calc(%dpx / var(--dots));aspect-ratio:%d/%d'>%s</div><figcaption>%s: %d pixels wide</figcaption></figure>" % [phone[1], desk.canvas.x, desk.canvas.y, stack, phone[0], phone[1]])
	html.append("<h2>Each layer</h2><div class=grid>")
	for layer in desk.layers:
		html.append("<figure><div class=pair><img alt='' class=board src='%s'><img alt='' class=night src='%s'></div><figcaption><b>%s</b><br>%s, order %d · %s<br>covers %d%% of the frame<br><small>%s</small></figcaption></figure>" % [layer.page, layer.page, layer.entry.file.get_file(), layer.entry.group, int(layer.entry.order), layer.status, roundi(layer.seen * 100), layer.sha256])
	html.append("</div>")
	if not pictures.is_empty():
		html.append("<h2>Every combination</h2><div class=grid>")
		for entry in pictures: html.append("<figure><img alt='' src='%s'><figcaption>%s</figcaption></figure>" % entry)
		html.append("</div><script>%s</script>" % SCRIPT)
	return "\n".join(html)

const STYLE := "body{--dots:1;background:#201c2c;color:#e9dfd0;font:16px/1.5 system-ui;margin:2em auto;max-width:1180px;padding:0 1em}h1,h2,legend{color:#d6ba85}.verdict{font-size:1.3em}li{margin:.3em 0}li b{display:inline-block;min-width:3em}.mend b{color:#ff9d8a}.look b{color:#f0cf7a}.note b{color:#a9a0c0}figure{margin:1em 0}figcaption{color:#bfb0cc}small{word-break:break-all;opacity:.6}fieldset{border:1px solid #56465f;border-radius:10px;margin:.5em 0}label{margin-right:1.2em}.stack{position:relative;background:#0a0812}.stack img{position:absolute;inset:0;width:100%;height:100%}.stack img[hidden]{display:none}.stack.edges{outline:1px solid #ff9d8a}.stack.edges:after{content:'';position:absolute;inset:5%;outline:1px dashed #f0cf7a}.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(340px,1fr));gap:1em}.grid img{width:100%;display:block}.pair{display:grid;grid-template-columns:1fr 1fr;gap:4px}.board{background:repeating-conic-gradient(#8a8a94 0 25%,#b4b4bc 0 50%) 0 0/18px 18px}.night{background:#0a0812}"
const SCRIPT := "document.body.style.setProperty('--dots',devicePixelRatio);const show=()=>document.querySelectorAll('.stack img').forEach(i=>{const g=i.dataset.g,c=document.querySelector(`input[name=\"${g}\"]:checked`);i.hidden=g!=='base'&&(!c||c.value!==i.dataset.o)});document.querySelectorAll('#choices input').forEach(i=>i.onchange=show);document.getElementById('edges').onchange=e=>document.querySelectorAll('.stack').forEach(s=>s.classList.toggle('edges',e.target.checked));show()"
