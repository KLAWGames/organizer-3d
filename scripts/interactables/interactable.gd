class_name Interactable
extends RigidBody3D

func _ready() -> void:
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	collision_layer = 2
	collision_mask = 0


func get_prompt() -> String:
	return "Interact"


func interact(_player: Node) -> void:
	pass


func set_highlighted(on: bool) -> void:
	_apply_overlay(self, on)


func _apply_overlay(node: Node, on: bool) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var mat := mesh_instance.material_override
		if mat is ShaderMaterial:
			var shader_mat := mat as ShaderMaterial
			shader_mat.set_shader_parameter("emission_color", Vector3(1.0, 0.86, 0.28) if on else Vector3.ZERO)
			shader_mat.set_shader_parameter("emission_energy", 0.7 if on else 0.0)
		elif mat is BaseMaterial3D:
			var std := mat as BaseMaterial3D
			std.emission_enabled = on
			std.emission = Color(1.0, 0.86, 0.28)
			std.emission_energy_multiplier = 0.7 if on else 0.0
		mesh_instance.material_overlay = null
	for child in node.get_children():
		_apply_overlay(child, on)
