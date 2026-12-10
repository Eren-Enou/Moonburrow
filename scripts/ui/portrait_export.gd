class_name MoonPortraitExport
extends RefCounted

# Saves one Keeper portrait as an ordinary picture, only when the player asks.
# No permission, plugin or network: since Android 11 an app may create its own
# file in Download. (Pictures is refused there: Godot registers the new file
# without saying it is an image, and Android only takes images in Pictures.) Anything that refuses (an older phone, a
# full one) is reported kindly and leaves nothing half-written behind.

const SIZE := Vector2i(1024, 1280)
const BACKDROP := Color("17131f")

# Where to try, in order: [folder, the words for it]. Tests fill `trial`.
static var trial: Array = []

static func places() -> Array:
	if not trial.is_empty(): return trial
	if OS.get_name() == "Android": return [[OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS), "Downloads"]]
	return [
		[OS.get_system_dir(OS.SYSTEM_DIR_PICTURES), "Pictures"],
		[OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS), "Downloads"],
	]

# The portrait through the game's own renderer, so the picture is what the
# Atelier shows. Null when nothing could be drawn (for example headless).
static func render(host: Node, appearance: Dictionary) -> Image:
	var frame := SubViewport.new()
	frame.size = SIZE
	frame.disable_3d = true
	frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var backdrop := ColorRect.new()
	backdrop.color = BACKDROP
	backdrop.size = Vector2(SIZE)
	frame.add_child(backdrop)
	var portrait := MoonKeeperPortrait.new()
	portrait.detailed = true
	portrait.patient = false
	portrait.size = Vector2(SIZE)
	portrait.set_appearance(appearance)
	frame.add_child(portrait)
	host.add_child(frame)
	# The game may be closed while the picture is drawn; then there is none.
	var tree := host.get_tree()
	for pass_index in 3: await tree.process_frame
	if not is_instance_valid(frame): return null
	var picture: Image = null
	if DisplayServer.get_name() != "headless": picture = frame.get_texture().get_image()
	frame.queue_free()
	if picture == null or picture.is_empty(): return null
	picture.convert(Image.FORMAT_RGB8)
	return picture

static func file_name(title: String, now: Dictionary) -> String:
	var plain := ""
	for letter in title.to_lower():
		if (letter >= "a" and letter <= "z") or (letter >= "0" and letter <= "9"): plain += letter
		elif not plain.is_empty() and not plain.ends_with("-"): plain += "-"
	plain = plain.left(32).trim_suffix("-")
	if plain.is_empty(): plain = "keeper"
	return "moonburrow-%s-%04d%02d%02d-%02d%02d%02d.png" % [plain, now.year, now.month, now.day, now.hour, now.minute, now.second]

# Writes the picture and reads it back before calling it saved.
static func write(picture: Image, name: String) -> Dictionary:
	if picture == null or picture.is_empty(): return {"ok": false, "message": "The portrait could not be drawn just now. Nothing was saved."}
	var bytes := picture.save_png_to_buffer()
	for place in places():
		if str(place[0]).is_empty(): continue
		var path: String = str(place[0]).path_join(name)
		if FileAccess.file_exists(path): continue
		var file := FileAccess.open(path, FileAccess.WRITE)
		if file == null: continue
		file.store_buffer(bytes)
		file.close()
		if FileAccess.get_file_as_bytes(path) == bytes:
			announce(path)
			return {"ok": true, "path": path, "place": place[1], "message": "Saved to %s." % place[1]}
		DirAccess.remove_absolute(path)
	return {"ok": false, "message": "This phone did not allow a picture to be saved. Your Keeper is safe here."}

# Asks Android to list the new picture, so a gallery shows it. Without this the
# file is there but only a file manager finds it. Failing changes nothing.
static func announce(path: String) -> void:
	if not Engine.has_singleton("AndroidRuntime"): return
	var context: Variant = Engine.get_singleton("AndroidRuntime").getApplicationContext()
	var scanner: Variant = JavaClassWrapper.wrap("android.media.MediaScannerConnection")
	if context == null or scanner == null: return
	scanner.scanFile(context, PackedStringArray([path]), PackedStringArray(["image/png"]), null)
