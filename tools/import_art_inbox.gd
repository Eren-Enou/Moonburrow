extends SceneTree
# Imports the 2026-12-09 art inbox delivery (see ASSET_MANIFEST.md,
# "Wanderings paintings"): places are copied byte-for-byte; finds become
# 512x512 icons. Their background-removal fringe (a red/yellow halo in
# semi-transparent edge pixels) is recoloured from the nearest solid pixel
# over five passes, and haze below 6% alpha is cleared. No other change.
#   godot --headless --path . --script tools/import_art_inbox.gd -- INBOX_DIR
var INBOX := ""
var ROOT := ProjectSettings.globalize_path("res://assets/")
const PLACES := {"Moonlit Marsh Doorway.png": "environments/moonwater-painted-v1.png",
	"Moonlit Root Tunnel and Moss Loom.png": "environments/mosswild-painted-v1.png",
	"Moonburrow’s Cometlit Ocean Lookout.png": "environments/starfall-painted-v1.png"}
const FINDS := {"Mossy Antique Lantern in Twisted Roots.png": "meadow_story",
	"Mossy Runic Tablet with Pawprint Rows.png": "ruins_story",
	"Mossy Spiral Path in Enchanted Forest.png": "moss_story",
	"Moonlit Pond of Lasting Memories.png": "water_story",
	"Mossy Rune Page with Glowing Star.png": "star_story",
	"Cozy Moonlit Hobbit Burrow.png": "meadow_arrow",
	"Mossy Moonlit Candle Shrine.png": "ruins_candles_lit",
	"Moonlit Frog Chorus in the Enchanted Forest.png": "moss_choir"}

func _initialize() -> void:
	INBOX = OS.get_cmdline_user_args()[0].trim_suffix("/") + "/"
	DirAccess.make_dir_recursive_absolute(ROOT + "discoveries")
	for source in PLACES:
		DirAccess.copy_absolute(INBOX + source, ROOT + PLACES[source])
		print("place ", PLACES[source])
	for source in FINDS:
		var image := Image.load_from_file(INBOX + source)
		image.convert(Image.FORMAT_RGBA8)
		image.premultiply_alpha()
		image.resize(512, 512, Image.INTERPOLATE_LANCZOS)
		var size := 512
		var colour := PackedColorArray(); colour.resize(size * size)
		var alpha := PackedFloat32Array(); alpha.resize(size * size)
		var solid := PackedByteArray(); solid.resize(size * size)
		for y in size:
			for x in size:
				var c := image.get_pixel(x, y)
				var a := clampf(c.a, 0.0, 1.0)
				var i := y * size + x
				alpha[i] = a
				colour[i] = Color(c.r / a, c.g / a, c.b / a) if a > 0.001 else Color.BLACK
				solid[i] = 1 if a >= 0.92 else 0
		var fringe := 0
		for pass_index in 5:
			var next := solid.duplicate()
			for y in size:
				for x in size:
					var i := y * size + x
					if solid[i] or alpha[i] < 0.04: continue
					var sum := Color(0, 0, 0); var n := 0
					for dy in [-1, 0, 1]:
						for dx in [-1, 0, 1]:
							var xx: int = x + dx; var yy: int = y + dy
							if xx < 0 or yy < 0 or xx >= size or yy >= size: continue
							var j := yy * size + xx
							if solid[j]: sum += colour[j]; n += 1
					if n:
						colour[i] = sum / n; next[i] = 1; fringe += 1
			solid = next
		var out := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
		for y in size:
			for x in size:
				var i := y * size + x
				var a := alpha[i] if alpha[i] >= 0.06 else 0.0
				out.set_pixel(x, y, Color(colour[i].r, colour[i].g, colour[i].b, a))
		out.save_png(ROOT + "discoveries/" + FINDS[source] + "-painted-v1.png")
		print("find ", FINDS[source], " recoloured ", fringe)
	quit()
