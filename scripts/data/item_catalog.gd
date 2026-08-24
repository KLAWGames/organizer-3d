class_name ItemCatalog
extends RefCounted

static var _cache: Dictionary = {}


static func get_item(id: StringName) -> ItemDefinition:
	if _cache.has(id):
		return _cache[id]
	var path := "res://data/items/%s.tres" % String(id)
	if ResourceLoader.exists(path):
		var loaded := load(path) as ItemDefinition
		if loaded != null:
			_cache[id] = loaded
			return loaded
	var created := _make(id)
	_cache[id] = created
	return created


static func _make(id: StringName) -> ItemDefinition:
	var item := ItemDefinition.new()
	item.id = id
	item.display_name = String(id).replace("_", " ").capitalize()
	match id:
		&"red_rock":
			item.display_name = "Red rock"
			item.is_key = true
			item.kenney_pack = "nature"
			item.kenney_model = "rock_smallA"
			item.tint = Color(0.78, 0.18, 0.14)
		&"lantern":
			item.display_name = "Lantern"
			item.is_key = true
			item.kenney_pack = "furniture"
			item.kenney_model = "lampRoundTable"
		&"baseball":
			item.display_name = "Baseball"
			item.is_key = true
		&"mug":
			item.kenney_pack = "furniture"
			item.kenney_model = ""
			item.tint = Color(0.72, 0.55, 0.38)
		&"book":
			item.kenney_pack = "furniture"
			item.kenney_model = "books"
			item.tint = Color(0.35, 0.28, 0.55)
		&"cardboard_box":
			item.kenney_pack = "furniture"
			item.kenney_model = "cardboardBoxClosed"
			item.tint = Color(0.76, 0.62, 0.4)
		&"plant":
			item.kenney_pack = "furniture"
			item.kenney_model = "pottedPlant"
			item.tint = Color(0.35, 0.6, 0.32)
		&"plate":
			item.tint = Color(0.9, 0.9, 0.88)
		&"kettle":
			item.kenney_pack = "furniture"
			item.kenney_model = "kitchenCoffeeMachine"
			item.tint = Color(0.45, 0.48, 0.52)
		&"picture_frame":
			item.kenney_pack = "furniture"
			item.kenney_model = "computerScreen"
			item.tint = Color(0.55, 0.38, 0.25)
		&"stool":
			item.kenney_pack = "furniture"
			item.kenney_model = "stoolBarSquare"
			item.tint = Color(0.5, 0.36, 0.24)
		&"bowl":
			item.tint = Color(0.85, 0.7, 0.45)
		&"candle":
			item.kenney_pack = "furniture"
			item.kenney_model = "lampRoundTable"
			item.tint = Color(0.95, 0.86, 0.6)
		&"telephone":
			item.kenney_pack = "furniture"
			item.kenney_model = "televisionVintage"
			item.tint = Color(0.25, 0.25, 0.28)
		&"toaster":
			item.kenney_pack = "furniture"
			item.kenney_model = "toaster"
			item.tint = Color(0.7, 0.7, 0.72)
	return item
