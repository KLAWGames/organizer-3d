class_name HouseBuilder
extends RefCounted

# Kenney furniture-kit tiles are 1 m in +X / -Z from a corner origin.
# Native wall height is ~1.29 m; scale so ceilings are ~3 m and the doorway fits a standing player.
const SCALE := 2.4
const SHELF_SCALE := 3.2
const COLS := 7
const ROWS := 5
const DOOR_IX := 3
const TILE := 1.0 * SCALE
const WALL_H := 1.289532 * SCALE
const PILE_COUNT := 400
const WALL_COLOR := Color(0.78, 0.74, 0.68)
const FLOOR_COLOR := Color(0.55, 0.42, 0.32)
const BOOKCASE_W := 0.4
const BOOKCASE_SHELF_Y := 0.37
const BOOKCASE_SHELF_Z := -0.12


static func room_width() -> float:
	return float(COLS) * TILE


static func room_depth() -> float:
	return float(ROWS) * TILE


static func build_house_01() -> RisingBuilding:
	return _build(&"house_01", ItemCatalog.house_1_targets(), 101, true, false)


static func build_house_02() -> RisingBuilding:
	return _build(&"house_02", ItemCatalog.house_2_targets(), 202, false, true)


static func _build(id: StringName, targets: Array[ItemDefinition], pile_seed: int, grants_key: bool, completes_slice: bool) -> RisingBuilding:
	var width := room_width()
	var depth := room_depth()
	var house := RisingBuilding.new()
	house.building_id = id
	house.name = String(id)
	house.rise_height = WALL_H + 0.6
	var layer := GameState.render_layer_for_building(id)

	_add_floors(house, layer)
	_add_walls(house, layer)
	_add_interior_props(house, layer)
	_add_shelf(house, targets, grants_key, completes_slice, layer)
	_add_zone(house, id, width, depth)

	var defs := _pile_definitions(targets, pile_seed)
	var wall_inset := 1.5
	var shelf_clear := 2.3
	house.configure_pile(
		defs,
		Vector3(0.0, 0.0, (shelf_clear - wall_inset) * 0.5),
		Vector3(width * 0.5 - wall_inset, 0.0, depth * 0.5 - (wall_inset + shelf_clear) * 0.5),
		layer,
		pile_seed
	)
	return house


static func _offset() -> Vector3:
	return Vector3(-room_width() * 0.5, 0.0, room_depth() * 0.5)


static func _kenney(ix: float, iz: float) -> Vector3:
	return _offset() + Vector3(ix * TILE, 0.0, -iz * TILE)


static func _add_floors(house: RisingBuilding, layer: int) -> void:
	for ix in COLS:
		for iz in ROWS:
			_add_module(house, "floorFull", _kenney(ix, iz), 0.0, layer, false)
	_add_box_collider(house, Vector3(room_width(), 0.24, room_depth()), Vector3(0.0, -0.10, 0.0))


static func _add_walls(house: RisingBuilding, layer: int) -> void:
	var width := room_width()
	var depth := room_depth()
	var thick := 0.42

	for ix in COLS:
		_add_module(house, "wall", _kenney(ix + 1, ROWS), 180.0, layer, true)
		if ix == DOOR_IX:
			_add_module(house, "wallDoorwayWide", _kenney(ix, 0), 0.0, layer, true)
		else:
			_add_module(house, "wall", _kenney(ix, 0), 0.0, layer, true)

	for iz in ROWS:
		var left_model := "wallWindow" if iz == 2 else "wall"
		var right_model := "wallWindow" if iz == 1 else "wall"
		_add_module(house, left_model, _kenney(0, iz + 1), -90.0, layer, true)
		_add_module(house, right_model, Vector3(width * 0.5, 0.0, _kenney(0, iz).z), 90.0, layer, true)

	_add_module(house, "wallCorner", _kenney(0, 0), 0.0, layer, true)
	_add_module(house, "wallCorner", Vector3(width * 0.5, 0.0, _kenney(0, 0).z), 90.0, layer, true)
	_add_module(house, "wallCorner", _kenney(0, ROWS), -90.0, layer, true)
	_add_module(house, "wallCorner", Vector3(width * 0.5, 0.0, _kenney(0, ROWS).z), 180.0, layer, true)

	_add_box_collider(house, Vector3(width, WALL_H, thick), Vector3(0.0, WALL_H * 0.5, -depth * 0.5 + thick * 0.5))
	_add_box_collider(house, Vector3(thick, WALL_H, depth), Vector3(-width * 0.5 + thick * 0.5, WALL_H * 0.5, 0.0))
	_add_box_collider(house, Vector3(thick, WALL_H, depth), Vector3(width * 0.5 - thick * 0.5, WALL_H * 0.5, 0.0))

	var door_pos := _kenney(DOOR_IX, 0)
	var open_left := door_pos.x + 0.08 * SCALE
	var open_right := door_pos.x + 0.92 * SCALE
	var open_top := 0.97 * SCALE
	var left_w := open_left - (-width * 0.5)
	var right_w := width * 0.5 - open_right
	var door_z := depth * 0.5 - thick * 0.5
	_add_box_collider(house, Vector3(left_w, WALL_H, thick), Vector3(-width * 0.5 + left_w * 0.5, WALL_H * 0.5, door_z))
	_add_box_collider(house, Vector3(right_w, WALL_H, thick), Vector3(width * 0.5 - right_w * 0.5, WALL_H * 0.5, door_z))
	_add_box_collider(house, Vector3(open_right - open_left, WALL_H - open_top, thick), Vector3((open_left + open_right) * 0.5, open_top + (WALL_H - open_top) * 0.5, door_z))


