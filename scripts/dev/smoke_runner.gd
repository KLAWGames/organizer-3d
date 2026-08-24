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
			_interact_named("pillar_01")
			_phase = 1
			_phase_started_ms = Time.get_ticks_msec()
		1:
			if Time.get_ticks_msec() - _phase_started_ms < 2200:
				return
			_pick("red_rock")
			_interact_named("pillar_02")
			_pick("lantern")
			_interact_named("pillar_02")
			_pick("baseball")
			_interact_named("pillar_02")
			_interact_named("pillar_02")
			_phase = 2
			_phase_started_ms = Time.get_ticks_msec()
		2:
			if Time.get_ticks_msec() - _phase_started_ms < 400:
				return
			if GameState.player != null:
				GameState.player.global_position = Vector3(0.0, 0.1, -12.0)
			_phase = 3
			_phase_started_ms = Time.get_ticks_msec()
		3:
			if Time.get_ticks_msec() - _phase_started_ms < 400:
				return
			if GameState.current_interior != &"house_01":
				_fail("Entering house 1 did not black out the world")
			else:
				print("INTERIOR house_01")
			if GameState.player != null:
				GameState.player.global_position = Vector3(0.0, 0.1, 6.0)
			_phase = 4
			_phase_started_ms = Time.get_ticks_msec()
		4:
			if Time.get_ticks_msec() - _phase_started_ms < 2200:
				return
			if GameState.current_interior != &"":
				_fail("Leaving house 1 did not restore the town")
			_finish()


func _check_kenney() -> void:
	var lamp := KenneyLoader.instantiate("furniture", "lampRoundTable")
	var rock := KenneyLoader.instantiate("nature", "rock_smallA")
	var sofa := KenneyLoader.instantiate("furniture", "loungeSofa")
	print("KENNEY lampRoundTable=", lamp != null, " rock_smallA=", rock != null, " loungeSofa=", sofa != null)
	if lamp == null or rock == null or sofa == null:
		_fail("Kenney models did not instance")
	if lamp:
		lamp.free()
	if rock:
		rock.free()
	if sofa:
		sofa.free()


func _interact_named(node_name: String) -> void:
	var node := _find_by_name(get_tree().root, node_name)
	if node == null or not (node is Interactable):
		_fail("Missing interactable %s" % node_name)
		return
	(node as Interactable).interact(GameState.player)
	print("INTERACT ", node_name)


func _pick(id: String) -> void:
	var item := _find_item(id)
	if item == null:
		_fail("Missing world item %s" % id)
		return
	item.interact(GameState.player)
	print("PICKED ", id, " held=", Inventory.first_held() != null)


func _find_item(id: String) -> WorldItem:
	for node in get_tree().get_nodes_in_group("world_item"):
		var world_item := node as WorldItem
		if world_item != null and world_item.definition != null and String(world_item.definition.id) == id:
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
	if Inventory.first_held() != null:
		_fail("Inventory should be empty after deposits")
	if _failed:
		print("SMOKE FAILED")
		get_tree().quit(1)
	else:
		print("SMOKE PASSED")
		get_tree().quit(0)
