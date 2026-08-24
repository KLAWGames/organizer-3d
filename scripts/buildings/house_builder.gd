class_name HouseBuilder
extends RefCounted

const WALL_COLOR := Color(0.78, 0.74, 0.68)
const FLOOR_COLOR := Color(0.55, 0.42, 0.32)
const TRIM_COLOR := Color(0.42, 0.38, 0.34)


static func build_house_01() -> RisingBuilding:
	var house := _shell(&"house_01", 8.0, 6.4, 3.0, 1.7)
	_add_prop(house, "furniture", "tableCoffee", Vector3(0.0, 0.0, 0.2), 0.0)
	_add_prop(house, "furniture", "loungeSofa", Vector3(-2.4, 0.0, 1.6), 180.0)
	_add_prop(house, "furniture", "bookcaseOpen", Vector3(3.2, 0.0, -2.4), 90.0)
	_add_prop(house, "furniture", "chairModernCushion", Vector3(1.3, 0.0, 0.6), -30.0)
	_add_prop(house, "furniture", "kitchenCabinet", Vector3(-3.2, 0.0, -2.5), 0.0)
	_add_prop(house, "furniture", "rugRectangle", Vector3(0.0, 0.0, 0.3), 0.0)

	var placements := {
		&"red_rock": Vector3(-2.1, 0.0, -1.8),
		&"lantern": Vector3(0.35, 0.42, 0.15),
		&"baseball": Vector3(2.6, 0.0, 1.9),
		&"mug": Vector3(-0.4, 0.42, 0.35),
		&"book": Vector3(3.0, 0.0, -1.6),
		&"cardboard_box": Vector3(-3.0, 0.0, 1.8),
		&"plant": Vector3(3.3, 0.0, 2.2),
		&"plate": Vector3(0.6, 0.42, -0.25),
		&"kettle": Vector3(-2.8, 0.0, -1.9),
		&"picture_frame": Vector3(2.2, 0.0, -2.4),
		&"stool": Vector3(-1.5, 0.0, 2.0),
		&"bowl": Vector3(-0.2, 0.42, -0.4),
		&"candle": Vector3(1.8, 0.0, -1.2),
		&"telephone": Vector3(-3.1, 0.0, 0.4),
		&"toaster": Vector3(-3.0, 0.0, -1.2),
	}
	for id in placements:
		_add_item(house, id, placements[id])
	return house


static func build_house_02() -> RisingBuilding:
	var house := _shell(&"house_02", 5.4, 5.4, 2.8, 1.6)
	_add_prop(house, "furniture", "tableCoffee", Vector3(0.0, 0.0, 0.0), 0.0)
	_add_poster(house, Vector3(0.0, 1.5, -2.62))
	return house


static func _shell(id: StringName, width: float, depth: float, height: float, door_width: float) -> RisingBuilding:
	var house := RisingBuilding.new()
	house.building_id = id
	house.name = String(id)
	house.rise_height = height + 0.6
	var layer := GameState.render_layer_for_building(id)
	var wall_mat := _make_material(WALL_COLOR)
	var floor_mat := _make_material(FLOOR_COLOR)
	var trim_mat := _make_material(TRIM_COLOR)

	_add_box(house, "Floor", Vector3(width, 0.12, depth), Vector3(0.0, -0.06, 0.0), floor_mat, layer, true)
	# Back, left, right walls
	_add_box(house, "WallBack", Vector3(width, height, 0.16), Vector3(0.0, height * 0.5, -depth * 0.5), wall_mat, layer, true)
	_add_box(house, "WallLeft", Vector3(0.16, height, depth), Vector3(-width * 0.5, height * 0.5, 0.0), wall_mat, layer, true)
	_add_box(house, "WallRight", Vector3(0.16, height, depth), Vector3(width * 0.5, height * 0.5, 0.0), wall_mat, layer, true)
	# Front wall split around a door
	var side := (width - door_width) * 0.5
	_add_box(house, "WallFrontL", Vector3(side, height, 0.16), Vector3(-(door_width + side) * 0.5, height * 0.5, depth * 0.5), wall_mat, layer, true)
	_add_box(house, "WallFrontR", Vector3(side, height, 0.16), Vector3((door_width + side) * 0.5, height * 0.5, depth * 0.5), wall_mat, layer, true)
	_add_box(house, "Lintel", Vector3(door_width, 0.35, 0.16), Vector3(0.0, height - 0.18, depth * 0.5), trim_mat, layer, true)

	house.register_shell(house.get_node("WallBack") as MeshInstance3D, wall_mat)
	house.register_shell(house.get_node("WallLeft") as MeshInstance3D, wall_mat)
	house.register_shell(house.get_node("WallRight") as MeshInstance3D, wall_mat)
	house.register_shell(house.get_node("WallFrontL") as MeshInstance3D, wall_mat)
	house.register_shell(house.get_node("WallFrontR") as MeshInstance3D, wall_mat)

	var zone := InteriorZone.new()
	zone.name = "InteriorZone"
	zone.building_id = id
	var zone_shape := CollisionShape3D.new()
	var zone_box := BoxShape3D.new()
	zone_box.size = Vector3(width - 0.4, height - 0.2, depth - 0.4)
	zone_shape.shape = zone_box
	zone_shape.position = Vector3(0.0, height * 0.5, 0.0)
	zone.add_child(zone_shape)
	house.add_child(zone)
	return house


static func _add_box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, material: Material, layer: int, collide: bool) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = pos
	mesh_instance.material_override = material
	mesh_instance.layers = 1 << (layer - 1)
	parent.add_child(mesh_instance)
	if collide:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
		mesh_instance.add_child(body)
	return mesh_instance


static func _add_prop(house: RisingBuilding, pack: String, model: String, pos: Vector3, yaw_degrees: float) -> void:
	var layer := GameState.render_layer_for_building(house.building_id)
	var node := KenneyLoader.instantiate(pack, model)
	if node == null:
		var fallback := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.8, 0.4, 0.8)
		fallback.mesh = box
		var mat := _make_material(Color(0.5, 0.42, 0.34))
		fallback.material_override = mat
		node = fallback
	node.position = pos
	node.rotation_degrees.y = yaw_degrees
	ItemVisual.set_layers(node, layer)
	house.add_child(node)


static func _add_item(house: RisingBuilding, id: StringName, pos: Vector3) -> void:
	var item := WorldItem.new()
	item.definition = ItemCatalog.get_item(id)
	item.render_layer = GameState.render_layer_for_building(house.building_id)
	item.position = pos
	house.add_child(item)


static func _add_poster(house: RisingBuilding, pos: Vector3) -> void:
	var layer := GameState.render_layer_for_building(house.building_id)
	var poster := MeshInstance3D.new()
	poster.name = "Poster"
	var quad := QuadMesh.new()
	quad.size = Vector2(1.4, 0.9)
	poster.mesh = quad
	poster.position = pos
	var image := Image.create(256, 160, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.86, 0.8, 0.62))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.86, 0.8, 0.62)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	poster.material_override = mat
	poster.layers = 1 << (layer - 1)
	house.add_child(poster)

	var label := Label3D.new()
	label.text = "RECIPE\n??? + ???\n= ???"
	label.font_size = 42
	label.modulate = Color(0.2, 0.14, 0.1)
	label.position = pos + Vector3(0.0, 0.0, 0.02)
	label.layers = 1 << (layer - 1)
	house.add_child(label)


static func _make_material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	return mat
