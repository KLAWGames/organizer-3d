class_name HUD
extends CanvasLayer

var _prompt: Label
var _toast: Label
var _slot_label: Label
var _toast_time: float = 0.0


func _ready() -> void:
	layer = 10
	_build()
	Inventory.changed.connect(_refresh_slots)
	Inventory.pickup_failed.connect(_refresh_slots)
	GameState.toasted.connect(_on_toast)
	_refresh_slots()


func _process(delta: float) -> void:
	var player := GameState.player
	if player != null and player.has_method("get_prompt"):
		_prompt.text = player.get_prompt()
	if _toast_time > 0.0:
		_toast_time -= delta
		if _toast_time <= 0.0:
			_toast.text = ""


func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var cross := ColorRect.new()
	cross.color = Color(1, 1, 1, 0.75)
	cross.size = Vector2(10, 2)
	cross.position = Vector2(-5, -1)
	cross.set_anchors_preset(Control.PRESET_CENTER)
	root.add_child(cross)
	var cross_v := ColorRect.new()
	cross_v.color = Color(1, 1, 1, 0.75)
	cross_v.size = Vector2(2, 10)
	cross_v.position = Vector2(-1, -5)
	cross_v.set_anchors_preset(Control.PRESET_CENTER)
	root.add_child(cross_v)

	_prompt = Label.new()
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.position = Vector2(0, -96)
	_prompt.size = Vector2(640, 32)
	_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_left = -320
	_prompt.offset_right = 320
	_prompt.offset_top = -96
	_prompt.offset_bottom = -64
	root.add_child(_prompt)

	_toast = Label.new()
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_left = -320
	_toast.offset_right = 320
	_toast.offset_top = 28
	_toast.offset_bottom = 60
	root.add_child(_toast)

	var slot := ColorRect.new()
	slot.color = Color(0.08, 0.09, 0.1, 0.72)
	slot.custom_minimum_size = Vector2(88, 88)
	slot.position = Vector2(24, 24)
	slot.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	slot.offset_left = 24
	slot.offset_top = -112
	slot.offset_right = 112
	slot.offset_bottom = -24
	root.add_child(slot)

	var border := ReferenceRect.new()
	border.border_color = Color(0.85, 0.82, 0.7)
	border.editor_only = false
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	slot.add_child(border)

	_slot_label = Label.new()
	_slot_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_slot_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_slot_label.add_theme_font_size_override("font_size", 12)
	slot.add_child(_slot_label)

	var hint := Label.new()
	hint.text = "WASD move  ·  mouse look  ·  E / click interact  ·  Q drop  ·  Esc mouse"
	hint.modulate = Color(1, 1, 1, 0.55)
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_left = 130
	hint.offset_top = -28
	hint.offset_right = -16
	hint.offset_bottom = -8
	root.add_child(hint)


func _refresh_slots() -> void:
	var held := Inventory.first_held()
	if held == null:
		_slot_label.text = "empty"
	else:
		_slot_label.text = held.display_name


func _on_toast(text: String) -> void:
	_toast.text = text
	_toast_time = 2.4
