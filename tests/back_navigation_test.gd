extends SceneTree

var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL: ",message)

func run() -> void:
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.save_path = "user://test-back-navigation.json"
	for suffix in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(app.save_path+suffix)
	root.add_child(app)
	await process_frame
	# This is a navigation test, not a same-frame audio-start/quit stress test.
	app.audio.apply_settings({"music":0.0,"ambience":0.0,"sfx":0.0})
	await create_timer(0.15).timeout
	check(not quit_on_go_back,"SceneTree automatic mobile Back quit must be disabled")
	check(not auto_accept_quit,"window close also stays under app control")
	app.close_overlay()
	app.state.value.tutorial = 6
	app.show_page("Grimoire")
	app.show_profile("button")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not is_instance_valid(app.overlay) and app.page == "Grimoire","first Back closes only the profile")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(app.page == "Home" and not is_instance_valid(app.overlay),"next Back navigates to Home")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(is_instance_valid(app.overlay) and not app.exiting,"Home Back asks before exiting")
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not is_instance_valid(app.overlay) and not app.exiting,"Back dismisses exit prompt without quitting")
	print("BACK NAVIGATION: %d checks; %d failures; engine policy and app notification routing (physical key separately required)" % [checks,failures])
	app.audio.stop_all()
	await create_timer(0.12).timeout
	app.queue_free()
	await process_frame
	quit(1 if failures else 0)
