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
	app.heading("Collections", "Looks, colours, treasures and lights, gathered by theme. Mix them however you like.")
	fill(app.content)

# Over the Keeper editor, so browsing never interrupts a sketch.
func show_dialog() -> void:
	var box: VBoxContainer = app.dialog("Collections", "Back to your Keeper")
	box.name = "CollectionsDialog"
	fill(box)

func fill(parent: Control) -> void:
	for group in domain.data.collections:
		var count := domain.progress(group.id)
		var box := MoonUI.card(parent)
		box.get_parent().name = "Collection_" + group.id
		box.add_child(MoonUI.label("%s  ·  %d of %d" % [group.name, count.x, count.y], 24, MoonUI.GOLD))
		box.add_child(MoonUI.label(group.blurb, 17, Color("d8cce4")))
		for item in domain.members(group.id):
			var line := MoonUI.label(("✓ " if item.owned else "○ ") + KIND_NAMES[item.kind] + " · " + str(item.name) + ("" if item.owned else " — " + str(item.how)), 18, MoonUI.IVORY if item.owned else Color("bfb0cc"))
			line.name = "Member_%s_%s" % [item.kind, item.id]
			box.add_child(line)
