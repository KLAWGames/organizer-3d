class_name Pillar
extends Interactable

enum State { WAITING_ITEMS, READY, USED }

@export var definition: PillarDefinition

var state: State = State.READY
var deposited_ids: Array[StringName] = []

@onready var _light: MeshInstance3D = $Light
@onready var _button: MeshInstance3D = $Button


func _ready() -> void:
	super._ready()
	if definition != null and not definition.required_item_ids.is_empty():
		state = State.WAITING_ITEMS
	_refresh_light()


func get_prompt() -> String:
	match state:
		State.USED:
			return "Already used"
		State.READY:
			return "Press button"
		_:
			var remaining := _remaining_names()
			if remaining.is_empty():
				return "Press button"
			return "Needs: %s" % ", ".join(remaining)


func interact(_player: Node) -> void:
	match state:
		State.USED:
			GameState.toast("Already used")
		State.READY:
			_press()
		State.WAITING_ITEMS:
			_try_deposit()


func _try_deposit() -> void:
	var held := Inventory.first_held()
	if held == null:
		var remaining := _remaining_names()
		GameState.toast("Needs: %s" % ", ".join(remaining))
		return
	if not _needs(held.id):
		GameState.toast("It doesn't want that")
		return
	Inventory.remove_first(held.id)
	deposited_ids.append(held.id)
	GameState.toast("Deposited %s" % held.display_name)
	if _remaining_ids().is_empty():
		state = State.READY
		_refresh_light()
		GameState.toast("The light turns green")


func _press() -> void:
	state = State.USED
	_refresh_light()
	if definition != null:
		GameState.rise_building(definition.unlocks_building_id)


func _needs(id: StringName) -> bool:
	return _remaining_ids().has(id)


func _remaining_ids() -> Array[StringName]:
	var remaining: Array[StringName] = []
	if definition == null:
		return remaining
	for required_id in definition.required_item_ids:
		if not deposited_ids.has(required_id):
			remaining.append(required_id)
	return remaining


func _remaining_names() -> PackedStringArray:
	var names := PackedStringArray()
	for required_id in _remaining_ids():
		names.append(str(required_id).replace("_", " "))
	return names


func _refresh_light() -> void:
	if _light == null:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match state:
		State.WAITING_ITEMS:
			mat.albedo_color = Color(0.85, 0.12, 0.1)
			mat.emission_enabled = true
			mat.emission = Color(0.9, 0.1, 0.08)
			mat.emission_energy_multiplier = 1.4
		State.READY:
			mat.albedo_color = Color(0.2, 0.85, 0.28)
			mat.emission_enabled = true
			mat.emission = Color(0.15, 0.9, 0.25)
			mat.emission_energy_multiplier = 1.4
		State.USED:
			mat.albedo_color = Color(0.25, 0.25, 0.25)
	_light.material_override = mat
	if _button != null:
		var button_mat := StandardMaterial3D.new()
		button_mat.albedo_color = Color(0.75, 0.22, 0.2) if state != State.USED else Color(0.35, 0.35, 0.35)
		_button.material_override = button_mat
