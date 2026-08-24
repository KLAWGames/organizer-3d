class_name InteriorZone
extends Area3D

@export var building_id: StringName


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		GameState.enter_interior(building_id)


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		GameState.exit_interior(building_id)
