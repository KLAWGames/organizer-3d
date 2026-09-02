class_name HUD
extends CanvasLayer

var _prompt: Label
var _prompt_panel: PanelContainer
var _toast: Label
var _toast_panel: PanelContainer
var _slot_label: Label
var _toast_time: float = 0.0
var _power_bg: ColorRect
var _power_fill: ColorRect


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
	_prompt_panel.visible = not _prompt.text.is_empty()
	_refresh_throw_ui(player)
	if _toast_time > 0.0:
		_toast_time -= delta
		if _toast_time <= 0.0:
			_toast.text = ""
			_toast_panel.visible = false


func _ignore_mouse(control: Control) -> void:
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _style_label(label: Label, size: int) -> void:
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color(0.99, 0.96, 0.88))
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03, 1.0))
	label.add_theme_constant_override("outline_size", 10)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_constant_override("shadow_outline_size", 4)


func _dark_panel() -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.07, 0.06, 0.05, 0.88)
	box.border_color = Color(0.18, 0.16, 0.13, 0.95)
	box.set_border_width_all(1)
	box.set_corner_radius_all(8)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box


func _make_banner(anchor: Control.LayoutPreset, left: float, top: float, right: float, bottom: float, font_size: int) -> Dictionary:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(anchor)
	panel.offset_left = left
	panel.offset_top = top
	panel.offset_right = right
	panel.offset_bottom = bottom
	panel.add_theme_stylebox_override("panel", _dark_panel())
	panel.visible = false
	_ignore_mouse(panel)
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(label, font_size)
	_ignore_mouse(label)
	panel.add_child(label)
	return {"panel": panel, "label": label}


func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ignore_mouse(root)
	add_child(root)

	_add_crosshair(root, Color(0.05, 0.05, 0.05, 0.9), 14, 4)
	_add_crosshair(root, Color(1.0, 0.96, 0.82, 0.95), 10, 2)

	var prompt := _make_banner(Control.PRESET_CENTER_BOTTOM, -280, -132, 280, -80, 22)
	_prompt_panel = prompt.panel
	_prompt = prompt.label
	root.add_child(_prompt_panel)

	var toast := _make_banner(Control.PRESET_CENTER_TOP, -280, 22, 280, 74, 20)
	_toast_panel = toast.panel
	_toast = toast.label
	root.add_child(_toast_panel)

	var slot := ColorRect.new()
	slot.color = Color(0.07, 0.06, 0.05, 0.9)
	slot.custom_minimum_size = Vector2(128, 128)
	slot.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	slot.offset_left = 20
	slot.offset_top = -148
	slot.offset_right = 148
	slot.offset_bottom = -20
	_ignore_mouse(slot)
	root.add_child(slot)

	var border := ReferenceRect.new()
	border.border_color = Color(0.93, 0.86, 0.62)
	border.editor_only = false
	border.border_width = 2
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ignore_mouse(border)
	slot.add_child(border)

	_slot_label = Label.new()
	_slot_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_slot_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_slot_label.offset_left = 8
	_slot_label.offset_top = 8
	_slot_label.offset_right = -8
	_slot_label.offset_bottom = -8
	_style_label(_slot_label, 18)
	_ignore_mouse(_slot_label)
	slot.add_child(_slot_label)

	var hint_bar := ColorRect.new()
	hint_bar.color = Color(0.06, 0.05, 0.04, 0.82)
	hint_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint_bar.offset_left = 160
	hint_bar.offset_top = -36
	hint_bar.offset_right = -16
	hint_bar.offset_bottom = -8
	_ignore_mouse(hint_bar)
	root.add_child(hint_bar)

	var hint := Label.new()
	hint.text = "Click the window to look  ·  WASD move  ·  E interact  ·  hold Q throw  ·  hold F inspect  ·  hold Shift zoom  ·  Esc mouse"
	hint.set_anchors_preset(Control.PRESET_FULL_RECT)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.offset_left = 10
	_style_label(hint, 14)
	_ignore_mouse(hint)
	hint_bar.add_child(hint)

	_power_bg = ColorRect.new()
	_power_bg.color = Color(0.07, 0.06, 0.05, 0.88)
	_power_bg.visible = false
	_power_bg.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_power_bg.offset_left = -90
	_power_bg.offset_right = 90
	_power_bg.offset_top = -68
	_power_bg.offset_bottom = -52
	_ignore_mouse(_power_bg)
	root.add_child(_power_bg)
	_power_fill = ColorRect.new()
	_power_fill.color = Color(0.95, 0.62, 0.18, 0.95)
	_power_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	_power_fill.offset_right = -180
	_ignore_mouse(_power_fill)
	_power_bg.add_child(_power_fill)


func _add_crosshair(root: Control, color: Color, width: float, height: float) -> void:
	var cross := ColorRect.new()
	cross.color = color
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.offset_left = -width * 0.5
	cross.offset_right = width * 0.5
	cross.offset_top = -height * 0.5
	cross.offset_bottom = height * 0.5
	_ignore_mouse(cross)
	root.add_child(cross)
	var cross_v := ColorRect.new()
	cross_v.color = color
	cross_v.set_anchors_preset(Control.PRESET_CENTER)
	cross_v.offset_left = -height * 0.5
	cross_v.offset_right = height * 0.5
	cross_v.offset_top = -width * 0.5
	cross_v.offset_bottom = width * 0.5
	_ignore_mouse(cross_v)
	root.add_child(cross_v)


func _refresh_throw_ui(player: Node) -> void:
	var aiming: bool = player != null and player.has_method("is_throw_aiming") and bool(player.is_throw_aiming())
	if _power_bg != null:
		_power_bg.visible = aiming
	if not aiming:
		return
	var power: float = player.throw_power()
	_power_fill.offset_right = -180.0 + 180.0 * power
	_power_fill.color = Color(0.95, 0.55 + power * 0.25, 0.12, 0.95)


func _refresh_slots() -> void:
	var held := Inventory.first_held()
	if held == null:
		_slot_label.text = "empty"
	else:
		_slot_label.text = held.display_name


func _on_toast(text: String) -> void:
	_toast.text = text
	_toast_panel.visible = true
	_toast_time = 2.4
