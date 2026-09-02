class_name Level01
extends Node3D


func _ready() -> void:
	_build_ground()
	_build_start_table()
	_build_pillars()
	_build_houses()
	_scatter_nature()


func _build_ground() -> void:
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.name = "Ground"
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 80)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.36, 0.42, 0.28)
	mat.roughness = 1.0
	floor_mesh.material_override = mat
	floor_mesh.layers = 1 << (GameState.LAYER_WORLD - 1)
	add_child(floor_mesh)

	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(80, 0.4, 80)
	shape.shape = box
	shape.position.y = -0.2
	body.add_child(shape)
	floor_mesh.add_child(body)


func _build_start_table() -> void:
	var table := KenneyLoader.instantiate("furniture", "tableCoffee")
	if table == null:
		table = MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.9, 0.4, 0.9)
		(table as MeshInstance3D).mesh = box
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.45, 0.32, 0.22)
		(table as MeshInstance3D).material_override = mat
	table.name = "StartTable"
	table.position = Vector3(-1.8, 0.0, 2.4)
	ItemVisual.disable_collision(table)
	ItemVisual.set_layers(table, GameState.LAYER_WORLD)
	add_child(table)
	var collider := StaticBody3D.new()
	collider.collision_layer = 1
	collider.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(0.95, 0.4, 0.95)
	shape.shape = box_shape
	shape.position.y = 0.2
	collider.add_child(shape)
	table.add_child(collider)

	var key := WorldItem.spawn(ItemCatalog.make_key(), Vector3(-1.8, 0.42, 2.4), self, GameState.LAYER_WORLD, true)
	key.name = "start_key"


func _build_pillars() -> void:
	var pillar_1 := _make_pillar(&"pillar_01", &"house_01")
	pillar_1.position = Vector3(0.0, 0.0, 2.2)
	ItemVisual.set_layers(pillar_1, GameState.LAYER_WORLD)
	add_child(pillar_1)

	var pillar_2 := _make_pillar(&"pillar_02", &"house_02")
	pillar_2.position = Vector3(9.5, 0.0, -3.5)
	ItemVisual.set_layers(pillar_2, GameState.LAYER_WORLD)
	add_child(pillar_2)


func _make_pillar(id: StringName, unlocks: StringName) -> Pillar:
	var pillar := Pillar.new()
	pillar.name = String(id)
	var path := "res://data/pillars/%s.tres" % String(id)
	if ResourceLoader.exists(path):
		pillar.definition = load(path) as PillarDefinition
	else:
		var def := PillarDefinition.new()
		def.id = id
		def.unlocks_building_id = unlocks
		pillar.definition = def
	if pillar.definition != null:
		pillar.definition.unlocks_building_id = unlocks

	var column := MeshInstance3D.new()
	column.name = "Column"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.38
	cyl.bottom_radius = 0.46
	cyl.height = 1.35
	column.mesh = cyl
	column.position.y = 0.675
	var col_mat := StandardMaterial3D.new()
	col_mat.albedo_color = Color(0.55, 0.5, 0.44)
	column.material_override = col_mat
	pillar.add_child(column)

	var cap := MeshInstance3D.new()
	cap.name = "Cap"
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.5
	cap_mesh.bottom_radius = 0.5
	cap_mesh.height = 0.12
	cap.mesh = cap_mesh
	cap.position.y = 1.38
	var cap_mat := StandardMaterial3D.new()
	cap_mat.albedo_color = Color(0.45, 0.41, 0.36)
	cap.material_override = cap_mat
	pillar.add_child(cap)

	var button := MeshInstance3D.new()
	button.name = "Button"
	var btn_mesh := CylinderMesh.new()
	btn_mesh.top_radius = 0.12
	btn_mesh.bottom_radius = 0.12
	btn_mesh.height = 0.08
	button.mesh = btn_mesh
	button.position = Vector3(0.0, 1.1, 0.42)
	button.rotation_degrees.x = 90
	pillar.add_child(button)

	var light := MeshInstance3D.new()
	light.name = "Light"
	var light_mesh := SphereMesh.new()
	light_mesh.radius = 0.08
	light_mesh.height = 0.16
	light.mesh = light_mesh
	light.position = Vector3(0.0, 1.58, 0.0)
	pillar.add_child(light)

	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, 1.7, 1.0)
	collision.shape = box
	collision.position.y = 0.85
	pillar.add_child(collision)
	return pillar


func _build_houses() -> void:
	var house_1 := HouseBuilder.build_house_01()
	house_1.position = Vector3(0.0, 0.0, -12.0)
	add_child(house_1)

	var house_2 := HouseBuilder.build_house_02()
	house_2.position = Vector3(14.0, 0.0, -11.0)
	add_child(house_2)


func _scatter_nature() -> void:
	var spots := [
		Vector3(-6, 0, 6),
		Vector3(6.5, 0, 5),
		Vector3(-8, 0, -4),
		Vector3(4, 0, 10),
		Vector3(16, 0, 2),
	]
	for i in spots.size():
		var rock := KenneyLoader.instantiate("nature", "rock_largeA")
		if rock == null:
			rock = MeshInstance3D.new()
			var mesh := SphereMesh.new()
			mesh.radius = 0.35
			mesh.height = 0.4
			(rock as MeshInstance3D).mesh = mesh
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.4, 0.38, 0.34)
			(rock as MeshInstance3D).material_override = mat
		rock.position = spots[i]
		ItemVisual.set_layers(rock, GameState.LAYER_WORLD)
		add_child(rock)
