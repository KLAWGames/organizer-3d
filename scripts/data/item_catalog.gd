class_name ItemCatalog
extends RefCounted

const VARIANTS := [
	["classic", 0.0],
	["warm", 0.08],
	["golden", 0.14],
	["green", 0.30],
	["teal", 0.46],
	["blue", 0.58],
	["purple", 0.74],
	["pink", 0.88],
]

const MODELS := [
	["pets", "animal-cat", "Cat"],
	["pets", "animal-dog", "Dog"],
	["pets", "animal-fox", "Fox"],
	["pets", "animal-panda", "Panda"],
	["pets", "animal-penguin", "Penguin"],
	["pets", "animal-bunny", "Bunny"],
	["pets", "animal-lion", "Lion"],
	["pets", "animal-tiger", "Tiger"],
	["cars", "hatchback-sports", "Sports car"],
	["cars", "ambulance", "Ambulance"],
	["cars", "police", "Police car"],
	["cars", "race-future", "Racer"],
	["cars", "sedan", "Sedan"],
	["cars", "taxi", "Taxi"],
	["cars", "van", "Van"],
	["characters", "character-male-a", "Figure"],
	["characters", "character-female-a", "Figure"],
	["characters", "character-male-c", "Figure"],
	["characters", "character-male-b", "Figure"],
	["characters", "character-female-b", "Figure"],
	["food", "apple", "Apple"],
	["food", "banana", "Banana"],
	["food", "burger", "Burger"],
	["food", "broccoli", "Broccoli"],
	["food", "cake", "Cake"],
	["food", "bread", "Bread"],
	["food", "donut", "Donut"],
	["food", "pizza", "Pizza"],
	["food", "taco", "Taco"],
	["food", "cheese", "Cheese"],
]

static var _cache: Dictionary = {}


static func variant_count() -> int:
	return VARIANTS.size()


static func make(pack: String, model: String, variant_name: String, pretty: String = "") -> ItemDefinition:
	var id := StringName("%s/%s#%s" % [pack, model, variant_name])
	if _cache.has(id):
		return _cache[id]
	var shift := 0.0
	for row in VARIANTS:
		if String(row[0]) == variant_name:
			shift = float(row[1])
			break
	var item := ItemDefinition.new()
	item.id = id
	item.kenney_pack = pack
	item.kenney_model = model
	item.variant = variant_name
	item.hue_shift = shift
	item.tint = Color.from_hsv(shift, 0.55, 0.9)
	var label := pretty if pretty != "" else model.replace("-", " ").capitalize()
	item.display_name = "%s %s" % [variant_name.capitalize(), label]
	_cache[id] = item
	return item


static func make_key() -> ItemDefinition:
	var id := &"key"
	if _cache.has(id):
		return _cache[id]
	var item := ItemDefinition.new()
	item.id = id
	item.display_name = "Key"
	item.is_key = true
	item.variant = "gold"
	item.tint = Color(0.92, 0.74, 0.18)
	_cache[id] = item
	return item


static func house_1_targets() -> Array[ItemDefinition]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 101
	var none: Array[ItemDefinition] = []
	return _pick_unique(rng, 5, none)


static func house_2_targets() -> Array[ItemDefinition]:
	var rng := RandomNumberGenerator.new()
	rng.seed = 202
	return _pick_unique(rng, 6, house_1_targets())


static func random_decoy(rng: RandomNumberGenerator, avoid: Array[ItemDefinition]) -> ItemDefinition:
	for _i in 40:
		var item := _random_combo(rng)
		if not _is_avoided(item, avoid):
			return item
	return _random_combo(rng)


static func _pick_unique(rng: RandomNumberGenerator, count: int, extra_avoid: Array[ItemDefinition]) -> Array[ItemDefinition]:
	var result: Array[ItemDefinition] = []
	var guard := 0
	while result.size() < count and guard < 80:
		guard += 1
		var item := _random_combo(rng)
		if _is_avoided(item, result) or _is_avoided(item, extra_avoid):
			continue
		result.append(item)
	return result


static func _random_combo(rng: RandomNumberGenerator) -> ItemDefinition:
	var model_row: Array = MODELS[rng.randi_range(0, MODELS.size() - 1)]
	var variant_row: Array = VARIANTS[rng.randi_range(0, VARIANTS.size() - 1)]
	return make(String(model_row[0]), String(model_row[1]), String(variant_row[0]), String(model_row[2]))


static func _is_avoided(item: ItemDefinition, avoid: Array[ItemDefinition]) -> bool:
	for other in avoid:
		if item.matches(other):
			return true
	return false
