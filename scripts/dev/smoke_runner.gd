extends Node

var _phase: int = 0
var _phase_started_ms: int = 0
var _failed: bool = false


func _ready() -> void:
	set_process(true)
	_phase_started_ms = Time.get_ticks_msec()


func _process(_delta: float) -> void:
	match _phase:
		0:
			if Time.get_ticks_msec() - _phase_started_ms < 250:
				return
			_check_kenney()
			_pick_key()
			_interact_named("pillar_01")
			_interact_named("pillar_01")
			_phase = 1
			_phase_started_ms = Time.get_ticks_msec()
		1:
			if Time.get_ticks_msec() - _phase_started_ms < 8000:
				return
			_fill_house_1_shelf()
			_interact_named("pillar_02")
			_interact_named("pillar_02")
			_phase = 2
			_phase_started_ms = Time.get_ticks_msec()
		2:
			if Time.get_ticks_msec() - _phase_started_ms < 400:
				return
			if GameState.player != null:
				GameState.player.global_position = Vector3(0.0, 0.1, -7.5)
			_phase = 3
			_phase_started_ms = Time.get_ticks_msec()
		3:
			if Time.get_ticks_msec() - _phase_started_ms < 400:
				return
			if GameState.current_interior != &"house_01":
				_fail("Entering house 1 did not register the interior zone")
			var camera := GameState.player.get_node_or_null("Camera3D") as Camera3D
			var world_bit := 1 << (GameState.LAYER_WORLD - 1)
			if camera != null and (camera.cull_mask & world_bit) == 0:
				_fail("Town should stay visible inside a house")
			else:
				print("INTERIOR house_01")
			if GameState.player != null:
				GameState.player.global_position = Vector3(0.0, 0.1, 6.0)
			_phase = 4
			_phase_started_ms = Time.get_ticks_msec()
		4:
			if Time.get_ticks_msec() - _phase_started_ms < 2300:
				return
			if GameState.current_interior != &"":
				_fail("Leaving house 1 did not restore the town")
			_finish()


func _check_kenney() -> void:
	var lamp := KenneyLoader.instantiate("furniture", "lampRoundTable")
	var rock := KenneyLoader.instantiate("nature", "rock_smallA")
	var sofa := KenneyLoader.instantiate("furniture", "loungeSofa")
	var cat := KenneyLoader.instantiate("pets", "animal-cat")
	var car := KenneyLoader.instantiate("cars", "hatchback-sports")
	var figure := KenneyLoader.instantiate("characters", "character-male-a")
	var apple := KenneyLoader.instantiate("food", "apple")
	print("KENNEY furniture=", lamp != null and sofa != null, " nature=", rock != null, " pets=", cat != null, " cars=", car != null, " characters=", figure != null, " food=", apple != null)
	if lamp == null or rock == null or sofa == null or cat == null or car == null or figure == null or apple == null:
		_fail("Kenney models did not instance")
	for node in [lamp, rock, sofa, cat, car, figure, apple]:
		if node:
			node.free()


func _fill_house_1_shelf() -> void:
	for target in ItemCatalog.house_1_targets():
		_pick_matching(target)
		_place_matching(target)


func _pick_key() -> void:
	for node in get_tree().get_nodes_in_group("world_item"):
		var world_item := node as WorldItem
		if world_item != null and world_item.definition != null and world_item.definition.is_key:
			world_item.interact(GameState.player)
			print("PICKED key held=", Inventory.first_held() != null)
			return
	_fail("Missing starting key")


func _pick_matching(target: ItemDefinition) -> void:
	var item := _find_matching_item(target)
	if item == null:
		_fail("Missing world item %s" % target.id)
		return
	item.interact(GameState.player)
	print("PICKED ", target.id, " held=", Inventory.first_held() != null)


func _place_matching(target: ItemDefinition) -> void:
	for node in get_tree().get_nodes_in_group("shelf_slot"):
		var slot := node as ShelfSlot
		if slot == null or slot.filled or slot.required == null:
			continue
		if slot.required.matches(target):
			slot.interact(GameState.player)
			print("PLACED ", target.id)
			return
	_fail("Missing shelf slot for %s" % target.id)


func _interact_named(node_name: String) -> void:
	var node := _find_by_name(get_tree().root, node_name)
	if node == null or not (node is Interactable):
		_fail("Missing interactable %s" % node_name)
		return
	(node as Interactable).interact(GameState.player)
	print("INTERACT ", node_name)


func _find_matching_item(target: ItemDefinition) -> WorldItem:
	for node in get_tree().get_nodes_in_group("world_item"):
		var world_item := node as WorldItem
		if world_item != null and world_item.definition != null and world_item.definition.matches(target):
			return world_item
	return null


func _find_by_name(node: Node, node_name: String) -> Node:
	if node.name == node_name:
		return node
	for child in node.get_children():
		var found := _find_by_name(child, node_name)
		if found != null:
			return found
	return null


func _fail(message: String) -> void:
	push_error("SMOKE FAIL: " + message)
	print("SMOKE FAIL: " + message)
	_failed = true


func _finish() -> void:
	var house_2: Node = GameState.buildings.get(&"house_02")
	if house_2 == null:
		_fail("House 2 was not registered")
	elif (house_2 as Node3D).position.y < -0.5:
		_fail("House 2 did not rise, y=%s" % (house_2 as Node3D).position.y)
	var held := Inventory.first_held()
	if held != null:
		_fail("Inventory should be empty after unlocking pillar 2, held=%s" % held.id)
	if _failed:
		print("SMOKE FAILED")
		get_tree().quit(1)
	else:
		print("SMOKE PASSED")
		get_tree().quit(0)
