class_name MoonEffects
extends Control

signal played(kind: String, origin: Vector2)

const MAX_BURSTS := 3
var enabled := true
var generation := 0
var entry_tween: Tween
var entry_target: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	z_index = 40

func clear() -> void:
	generation += 1
	if entry_tween and entry_tween.is_valid():
		entry_tween.kill()
	entry_tween = null
	if is_instance_valid(entry_target):
		entry_target.modulate.a = 1.0
	entry_target = null
	for child in get_children():
		child.hide()
		child.queue_free()

func active_count() -> int:
	var count := 0
	for child in get_children():
		if not child.is_queued_for_deletion(): count += 1
	return count

# A pressed button gives a little under the finger and comes back.
func press(target: Control, down: bool) -> void:
	if not enabled and target.scale == Vector2.ONE: return
	target.pivot_offset = target.size * 0.5
	var previous: Variant = target.get_meta("press_tween") if target.has_meta("press_tween") else null
	if previous is Tween and previous.is_valid(): previous.kill()
	var move := target.create_tween()
	target.set_meta("press_tween", move)
	move.tween_property(target, "scale", Vector2.ONE * (0.975 if down else 1.0), 0.05 if down else 0.12).set_trans(Tween.TRANS_SINE)

func enter(target: Control) -> void:
	if not enabled: return
	entry_target = target
	target.modulate.a = 0.35
	entry_tween = target.create_tween()
	entry_tween.tween_property(target, "modulate:a", 1.0, 0.12).set_trans(Tween.TRANS_SINE)

func group_at(kind: String, origin: Vector2) -> Node2D:
	if active_count() >= MAX_BURSTS: return null
	var group := Node2D.new()
	group.set_meta("kind", kind)
	group.position = get_global_transform().affine_inverse() * origin
	add_child(group)
	return group

func burst(origin: Vector2, kind: String, tint: Color = MoonUI.GOLD) -> void:
	if not enabled: return
	var group := group_at(kind, origin)
	if group == null: return
	var radius: float = {"merge":38.0,"craft":78.0,"place":55.0}.get(kind,55.0)
	var duration := 0.48 if kind == "merge" else 0.65
	var animation := group.create_tween().set_parallel(true)
	animation.tween_property(group, "modulate:a", 0.0, duration).set_ease(Tween.EASE_IN)
	var ring := Line2D.new()
	ring.width = 1.5
	ring.default_color = Color(tint, 0.6)
	ring.antialiased = true
	for i in 33:
		ring.add_point(Vector2.from_angle(TAU * i / 32.0) * radius * 0.65)
	group.add_child(ring)
	ring.scale = Vector2.ONE * 0.6
	animation.tween_property(ring, "scale", Vector2.ONE * 1.15, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for i in 6:
		var star := Polygon2D.new()
		var points := PackedVector2Array()
		for vertex in 8:
			points.append(Vector2.from_angle(TAU * vertex / 8.0) * (4.0 if vertex % 2 == 0 else 1.5))
		star.polygon = points
		star.color = tint
		var direction := Vector2.from_angle(TAU * i / 6.0 - PI * 0.5)
		star.position = direction * 10.0
		group.add_child(star)
		animation.tween_property(star, "position", direction * radius, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		animation.tween_property(star, "scale", Vector2.ONE * 0.3, duration)
	animation.chain().tween_callback(group.queue_free)
	played.emit(kind, origin)

func reward(origin: Vector2, amount: int) -> void:
	if not enabled or amount <= 0: return
	var group := group_at("reward", origin)
	if group == null: return
	var text := MoonUI.backed_label("✦ +%d" % amount, 20, MoonUI.GOLD)
	text.name = "RewardAmount"
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.add_theme_color_override("font_outline_color", MoonUI.INK)
	text.add_theme_constant_override("outline_size", 4)
	text.position = Vector2(-58, -18)
	text.size = Vector2(116, 36)
	group.add_child(text)
	var animation := group.create_tween().set_parallel(true)
	animation.tween_property(group, "position:y", group.position.y - 24.0, 0.7).set_trans(Tween.TRANS_SINE)
	animation.tween_property(group, "modulate:a", 0.0, 0.7).set_ease(Tween.EASE_IN)
	animation.chain().tween_callback(group.queue_free)
	played.emit("reward", origin)

func cancel_bounce(target: Control) -> void:
	if not target.has_meta("interaction_tween"): return
	var previous: Tween = target.get_meta("interaction_tween")
	if previous and previous.is_valid(): previous.kill()
	target.remove_meta("interaction_tween")

func bounce(target: Control) -> void:
	if not enabled: return
	cancel_bounce(target)
	var origin: Vector2 = target.get_meta("rest_position", target.position)
	target.position = origin
	var animation := target.create_tween()
	target.set_meta("interaction_tween", animation)
	animation.tween_property(target, "position:y", origin.y - 10.0, 0.13).set_trans(Tween.TRANS_SINE)
	animation.tween_property(target, "position:y", origin.y, 0.2).set_trans(Tween.TRANS_BOUNCE)

# A spell going off in a picture: its light swells once in the manner it was
# cast, and a few motes rise. Under a second, and the picture ends as it was.
func cast(target: Control, manner: String = "") -> void:
	if not enabled: return
	# The dialog has just been laid out anew; wait for it to have a size.
	var revision := generation
	await get_tree().process_frame
	await get_tree().process_frame
	if revision != generation or not is_instance_valid(target) or not target.is_inside_tree(): return
	target.pivot_offset = target.size * 0.5
	var swell := target.create_tween()
	match manner:
		"soft":
			swell.tween_property(target, "modulate", Color(1.0, 1.0, 1.0, 0.45), 0.3).set_trans(Tween.TRANS_SINE)
			swell.tween_property(target, "modulate", Color.WHITE, 0.5).set_trans(Tween.TRANS_SINE)
		"lilting":
			for lean in [0.035, -0.035, 0.0]: swell.tween_property(target, "rotation", lean, 0.2).set_trans(Tween.TRANS_SINE)
		"turning":
			swell.tween_property(target, "scale", Vector2(-1, 1), 0.3).set_trans(Tween.TRANS_SINE)
			swell.tween_property(target, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_SINE)
		_:
			swell.tween_property(target, "scale", Vector2.ONE * 1.04, 0.2).set_trans(Tween.TRANS_SINE)
			swell.tween_property(target, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_SINE)
	burst(target.get_global_rect().get_center(), "craft", {"soft": Color("bcd6f2"), "lilting": MoonUI.GOLD, "turning": Color("c9a3e0")}.get(manner, MoonUI.GOLD))

func reveal(target: Control) -> void:
	if not enabled:
		target.modulate.a = 1.0
		return
	target.modulate.a = 0.0
	target.create_tween().tween_property(target, "modulate:a", 1.0, 0.6)
