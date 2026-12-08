extends SceneTree

var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var room := Control.new()
	room.size = Vector2(540, 600)
	root.add_child(room)
	var cat := MoonResident.new()
	room.add_child(cat)
	cat.configure({"rug": "patchwork_rug"}, false)
	check(cat.phase == "idle", "Resident starts idle, no absence simulation")
	for pose in cat.definition.poses:
		check(ResourceLoader.exists(cat.definition.poses[pose]), "Pose resolves: " + pose)
	cat.advance()
	check(cat.phase == "inspect" and cat.movement.is_running(), "Eligible prop leads to bounded inspect move")
	cat.notification(MainLoop.NOTIFICATION_APPLICATION_PAUSED)
	check(cat.paused and not cat.movement.is_running(), "Background pauses movement")
	cat.advance()
	check(cat.phase == "inspect", "Paused resident cannot advance")
	cat.notification(MainLoop.NOTIFICATION_APPLICATION_RESUMED)
	cat.advance()
	check(cat.phase == "settle", "Resident settles after inspecting")
	cat.queue_free()
	await process_frame
	cat = MoonResident.new()
	room.add_child(cat)
	cat.configure({}, false)
	cat.advance()
	check(cat.phase == "inspect" and cat.movement.is_running(), "Removed prop safely uses fallback")
	cat.queue_free()
	await process_frame
	cat = MoonResident.new()
	room.add_child(cat)
	cat.configure({}, true)
	cat.advance()
	check(cat.phase == "idle" and not cat.is_processing(), "Reduced motion keeps static tappable resident")
	room.queue_free()
	await process_frame
	print("RESIDENT: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
