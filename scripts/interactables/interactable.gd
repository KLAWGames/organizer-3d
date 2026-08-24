class_name Interactable
extends StaticBody3D

var _highlight_material: StandardMaterial3D


func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	_highlight_material = StandardMaterial3D.new()
	_highlight_material.albedo_color = Color(1.0, 0.92, 0.45, 0.35)
	_highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


func get_prompt() -> String:
	return "Interact"


func interact(_player: Node) -> void:
	pass


func set_highlighted(on: bool) -> void:
	_apply_overlay(self, on)


func _apply_overlay(node: Node, on: bool) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_overlay = _highlight_material if on else null
	for child in node.get_children():
		_apply_overlay(child, on)