static func _add_interior_props(house: RisingBuilding, layer: int) -> void:
	var sofa := _add_module(house, "loungeSofa", _kenney(0.3, 1.2), 90.0, layer, false)
	if sofa != null:
		sofa.position.x = -room_width() * 0.5 + 1.1
		_add_prop_collider(house, sofa)


static func _add_shelf(house: RisingBuilding, targets: Array[ItemDefinition], grants_key: bool, completes_slice: bool, layer: int) -> void:
	var shelf := Shelf.new()
	shelf.name = "Shelf"
	shelf.grants_key = grants_key
	shelf.completes_slice = completes_slice
	house.add_child(shelf)

	var count := targets.size()
	var case_w := BOOKCASE_W * SHELF_SCALE
	var total := case_w * float(count)
	var start_x := -total * 0.5
	var back_z := -room_depth() * 0.5 + 0.25 * SHELF_SCALE

	for i in count:
		var origin := Vector3(start_x + case_w * float(i), 0.0, back_z)
		var bookcase := _add_module(house, "bookcaseOpen", origin, 0.0, layer, false, SHELF_SCALE)
		if bookcase != null:
			_add_prop_collider(house, bookcase)
		var slot := ShelfSlot.new()
		slot.name = "Slot_%d" % i
		slot.required = targets[i]
		slot.render_layer = layer
		if bookcase != null:
			slot.position = bookcase.transform * Vector3(BOOKCASE_W * 0.5, BOOKCASE_SHELF_Y, BOOKCASE_SHELF_Z)
		else:
			slot.position = origin + Vector3(case_w * 0.5, BOOKCASE_SHELF_Y * SHELF_SCALE, BOOKCASE_SHELF_Z * SHELF_SCALE)
		shelf.add_child(slot)
		shelf.register_slot(slot)


static func _add_zone(house: RisingBuilding, id: StringName, width: float, depth: float) -> void:
	var zone := InteriorZone.new()
	zone.name = "InteriorZone"
	zone.building_id = id
	var zone_shape := CollisionShape3D.new()
	var zone_box := BoxShape3D.new()
	zone_box.size = Vector3(width - 0.6, WALL_H - 0.2, depth - 0.6)
	zone_shape.shape = zone_box
	zone_shape.position = Vector3(0.0, WALL_H * 0.5, 0.0)
	zone.add_child(zone_shape)
	house.add_child(zone)


static func _pile_definitions(targets: Array[ItemDefinition], seed: int) -> Array[ItemDefinition]:
	var defs: Array[ItemDefinition] = []
	for target in targets:
		defs.append(target)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	while defs.size() < PILE_COUNT:
		defs.append(ItemCatalog.random_decoy(rng, targets))
	for i in range(defs.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := defs[i]
		defs[i] = defs[j]
		defs[j] = tmp
	return defs


static func _add_module(house: RisingBuilding, model: String, pos: Vector3, yaw_degrees: float, layer: int, as_shell: bool, module_scale: float = SCALE) -> Node3D:
	var node := KenneyLoader.instantiate("furniture", model)
	if node == null:
		var fallback := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(TILE, 0.08 if model.begins_with("floor") else WALL_H, 0.12 if model.begins_with("wall") else TILE)
		fallback.mesh = box
		var mat := StandardMaterial3D.new()
		mat.albedo_color = FLOOR_COLOR if model.begins_with("floor") else WALL_COLOR
		fallback.material_override = mat
		node = fallback
	node.position = pos
	node.scale = Vector3.ONE * module_scale
	node.rotation_degrees.y = yaw_degrees
	ItemVisual.disable_collision(node)
	ItemVisual.set_layers(node, layer)
	house.add_child(node)
	if as_shell:
		_make_wall_opaque(node)
	return node


static func _make_wall_opaque(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		var src := mesh.get_active_material(0)
		if src is BaseMaterial3D:
			var mat := (src as BaseMaterial3D).duplicate() as BaseMaterial3D
			mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
			mat.cull_mode = BaseMaterial3D.CULL_BACK
			var color := mat.albedo_color
			color.a = 1.0
			mat.albedo_color = color
			mesh.material_override = mat
	for child in node.get_children():
		_make_wall_opaque(child)


static func _add_prop_collider(house: Node3D, node: Node3D) -> void:
	var aabb := ItemVisual.aabb_in_parent(node)
	if aabb.size.length() < 0.05:
		return
	_add_box_collider(house, aabb.size, aabb.get_center())


static func _add_box_collider(parent: Node3D, size: Vector3, pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = GameState.PHYS_WORLD
	body.collision_mask = 0
	body.collision_priority = 10.0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.position = pos
	body.add_child(shape)
	parent.add_child(body)
