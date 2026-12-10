extends "res://docs/art-review/keeper-pilot-v3/b3h-cosmetic-refinement/styles/contract_review.gd"

# Only historical before aliases need a special order. The corrected export
# uses ordinary cosmetics.definition.order, supported by the unchanged app.
# No runtime/save/production renderer change.
class ContactCatalog:
	extends CosmeticsCatalog
	func layers(appearance: Dictionary) -> Array[Dictionary]:
		var result := super.layers(appearance)
		for layer in result:
			if not layer.has("cosmetic_kind"): continue
			var kind: String = layer.cosmetic_kind
			var choice: Dictionary = appearance.get("cosmetics", {}).get(kind, {})
			if str(choice.get("style", "")).ends_with("__before"):
				layer.order = data.get("review_before_orders", {}).get(kind, layer.order)
		result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.order < b.order)
		return result

func _initialize() -> void:
	registry = ContactCatalog.new()
	call_deferred("run")
