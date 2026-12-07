extends SceneTree

var catalog := MoonCatalog.new()
var state := MoonState.new()
var forage := MoonForaging.new(state, catalog)
var progression := MoonProgression.new(state, catalog)
var failures := 0
var actions := 0

func require(result: bool, message: String) -> void:
	if not result:
		printerr("FAIL: " + message)
		failures += 1

func make_ingredient(id: String) -> int:
	var item := catalog.ingredient(id)
	if int(item.tier) == 1:
		actions += 1
		var result := forage.forage(item.family)
		require(result.ok, "Forage remains available")
		return int(result.get("slot", -1))
	var previous := ""
	for candidate in catalog.section("ingredients"):
		if candidate.get("next") == id:
			previous = candidate.id
	var left := make_ingredient(previous)
	var right := make_ingredient(previous)
	actions += 1
	require(forage.move(left, right).ok, "Merge needed ingredient")
	return right

func _initialize() -> void:
	var guard := 0
	while state.value.familiars.size() < 8 and guard < 20:
		guard += 1
		var before: int = state.value.familiars.size()
		for familiar in catalog.section("familiars"):
			if familiar.id in state.value.familiars or state.value.familiars.size() < int(familiar.unlock):
				continue
			var recipe := catalog.find_entry("recipes", familiar.offering)
			for id in recipe.requirements:
				for count in int(recipe.requirements[id]):
					var index := make_ingredient(id)
					require(forage.collect(index, false).ok, "Store recipe requirement")
					actions += 1
			require(progression.craft(recipe.id).ok, "Craft reachable offering: " + recipe.id)
			require(progression.summon(familiar.id).ok, "Discover reachable familiar: " + familiar.id)
			actions += 2
			print("DISCOVERED %s after %d domain actions; dust %d" % [familiar.name, actions, int(state.value.dust)])
		if before == state.value.familiars.size():
			break
	require(state.value.familiars.size() == 8, "All eight familiars reachable without granting resources")
	require(state.value.milestones.size() == 5, "All milestones awarded")
	var dust: int = state.value.dust
	progression.advance_milestones()
	require(state.value.dust == dust, "Milestone rewards cannot repeat")
	for decor in catalog.section("decorations"):
		while state.value.dust < int(decor.price):
			var result := forage.forage("botanical")
			require(result.ok, "Forage for decoration funds")
			forage.collect(int(result.slot), true)
			actions += 2
		require(progression.buy(decor.id).ok, "Every decoration affordable: " + decor.id)
		var compatible_slot := ""
		for slot in catalog.section("slots"):
			if decor.category in slot.categories:
				compatible_slot = slot.id
				break
		require(compatible_slot != "", "Every decoration has compatible slot")
		require(progression.place(compatible_slot, decor.id).ok, "Every decoration placeable")
		require(progression.place(compatible_slot, "").ok, "Every decoration removable")
	require(state.value.owned_decor.size() == 18, "Full decoration collection owned")
	var store := MoonSaveStore.new(catalog, "user://test-completion.json")
	require(store.save(state), "Save completed game")
	require(store.load_state().value == JSON.parse_string(JSON.stringify(state.value)), "Restore full collection and customization")
	print("PROGRESSION: %d failures; %d actions including collection funding" % [failures, actions])
	quit(1 if failures else 0)
