class_name MoonIdeas
extends RefCounted

# A few optional things the player could do next, drawn from what they
# already have. Shown on Home after the first friend arrives. Never chores:
# nothing here expires, repeats daily or costs anything to ignore. Each idea
# names where it leads: {kind, text, page, target}.

var state: MoonState
var catalog: MoonCatalog
var wandering: MoonWandering
var journal: MoonJournal
var wardrobe: MoonWardrobe

func _init(s: MoonState, c: MoonCatalog, places: MoonWandering, projects: MoonJournal, clothes: MoonWardrobe) -> void:
	state = s
	catalog = c
	wandering = places
	journal = projects
	wardrobe = clothes

func suggestions(limit: int = 3) -> Array:
	var result: Array = []
	var followed := journal.following()
	if not followed.is_empty():
		var group := wardrobe.collection(followed)
		var count := wardrobe.progress(followed)
		if count.x >= count.y:
			result.append({"kind": "follow", "text": "%s is complete. Choose another collection to follow?" % group.name, "page": "Collections", "target": followed})
		else:
			var step := wardrobe.next_step(followed)
			var text := "Following %s · %d of %d" % [group.name, count.x, count.y]
			if not step.is_empty(): text += "\nNext: %s — %s" % [step.name, step.how]
			result.append({"kind": "follow", "text": text, "page": str(step.go.page) if not step.is_empty() else "Collections", "target": str(step.go.target) if not step.is_empty() else followed})
	for item in journal.visible_projects():
		if journal.progress(item).ready:
			result.append({"kind": "project", "text": "Ready to finish in the Moon Journal: %s" % item.name, "page": "Journal", "target": item.id})
			break
	for place in wandering.data.locations:
		if not wandering.open(place.id): continue
		var waiting: Array = wandering.visible_points(place.id).filter(func(entry: Dictionary) -> bool: return not wandering.found(entry.id))
		if not waiting.is_empty():
			result.append({"kind": "glimmer", "text": "%s waiting at %s" % ["A glimmer is" if waiting.size() == 1 else "%d glimmers are" % waiting.size(), place.name], "page": "Place", "target": place.id})
			break
	var placed: Array = state.value.placements.values()
	var nook := {}
	for id in state.value.owned_decor:
		if id in placed or not nook.is_empty(): continue
		var decor := catalog.find_entry("decorations", id)
		for slot in catalog.section("slots"):
			if decor.category in slot.categories and not state.value.placements.has(slot.id):
				nook = {"kind": "nook", "text": "Your %s would fit the %s" % [decor.name, str(slot.name).to_lower()], "page": "Decor", "target": slot.id}
				break
	if not nook.is_empty(): result.append(nook)
	var affordable: Array = catalog.section("decorations").filter(func(decor: Dictionary) -> bool: return decor.id not in state.value.owned_decor and int(decor.price) <= int(state.value.dust))
	if not affordable.is_empty():
		var choice: Dictionary = affordable[0]
		if not followed.is_empty():
			var group := wardrobe.collection(followed)
			for decor in affordable:
				if decor.collection == group.decor: choice = decor
		result.append({"kind": "treasure", "text": "%s is within reach · %d Moon Dust" % [choice.name, int(choice.price)], "page": "Decor", "target": choice.id})
	for familiar in catalog.section("familiars"):
		if familiar.id in state.value.familiars and not MoonCompanions.new(state, catalog).treat_known(familiar.id):
			var recipe := catalog.find_entry("recipes", familiar.offering)
			var ready := int(state.value.offerings.get(familiar.offering, 0)) > 0
			result.append({"kind": "treat", "text": ("Share your %s with %s" if ready else "%s: %s would love to share one with you") % ([recipe.name, familiar.name] if ready else [recipe.name, familiar.name]), "page": "Craft", "target": recipe.id})
			break
	if followed.is_empty():
		var best := ""
		var best_share := -1.0
		for group in wardrobe.data.collections:
			var count := wardrobe.progress(group.id)
			var share := float(count.x) / float(count.y)
			if count.x < count.y and share > best_share and not wardrobe.next_step(group.id).is_empty():
				best = group.id
				best_share = share
		if not best.is_empty():
			var count := wardrobe.progress(best)
			result.append({"kind": "collection", "text": "%s · %d of %d · follow it as your next aim?" % [wardrobe.collection(best).name, count.x, count.y], "page": "Collections", "target": best})
	for item in journal.visible_projects():
		var count: Dictionary = journal.progress(item)
		if not journal.done(item.id) and not count.ready:
			result.append({"kind": "project", "text": "Moon Journal · %s · %d of %d ideas" % [item.name, int(count.met), int(count.need)], "page": "Journal", "target": item.id})
			break
	var kinds: Array = []
	var chosen: Array = []
	for idea in result:
		if idea.kind in kinds: continue
		kinds.append(idea.kind)
		chosen.append(idea)
		if chosen.size() >= limit: break
	return chosen
