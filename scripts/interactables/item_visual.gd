class_name ItemVisual
extends RefCounted

const CELL := 0.48
const ITEM_SHADER := preload("res://shaders/kenney_item.gdshader")

static var _white_tex: Texture2D


static func make(definition: ItemDefinition, node_name: String = "Visual") -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	var visual: Node3D = null
	if definition != null and definition.is_key:
		visual = _make_key_mesh(definition.tint)
	elif definition != null and definition.kenney_pack != "" and definition.kenney_model != "":
		visual = KenneyLoader.instantiate(definition.kenney_pack, definition.kenney_model)
	if visual != null:
		disable_collision(visual)
		_fit_to_cell(visual)
		var hue := definition.hue_shift if definition != null else 0.0
		_apply_colorway(visual, hue)
		root.add_child(visual)
		return root
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(CELL, CELL, CELL)
	mesh_instance.mesh = box
	mesh_instance.material_override = _fallback_material(definition.tint if definition != null else Color.WHITE)
	root.add_child(mesh_instance)
	return root


static func set_layers(node: Node, layer: int) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = 1 << (layer - 1)
	for child in node.get_children():
		set_layers(child, layer)


static func fitted_size(node: Node) -> Vector3:
	var aabb := _merged_aabb(node)
	if aabb.size == Vector3.ZERO:
		return Vector3(CELL, CELL, CELL)
	return aabb.size


static func aabb_in_parent(node: Node) -> AABB:
	return _merged_aabb(node)


static func world_aabb(node: Node) -> AABB:
	var boxes: Array[AABB] = []
	_collect_world_aabb(node, boxes)
	if boxes.is_empty():
		return AABB()
	var aabb := boxes[0]
	for i in range(1, boxes.size()):
		aabb = aabb.merge(boxes[i])
	return aabb


static func _fit_to_cell(node: Node3D) -> void:
	node.scale = Vector3.ONE
	node.position = Vector3.ZERO
	var aabb := _merged_aabb(node)
	var longest := maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z))
	if longest <= 0.0001:
		return
	node.scale = Vector3.ONE * (CELL / longest)
	aabb = _merged_aabb(node)
	node.position = Vector3(-aabb.get_center().x, -aabb.position.y, -aabb.get_center().z)


static func _merged_aabb(node: Node) -> AABB:
	var boxes: Array[AABB] = []
	_collect_aabb(node, Transform3D.IDENTITY, boxes)
	if boxes.is_empty():
		return AABB()
	var aabb := boxes[0]
	for i in range(1, boxes.size()):
		aabb = aabb.merge(boxes[i])
	return aabb


static func _collect_aabb(node: Node, parent_xform: Transform3D, boxes: Array[AABB]) -> void:
	var xform := parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	if node is MeshInstance3D:
		var local := _mesh_aabb(node as MeshInstance3D)
		if local.size.length() >= 0.0001:
			boxes.append(xform * local)
	for child in node.get_children():
		_collect_aabb(child, xform, boxes)


static func _collect_world_aabb(node: Node, boxes: Array[AABB]) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var local := _mesh_aabb(mi)
		if local.size.length() >= 0.0001:
			boxes.append(mi.global_transform * local)
	for child in node.get_children():
		_collect_world_aabb(child, boxes)


static func _mesh_aabb(mesh_instance: MeshInstance3D) -> AABB:
	var local := mesh_instance.get_aabb()
	if local.size.length() < 0.0001 and mesh_instance.mesh != null:
		local = mesh_instance.mesh.get_aabb()
	return local


static func _make_key_mesh(tint: Color) -> Node3D:
	var root := Node3D.new()
	var mat := _fallback_material(tint)
	var bow := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.03
	torus.outer_radius = 0.055
	bow.mesh = torus
	bow.material_override = mat
	bow.rotation_degrees.x = 90
	root.add_child(bow)
	var shaft := MeshInstance3D.new()
	var bar := BoxMesh.new()
	bar.size = Vector3(0.12, 0.025, 0.025)
	shaft.mesh = bar
	shaft.position.x = 0.08
	shaft.material_override = mat
	root.add_child(shaft)
	var bit := MeshInstance3D.new()
	var tooth := BoxMesh.new()
	tooth.size = Vector3(0.02, 0.04, 0.02)
	bit.mesh = tooth
	bit.position = Vector3(0.13, -0.02, 0.0)
	bit.material_override = mat
	root.add_child(bit)
	return root


static func _apply_colorway(node: Node, hue_shift: float) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var src := mesh_instance.get_active_material(0)
		var tex: Texture2D = _white_texture()
		if src is BaseMaterial3D and (src as BaseMaterial3D).albedo_texture != null:
			tex = (src as BaseMaterial3D).albedo_texture
		var mat := ShaderMaterial.new()
		mat.shader = ITEM_SHADER
		mat.set_shader_parameter("albedo_tex", tex)
		mat.set_shader_parameter("hue_shift", hue_shift)
		mat.set_shader_parameter("albedo_alpha", 1.0)
		mat.set_shader_parameter("emission_color", Vector3.ZERO)
		mat.set_shader_parameter("emission_energy", 0.0)
		mat.set_shader_parameter("hologram", false)
		mesh_instance.material_override = mat
	for child in node.get_children():
		_apply_colorway(child, hue_shift)


static func _fallback_material(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.55
	return mat


static func _white_texture() -> Texture2D:
	if _white_tex != null:
		return _white_tex
	var image := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	image.fill(Color.WHITE)
	_white_tex = ImageTexture.create_from_image(image)
	return _white_tex


static func disable_collision(node: Node) -> void:
	if node is CollisionObject3D:
		(node as CollisionObject3D).collision_layer = 0
		(node as CollisionObject3D).collision_mask = 0
	if node is CollisionShape3D:
		(node as CollisionShape3D).disabled = true
	for child in node.get_children():
		disable_collision(child)


static func _disable_collision(node: Node) -> void:
	disable_collision(node)
