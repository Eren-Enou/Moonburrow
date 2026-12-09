class_name MoonState
extends RefCounted

const VERSION := 5
var value: Dictionary

func _init() -> void:
	value = {"version": VERSION, "dust": 0, "board": [], "inventory": {}, "offerings": {},
		"familiars": [], "new_familiars": [], "owned_decor": [], "placements": {},
		"milestones": [], "recipes": [], "tutorial": 0,
		"atelier": {"designs": [], "unlocked": [], "displays": {}, "project": "", "resident": {"visible": false, "sound": true},
			"keeper_designs": [], "portrait_displays": {}, "keeper_companions": {}, "keeper_outfits": []},
		"journal": {"done": []}, "tales": {"active": {}, "done": {}}, "atmosphere": "moonlit", "wander": {"found": [], "opened": [], "palettes": [], "notes": []},
		"settings": {"music": 0.45, "ambience": 0.25, "sfx": 0.65, "reduced_motion": false, "haptics": false}}
	value.board.resize(30)
	value.board.fill("")
