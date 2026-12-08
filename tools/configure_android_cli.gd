extends SceneTree

func _initialize() -> void:
	call_deferred("configure")

func configure() -> void:
	var settings := EditorInterface.get_editor_settings()
	settings.set_setting("export/android/java_sdk_path", OS.get_environment("JAVA_HOME"))
	settings.set_setting("export/android/android_sdk_path", ProjectSettings.globalize_path("res://.tools/android-sdk"))
	# Builds/imports must not tear down an active wireless device connection.
	settings.set_setting("export/android/shutdown_adb_on_exit", false)
	settings.set_setting("export/android/debug_keystore", ProjectSettings.globalize_path("res://.tools/debug.keystore"))
	settings.set_setting("export/android/debug_keystore_user", "androiddebugkey")
	settings.set_setting("export/android/debug_keystore_pass", "android")
	print("Configured local Android SDK/JDK and persistent ADB server; no release signing identity configured.")
	while EditorInterface.get_resource_filesystem().is_scanning():
		await process_frame
	await create_timer(0.2).timeout
	quit()
