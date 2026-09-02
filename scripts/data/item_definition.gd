class_name ItemDefinition
extends Resource

const SHELF_CELL := 0.48

@export var id: StringName
@export var display_name: String = ""
@export var mesh: Mesh
@export var scene: PackedScene
@export var kenney_pack: String = ""
@export var kenney_model: String = ""
@export var icon: Texture2D
@export var tint: Color = Color.WHITE
@export var variant: String = "classic"
@export var hue_shift: float = 0.0
@export var is_key: bool = false
@export var shelf_scale: float = 0.48


func matches(other: ItemDefinition) -> bool:
	if other == null:
		return false
	if is_key or other.is_key:
		return is_key and other.is_key
	return kenney_pack == other.kenney_pack and kenney_model == other.kenney_model and variant == other.variant
