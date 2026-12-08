class_name MoonResident
extends TextureRect

signal greeted
var definition: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/resident.json"))
var phase := "idle"
var reduced := false
var paused := false
var placements: Dictionary = {}
var clock := 0.0
var movement: Tween
var tap_origin := Vector2.ZERO

func _init() -> void:
	name = "CuriousCat"
	mouse_filter = Control.MOUSE_FILTER_PASS
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func configure(props: Dictionary, reduced_motion: bool) -> void:
	placements = props.duplicate(true)
	reduced = reduced_motion
	var home: Array = definition.home
	set_meta("room_position", Vector2(home[0], home[1]))
	set_meta("room_size", Vector2(definition.room_size[0], definition.room_size[1]))
	pose("idle")
	set_process(not reduced)

func pose(next: String) -> void:
	phase = next
	texture = MoonUI.texture(definition.poses[next])

func _process(delta: float) -> void:
	if paused or not is_visible_in_tree() or reduced: return
	clock += delta
	if clock < float(definition.interval_seconds): return
	clock = 0.0
	advance()

func advance() -> void:
	if paused or reduced: return
	if phase == "idle":
		pose("inspect")
		var target: Array = definition.fallback
		for slot in definition.prop_targets:
			if placements.has(slot):
				target = definition.prop_targets[slot]
				break
		var room := get_parent() as Control
		var factor := minf(room.size.x / 540.0, room.size.y / 600.0)
		var origin := (room.size - Vector2(540, 600) * factor) * 0.5
		if movement and movement.is_valid(): movement.kill()
		movement = create_tween()
		movement.tween_property(self, "position", origin + Vector2(target[0], target[1]) * factor - size * 0.5, float(definition.move_seconds)).set_trans(Tween.TRANS_SINE)
	elif phase == "inspect": pose("settle")
	else: pose("idle")

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		paused = true
		if movement and movement.is_valid(): movement.pause()
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		paused = false
		if movement and movement.is_valid(): movement.play()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed: tap_origin = event.global_position
		elif event.global_position.distance_to(tap_origin) < 12:
			pose("idle")
			clock = 0.0
			greeted.emit()
