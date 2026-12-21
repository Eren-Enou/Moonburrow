extends SceneTree

# Opens the workshop of unapproved prototypes, or photographs it. Run through
# tools/workshop.py (docs/PROTOTYPES.md).

const Workshop := preload("res://prototypes/workshop.gd")

# What each picture shows: prototype, name, and what to set up first.
const SHOTS := [
	["hex", "flame-moonwater-whisper", {"elements": ["flame", "moonwater"], "manner": "whisper"}],
	["hex", "flame-crystal-hum", {"elements": ["flame", "crystal"], "manner": "hum"}],
	["hex", "flame-moss-exclaim", {"elements": ["flame", "moss"], "manner": "exclaim"}],
	["hex", "moonwater-crystal-hum", {"elements": ["moonwater", "crystal"], "manner": "hum"}],
	["hex", "moonwater-moss-exclaim", {"elements": ["moonwater", "moss"], "manner": "exclaim"}],
	["hex", "crystal-moss-whisper", {"elements": ["crystal", "moss"], "manner": "whisper"}],
	["hex", "crystal-moss-exclaim", {"elements": ["crystal", "moss"], "manner": "exclaim"}],
	["morel", "garden", {"beds": ["moonbell", "lantern", "sporecap", "fern", "moss", "clover", "sporecap"]}],
	["wisp", "lantern", {"thing": "lantern", "above": 0, "below": 1, "under": false}],
	["wisp", "door-under", {"thing": "door", "above": 1, "below": 0, "under": true}],
	["wisp", "tree", {"thing": "tree", "above": 1, "below": 0, "under": false}],
	["selene", "plum", {"sky": "plum", "phase": "sliver", "frame": "gold", "pieces": [{"kind": "cloud", "x": 130, "y": 250}, {"kind": "star", "x": 110, "y": 110}, {"kind": "star", "x": 360, "y": 90}, {"kind": "moth", "x": 340, "y": 220}, {"kind": "branch", "x": 80, "y": 330}, {"kind": "lilies", "x": 370, "y": 340}]}],
	["selene", "rose", {"sky": "rose", "phase": "full", "frame": "silver", "pieces": [{"kind": "branch", "x": 400, "y": 120}, {"kind": "cloud", "x": 300, "y": 310}]}],
	["cinder", "candlelit", {"seat": "moss_cushion", "lamp": "cozy_lantern", "rug": "patchwork_rug", "beside": "spellbook_stack", "light": "candlelit"}],
	["cinder", "violet", {"seat": "cloud_pillow", "lamp": "star_lantern", "rug": "midnight_rug", "beside": "mushroom_terrarium", "light": "violet_hour"}],
	["nyx", "painted", {"sky": 3, "lines": [[0, 1], [1, 2]]}],
	["nyx", "constellation", {"sky": 0, "lines": [[5, 18], [18, 1], [1, 21], [21, 8], [8, 20], [20, 18]]}],
	["starfall", "unselected", {"awake": 0}],
	["starfall", "rim", {"awake": 1}],
	["starfall", "bowl", {"awake": 2}],
	["starfall", "complete", {"awake": 3}],
]

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var shop: Control = Workshop.new()
	var shots := args.size() > 2 and args[0] == "shots"
	if shots: shop.save_path = "user://workshop-shots.json"
	if not shots:
		root.add_child(shop)
		return
	var wide := args[2].split("x")
	DisplayServer.window_set_size(Vector2i(int(wide[0]), int(wide[1])))
	root.add_child(shop)
	for index in 6: await process_frame
	await picture(args[1], "workshop")
	for shot in SHOTS:
		if args.size() > 3 and args[3] != shot[0]: continue
		var made: RefCounted = shop.prototype(shot[0])
		made.state = shot[2].duplicate(true)
		shop.open(shot[0])
		made.picture.still = true
		made.picture.moment = 2.2
		await picture(args[1], "%s-%s" % [shot[0], shot[1]])
	quit()

func picture(folder: String, name: String) -> void:
	for index in 5: await process_frame
	RenderingServer.force_draw()
	root.get_texture().get_image().save_png("%s/%s.png" % [folder, name])
