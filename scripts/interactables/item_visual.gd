class_name ItemVisual
extends RefCounted


static func make(definition: ItemDefinition, node_name: String = "Visual") -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	var kenney: Node3D = null
	if definition != null and definition.scene != null:
		kenney = definition.scene.instantiate() as Node3D
	elif definition != null and definition.kenney_pack != "" and definition.kenney_model != "":
		kenney = KenneyLoader.instantiate(definition.kenney_pack, definition.kenney_model)
	if kenney != null:
		_disable_collision(kenney)
		_tint_meshes(kenney, definition.tint)
		root.add_child(kenney)
		return root
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = _fallback_mesh(definition)
	mesh_instance.material_override = _fallback_material(definition)
	root.add_child(mesh_instance)
	return root


static func set_layers(node: Node, layer: int) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = 1 << (layer - 1)
	for child in node.get_children():
		set_layers(child, layer)


static func _fallback_mesh(definition: ItemDefinition) -> Mesh:
	if definition != null and definition.mesh != null:
		return definition.mesh
	var id := definition.id if definition != null else &""
	match id:
		&"red_rock":
			var rock := SphereMesh.new()
			rock.radius = 0.16
			rock.height = 0.22
			return rock
		&"lantern":
			var lamp := CylinderMesh.new()
			lamp.top_radius = 0.08
			lamp.bottom_radius = 0.1
			lamp.height = 0.28
			return lamp
		&"baseball":
			var ball := SphereMesh.new()
			ball.radius = 0.08
			ball.height = 0.16
			return ball
		_:
			var box := BoxMesh.new()
			box.size = Vector3(0.18, 0.18, 0.18)
			return box


static func _fallback_material(definition: ItemDefinition) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	var id := definition.id if definition != null else &""
	match id:
		&"red_rock":
			mat.albedo_color = Color(0.72, 0.16, 0.14)
		&"lantern":
			mat.albedo_color = Color(0.95, 0.78, 0.35)
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.7, 0.2)
			mat.emission_energy_multiplier = 0.6
		&"baseball":
			mat.albedo_color = Color(0.95, 0.93, 0.88)
		_:
			mat.albedo_color = definition.tint if definition != null else Color.WHITE
	if definition != null and definition.tint != Color.WHITE and id != &"red_rock":
		mat.albedo_color *= definition.tint
	return mat


static func _disable_collision(node: Node) -> void:
	if node is CollisionObject3D:
		(node as CollisionObject3D).collision_layer = 0
		(node as CollisionObject3D).collision_mask = 0
	if node is CollisionShape3D:
		(node as CollisionShape3D).disabled = true
	for child in node.get_children():
		_disable_collision(child)


static func _tint_meshes(node: Node, tint: Color) -> void:
	if tint == Color.WHITE:
		return
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		mesh_instance.material_overlay = mat
	for child in node.get_children():
		_tint_meshes(child, tint)
