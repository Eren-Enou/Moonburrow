extends SceneTree

func _initialize() -> void:
	var settings := EditorInterface.get_editor_settings()
	settings.set_setting("export/android/java_sdk_path", OS.get_environment("JAVA_HOME"))
	settings.set_setting("export/android/android_sdk_path", ProjectSettings.globalize_path("res://.tools/android-sdk"))
	settings.set_setting("export/android/debug_keystore", ProjectSettings.globalize_path("res://.tools/debug.keystore"))
	settings.set_setting("export/android/debug_keystore_user", "androiddebugkey")
	settings.set_setting("export/android/debug_keystore_pass", "android")
	print("Configured local Android SDK and JDK paths; no release signing identity configured.")
	quit()
