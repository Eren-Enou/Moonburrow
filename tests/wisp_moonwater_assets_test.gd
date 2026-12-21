extends SceneTree

# Wisp on Moonwater V2: the five resources Eren approved on December 17 for
# development integration (provisional, not final release approval), staged
# from art/wisp-moonwater-v2 @ 9fb798b, and the light Eren chose on December 20,
# candidate E (art/technical-production-phase-iii @ c23be3a, phase-v-2026-12-21
# CLAUDE_HANDOFF.md): a brighter lantern, reflection and glow, and an air halo
# drawn between the glow and the lantern. Candidate A's three pieces stay beside
# them, unused and unchanged. Asset staging only: Wisp's tale is not written.
#
# What it checks, against the values in the art branch's CLAUDE_HANDOFF.md and
# integration-manifest.json (copied here, not read from the art branch):
# every file is byte-for-byte the approved one (sha256); the imported sizes;
# lossless, straight-alpha, no-mipmap import with the 512px cap on FP3 only;
# fresh UIDs (none of the art fixture's); registration.json holds the handoff's
# canvas, left/centre/right anchors and draw order; and a composite built from
# that data places every layer, at scale 1, inside the 1188 x 1320 canvas, in
# the order moonwater < reflection < glow < lantern, sharing one texture per
# layer across the three positions. Wisp's everyday H5 art is left as it was.
#
#   Godot --headless --path . --script tests/wisp_moonwater_assets_test.gd

const DIR := "res://assets/tales/wisp_lanterns/"
const E := DIR + "luminosity_e/"
const POSE := "res://assets/familiars/poses/wisp_lantern.png"
const EVERYDAY := "res://assets/familiars/poses/wisp_everyday.png"
const CANVAS := Vector2i(1188, 1320)

# path: [sha256, size, size_limit]
const FILES := {
	DIR + "moonwater.png": ["98f0b6aff5bad2691c174d064e9c2ac5a03409280fe6a9936524f8e08d2b6c7c", Vector2i(1188, 1320), 0],
	DIR + "lantern.png": ["b671e9722899d623f5be433a6a7c64e80bd22e670356e53c5af417dd6c686fa0", Vector2i(79, 155), 0],
	DIR + "reflection.png": ["cf159da03ba2bb59ef930ed35db65d3195bbfa7b33d0db1d7ea3d13a3d00412f", Vector2i(134, 142), 0],
	DIR + "glow.png": ["5a4e03c7a3909cec612de7ecfff42c948559d430583e75c1b265e50e7cbb473d", Vector2i(134, 52), 0],
	POSE: ["4767c2771973fbd2b004fb53c9a9a7cdd50c40c68b67507a2f07aead7c7033e3", Vector2i(410, 512), 512],
	E + "lantern.png": ["57aa18abe41cf6d1f90715f7758fe05a39af0edd8a46cc584bda024ea8e7193e", Vector2i(79, 155), 0],
	E + "reflection.png": ["e35f72f965c9f3ca3d34f1e986229baf1c676029e03f2ec1e1bcb9fa6d1967dc", Vector2i(134, 142), 0],
	E + "glow.png": ["a7d96b289f59a209121749527c3d0142da4f2d4b5f1176d3bef70ddb5b1e6225", Vector2i(134, 52), 0],
	E + "air_halo.png": ["2878168dee5ead71577fc8bbbbaad04ce1253082d70f37f2aa2a1863df183af9", Vector2i(160, 220), 0],
}

# UIDs generated inside the isolated art fixture; they must not reappear here.
const FIXTURE_UIDS := ["uid://b575astnyn3ux", "uid://dwmlvjpes6hxv", "uid://bkiw08iqq205", "uid://t2nky5ks5blq", "uid://bjgaux4bhemvo"]

# The handoff's table: layer -> order, and position -> contact and layer tops.
const ORDER := {"reflection": 10, "glow": 20, "air_halo": 25, "lantern": 30}
const POSITIONS := {
	"left": {"contact": Vector2i(285, 730), "reflection": Vector2i(218, 725), "glow": Vector2i(218, 707), "air_halo": Vector2i(206, 546), "lantern": Vector2i(246, 579)},
	"centre": {"contact": Vector2i(570, 730), "reflection": Vector2i(503, 725), "glow": Vector2i(503, 707), "air_halo": Vector2i(491, 546), "lantern": Vector2i(531, 579)},
	"right": {"contact": Vector2i(855, 730), "reflection": Vector2i(788, 725), "glow": Vector2i(788, 707), "air_halo": Vector2i(776, 546), "lantern": Vector2i(816, 579)},
}

