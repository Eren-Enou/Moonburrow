class_name MoonCollectionsView
extends RefCounted

# Collections: every look, colour, treasure and light by theme, with what is
# already yours and a plain sentence for how to find the rest. A browser and
# a wish list, never a checklist that must be finished.

var app
var domain: MoonWardrobe

func _init(host, wardrobe: MoonWardrobe) -> void:
	app = host
	domain = wardrobe

const KIND_NAMES := {"look": "Look", "colour": "Keeper colour", "treasure": "Treasure", "light": "Atmosphere"}

func render() -> void:
	app.heading("Collections", "Looks, colours, treasures and lights, gathered by theme. Follow one as your aim if you like; mix them however you like.")
	fill(app.content, true)

# Over the Keeper editor, so browsing never interrupts a sketch.
func show_dialog() -> void:
	var box: VBoxContainer = app.dialog("Collections", "Back to your Keeper")
	box.name = "CollectionsDialog"
	fill(box, false)

# navigable: show "Next" buttons that leave this page (not over the editor).
func fill(parent: Control, navigable: bool) -> void:
	var followed: String = app.journal.following()
	for group in domain.data.collections:
		var count := domain.progress(group.id)
		var box := MoonUI.card(parent)
		box.get_parent().name = "Collection_" + group.id
		box.add_child(MoonUI.label("%s  ·  %d of %d" % [group.name, count.x, count.y], 24, MoonUI.GOLD))
		box.add_child(MoonUI.label(group.blurb, 17, Color("d8cce4")))
		var row := HBoxContainer.new()
		box.add_child(row)
		var following: bool = followed == group.id
		var follow := MoonUI.button("✓ Following" if following else "Follow", follow_collection.bind("" if following else group.id), app.store.writable)
		follow.name = "Follow_" + group.id
		follow.add_theme_font_size_override("font_size", 18)
		follow.custom_minimum_size.y = 52
		row.add_child(follow)
		var step: Dictionary = domain.next_step(group.id)
		if navigable and not step.is_empty():
			var next := MoonUI.button("Next: " + str(step.name), app.go_to.bind(str(step.go.page), str(step.go.target)))
			next.name = "CollectionNext_" + group.id
			next.tooltip_text = str(step.how)
			next.add_theme_font_size_override("font_size", 18)
			next.custom_minimum_size.y = 52
			next.clip_text = true
			row.add_child(next)
		for item in domain.members(group.id):
			var line := MoonUI.label(("✓ " if item.owned else "○ ") + KIND_NAMES[item.kind] + " · " + str(item.name) + ("" if item.owned else " — " + str(item.how)), 18, MoonUI.IVORY if item.owned else Color("bfb0cc"))
			line.name = "Member_%s_%s" % [item.kind, item.id]
			box.add_child(line)

func follow_collection(id: String) -> void:
	app.journal.follow(id)
	var group: Dictionary = domain.collection(id)
	app.act({"ok": true, "message": ("Following %s. Home will suggest where to look next." % group.name) if not id.is_empty() else "No longer following a collection."})
	if is_instance_valid(app.overlay) and app.overlay.find_child("CollectionsDialog", true, false) != null: show_dialog()
