class_name MoonCollectionsView
extends RefCounted

# Collections: every look, colour, treasure and light by theme, with what is
# already yours and a plain sentence for how to find the rest. A browser and
# a wish list, never a checklist that must be finished.

var app
var domain: MoonWardrobe
# The collection whose whole list is showing. The rest are folded to what is
# owned and what comes next, so eight of them can be taken in at a glance.
var unfolded := ""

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
	if unfolded.is_empty(): unfolded = followed
	for group in domain.data.collections:
		var count := domain.progress(group.id)
		var box := MoonUI.card(parent)
		box.get_parent().name = "Collection_" + group.id
		box.add_child(MoonUI.label("%s  ·  %d of %d" % [group.name, count.x, count.y], 24, MoonUI.GOLD))
		if navigable: treasures(box, group.id)
		box.add_child(MoonUI.label(group.blurb, 17, Color("d8cce4")))
		# Who and where it belongs to, in a line: a collection is a place to
		# dress from, not a checklist.
		var about := MoonUI.label(str(group.get("about", "")), 16, Color("bfb0cc"))
		about.name = "About_" + group.id
		box.add_child(about)
		var belongs := "Found around " + str(group.get("places", "the island"))
		if group.has("familiar"): belongs += " · " + str(app.catalog.find_entry("familiars", group.familiar).get("name", "")) + "'s favourite"
		box.add_child(MoonUI.label(belongs, 15, Color("e7a3c0")))
		var row := HBoxContainer.new()
		box.add_child(row)
		var following: bool = followed == group.id
		var follow := MoonUI.button("✓ Following" if following else "Follow", follow_collection.bind("" if following else group.id), app.store.writable)
		follow.name = "Follow_" + group.id
		follow.add_theme_font_size_override("font_size", 18)
		follow.custom_minimum_size.y = 56
		row.add_child(follow)
		var step: Dictionary = domain.next_step(group.id)
		if navigable and not step.is_empty():
			var next := MoonUI.button("Next: " + str(step.name), app.go_to.bind(str(step.go.page), str(step.go.target)))
			next.name = "CollectionNext_" + group.id
			next.tooltip_text = str(step.how)
			next.add_theme_font_size_override("font_size", 18)
			next.custom_minimum_size.y = 56
			next.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			row.add_child(next)
		var members: Array = domain.members(group.id)
		if unfolded != group.id:
			var mine: Array = members.filter(func(item: Dictionary) -> bool: return item.owned)
			if not mine.is_empty():
				var names: Array = mine.slice(0, 4).map(func(item: Dictionary) -> String: return str(item.name))
				box.add_child(MoonUI.label("Yours: " + ", ".join(names) + (" and %d more" % (mine.size() - 4) if mine.size() > 4 else ""), 17))
			var all := MoonUI.button("See all %d" % members.size(), unfold.bind(group.id))
			all.name = "CollectionAll_" + group.id
			all.add_theme_font_size_override("font_size", 18)
			all.custom_minimum_size.y = 56
			box.add_child(all)
			continue
		for item in members:
			var line := MoonUI.label(("✓ " if item.owned else "○ ") + KIND_NAMES[item.kind] + " · " + str(item.name) + ("" if item.owned else " — " + str(item.how)), 18, MoonUI.IVORY if item.owned else Color("bfb0cc"))
			line.name = "Member_%s_%s" % [item.kind, item.id]
			box.add_child(line)

# The theme's treasures at a glance: what is yours in full, the rest as a
# shape, as the Grimoire shows friends.
func treasures(box: VBoxContainer, id: String) -> void:
	var shelf := HBoxContainer.new()
	shelf.name = "Treasures_" + id
	shelf.mouse_filter = Control.MOUSE_FILTER_PASS
	shelf.add_theme_constant_override("separation", 10)
	for item in domain.members(id):
		if item.kind != "treasure": continue
		var picture := MoonUI.image(str(app.catalog.find_entry("decorations", item.id).art), Vector2(60, 60), not item.owned)
		picture.name = "Treasure_" + str(item.id)
		shelf.add_child(picture)
	if shelf.get_child_count() > 0: box.add_child(shelf)
	else: shelf.free()

func unfold(id: String) -> void:
	unfolded = id
	if is_instance_valid(app.overlay) and app.overlay.find_child("CollectionsDialog", true, false) != null:
		show_dialog()
		return
	app.show_page("Collections", true)
	await app.get_tree().process_frame
	await app.get_tree().process_frame
	var card := app.content.find_child("Collection_" + id, true, false) as Control
	if app.page == "Collections" and card != null: app.scroll.scroll_vertical += int(card.get_global_rect().position.y - app.scroll.get_global_rect().position.y) - 8

func follow_collection(id: String) -> void:
	app.journal.follow(id)
	var group: Dictionary = domain.collection(id)
	app.act({"ok": true, "message": ("Following %s. Home will suggest where to look next." % group.name) if not id.is_empty() else "No longer following a collection."})
	if is_instance_valid(app.overlay) and app.overlay.find_child("CollectionsDialog", true, false) != null: show_dialog()