var checks := 0
var failures := 0

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL: " + label)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	files()
	imports()
	everyday_untouched()
	var data := registration()
	if not data.is_empty():
		composite(data)
	print("WISP MOONWATER ASSETS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)

static func vec(value: Variant) -> Vector2i:
	return Vector2i(int(value[0]), int(value[1])) if value is Array and value.size() == 2 else Vector2i(-1, -1)

func files() -> void:
	for path: String in FILES:
		var expected: Array = FILES[path]
		check(FileAccess.get_sha256(path) == expected[0], "%s is the approved bytes (sha256)" % path)
		var texture := load(path) as Texture2D
		check(texture != null, "%s loads as a texture" % path)
		if texture != null:
			var size := Vector2i(texture.get_width(), texture.get_height())
			check(size == expected[1], "%s is %s: %s" % [path, expected[1], size])

func imports() -> void:
	var seen := {}
	for path: String in FILES:
		var config := ConfigFile.new()
		check(config.load(path + ".import") == OK, "%s has import settings" % path)
		check(config.get_value("params", "compress/mode", -1) == 0, "%s imports lossless" % path)
		check(config.get_value("params", "mipmaps/generate", true) == false, "%s has no mipmaps" % path)
		check(config.get_value("params", "process/premult_alpha", true) == false, "%s keeps straight alpha" % path)
		check(config.get_value("params", "process/fix_alpha_border", true) == false, "%s has no border processing" % path)
		check(config.get_value("params", "process/size_limit", -1) == FILES[path][2], "%s size limit %d" % [path, FILES[path][2]])
		check(config.get_value("deps", "source_file", "") == path, "%s imports from its final path" % path)
		var uid := str(config.get_value("remap", "uid", ""))
		check(uid.begins_with("uid://") and uid not in FIXTURE_UIDS, "%s has its own UID, not the fixture's: %s" % [path, uid])
		check(not seen.has(uid), "%s UID is unique" % path)
		seen[uid] = true

func everyday_untouched() -> void:
	# FP3 is a story pose beside H5, never a replacement for it.
	var config := ConfigFile.new()
	check(config.load(EVERYDAY + ".import") == OK and str(config.get_value("remap", "uid", "")) == "uid://dpty8ju3xd2hb", "Wisp's everyday H5 keeps its identity")
	check(EVERYDAY != POSE, "FP3 is staged beside the everyday art, not over it")

func registration() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "registration.json"))
	check(parsed is Dictionary, "registration.json parses")
	if not parsed is Dictionary:
		return {}
	var data: Dictionary = parsed
	check(str(data.get("status", "")).begins_with("provisional"), "registration is marked provisional")
	check(vec(data.get("canvas")) == CANVAS, "canvas is 1188 x 1320")
	check(data.base.art == DIR + "moonwater.png" and vec(data.base.at) == Vector2i.ZERO and int(data.base.order) == 0, "moonwater fixed at (0,0), order 0")
	check(data.story_pose == POSE, "story pose is FP3 at its destination")
	check(data.layers.size() == ORDER.size(), "four overlay layers")
	for layer: String in ORDER:
		check(data.layers.has(layer) and int(data.layers[layer].order) == ORDER[layer] and data.layers[layer].art == E + layer + ".png", "%s is order %d" % [layer, ORDER[layer]])
	check(data.positions.size() == POSITIONS.size(), "three positions")
	for position: String in POSITIONS:
		check(data.positions.has(position), "position %s exists" % position)
		if not data.positions.has(position):
			continue
		for key: String in POSITIONS[position]:
			check(vec(data.positions[position].get(key)) == POSITIONS[position][key], "%s %s at %s" % [position, key, POSITIONS[position][key]])
	return data

func composite(data: Dictionary) -> void:
	var offsets := {}
	for position: String in POSITIONS:
		var root := Node2D.new()
		var base := Sprite2D.new()
		base.texture = load(data.base.art)
		base.centered = false
		base.position = Vector2(vec(data.base.at))
		base.z_index = int(data.base.order)
		root.add_child(base)
		for layer: String in data.layers:
			var sprite := Sprite2D.new()
			sprite.name = layer
			sprite.texture = load(data.layers[layer].art)
			sprite.centered = false
			sprite.position = Vector2(vec(data.positions[position][layer]))
			sprite.z_index = int(data.layers[layer].order)
			root.add_child(sprite)
		get_root().add_child(root)
		var drawn: Array = root.get_children()
		drawn.sort_custom(func(a: Sprite2D, b: Sprite2D) -> bool: return a.z_index < b.z_index)
		check(drawn.map(func(s: Sprite2D) -> String: return s.texture.resource_path.get_file()) == ["moonwater.png", "reflection.png", "glow.png", "air_halo.png", "lantern.png"], "%s draws moonwater, reflection, glow, halo, lantern" % position)
		var canvas := Rect2(Vector2.ZERO, Vector2(CANVAS))
		for sprite: Sprite2D in drawn:
			check(sprite.scale == Vector2.ONE, "%s %s at scale 1" % [position, sprite.name])
			check(canvas.encloses(Rect2(sprite.position, sprite.texture.get_size())), "%s %s lies inside the canvas" % [position, sprite.name])
		var contact := Vector2(POSITIONS[position].contact)
		var lantern: Sprite2D = root.get_node("lantern")
		check(Rect2(lantern.position, lantern.texture.get_size()).has_point(contact - Vector2(0, 1)), "%s lantern reaches its contact" % position)
		# Reflection and glow are one approved alpha split: they move together.
		var relative := {}
		for layer: String in ORDER:
			relative[layer] = (root.get_node(layer) as Sprite2D).position - contact
			check(root.get_node(layer).texture == load(E + layer + ".png"), "%s %s shares the one texture" % [position, layer])
		offsets[position] = relative
		root.free()
	check(offsets.left == offsets.centre and offsets.centre == offsets.right, "every layer keeps the same offset from its contact in all three positions")
