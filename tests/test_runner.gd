extends SceneTree

var checks := 0
var failures := 0

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + message)

func _initialize() -> void:
	var catalog := MoonCatalog.new()
	check(catalog.validate().is_empty(), "Content references validate")
	var state := MoonState.new()
	var forage := MoonForaging.new(state, catalog)
	var progression := MoonProgression.new(state, catalog)
	check(forage.forage("botanical").ok, "Forage first sprout")
	check(forage.forage("botanical").ok, "Forage second sprout")
	check(forage.move(0, 1).ok, "Merge sprouts")
	check(state.value.board[1] == "botanical_2", "Merge creates Moonleaf")
	check(forage.collect(1, false).ok, "Store Moonleaf")
	check(progression.craft("clover_biscuit").ok, "Craft first offering")
	check(state.value.inventory.botanical_2 == 0, "Craft consumes exact ingredients")
	check(progression.summon("button").ok, "Discover Button")
	var dust: int = state.value.dust
	check(not progression.summon("button").ok and state.value.dust == dust, "No duplicate discovery or reward")
	check(progression.buy("crescent_mirror").ok, "Discovery reward purchases decoration")
	var purchase_balance: int = state.value.dust
	check(not progression.buy("crescent_mirror").ok and state.value.dust == purchase_balance, "Cannot purchase owned decoration twice")
	check(progression.place("wall", "crescent_mirror").ok, "Place owned compatible decoration")
	check(not progression.place("rug", "crescent_mirror").ok, "Reject incompatible slot")
	check(not progression.place("floor", "rabbit_plush").ok, "Reject unowned placement")
	check(not progression.craft("clover_biscuit").ok, "Insufficient ingredients cannot craft")
	for index in 30:
		forage.forage("mineral")
	check(not forage.forage("mineral").ok, "Full board refuses forage")
	check(forage.collect(0, true).ok and forage.forage("fungal").ok, "Harvest recovers full board")
	var snapshot: Array = state.value.board.duplicate()
	check(not forage.move(0, 1).ok and snapshot == state.value.board, "Invalid merge preserves board")
	state.value.board[0] = "mineral_4"
	state.value.board[1] = "mineral_4"
	check(not forage.move(0, 1).ok, "Maximum tier cannot merge")
	var store := MoonSaveStore.new(catalog, "user://test-moonburrow.json")
	for suffix in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(store.base_path + suffix)
	check(store.save(state), "Save succeeds")
	check(store.load_state().value == JSON.parse_string(JSON.stringify(state.value)), "Exact complete state round trip")
	state.value.dust += 4
	check(store.save(state), "Second save retains backup")
	var file := FileAccess.open(store.base_path, FileAccess.WRITE)
	file.store_string("broken json")
	file.close()
	var recovered := store.load_state()
	check(recovered.value.dust == state.value.dust - 4 and store.writable, "Recover previous backup")
	var corrupt: Dictionary = state.value.duplicate(true)
	corrupt.dust = -1
	check(not store.valid(corrupt), "Reject negative currency")
	corrupt = state.value.duplicate(true)
	corrupt.board[0] = "missing"
	check(not store.valid(corrupt), "Reject unknown board content")
	var fresh := MoonState.new()
	var fresh_board := MoonForaging.new(fresh, catalog)
	var fresh_progression := MoonProgression.new(fresh, catalog)
	fresh_board.forage("botanical")
	check(fresh_board.move(0, 29).ok and fresh.value.board[0] == "" and fresh.value.board[29] == "botanical_1", "Move to empty slot preserves exact ingredient")
	var unchanged: Array = fresh.value.board.duplicate()
	check(not fresh_board.move(-1, 30).ok and fresh.value.board == unchanged, "Out-of-range movement preserves board")
	check(not fresh_board.move(0, 1).ok, "Empty source cannot move")
	for item in catalog.section("ingredients"):
		fresh.value.board[0] = item.id
		var before_dust: int = fresh.value.dust
		check(fresh_board.collect(0, true).ok and fresh.value.dust - before_dust == [1, 2, 4, 8][int(item.tier) - 1], "Exact harvest reward: " + item.id)
	check(not fresh_progression.buy("midnight_rug").ok, "Insufficient currency cannot buy expensive decoration")
	fresh.value.inventory = {"mineral_4": 1, "fungal_3": 1, "botanical_3": 1}
	var original_inventory: Dictionary = fresh.value.inventory.duplicate(true)
	check(not fresh_progression.craft("eclipse_charm").ok and fresh.value.inventory == original_inventory, "Locked recipe consumes nothing even with materials")
	fresh.value.offerings = {"eclipse_charm": 1}
	check(not fresh_progression.summon("nyx").ok and fresh.value.offerings.eclipse_charm == 1, "Discovery prerequisite consumes nothing")
	print("MOONBURROW TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
