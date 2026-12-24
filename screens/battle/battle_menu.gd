class_name BattleMenu
extends Control
## Painel de pausa ou de fim de luta, com botões navegáveis por teclado e controle.

const ARM_DELAY := 0.6

var _buttons: Array[Button] = []


func _init() -> void:
	size = CombatConfig.ARENA_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP


## options: [[texto, Callable], ...]. Com armed_later, os botões só respondem depois de um instante,
## para quem ainda está apertando os golpes não pular a tela sem querer.
func open(title: String, lines: Array[String], options: Array[Array], armed_later: bool = false) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.02, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.03, 0.09, 0.94)
	style.border_color = HudText.GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	panel.add_child(column)
	column.add_child(_label(title, 34, HudText.GOLD))
	for line in lines:
		column.add_child(_label(line, 17, Color.WHITE))
	for option in options:
		var button := Button.new()
		button.text = str(option[0])
		button.custom_minimum_size = Vector2(340, 44)
		button.add_theme_font_size_override("font_size", 18)
		button.disabled = armed_later
		button.pressed.connect(option[1] as Callable)
		column.add_child(button)
		_buttons.append(button)
	panel.reset_size()
	panel.position = (CombatConfig.ARENA_SIZE - panel.get_combined_minimum_size()) * 0.5
	if armed_later:
		panel.position.y = CombatConfig.ARENA_SIZE.y - panel.get_combined_minimum_size().y - 28.0
		_arm.call_deferred()
	else:
		_focus_first.call_deferred()


func _arm() -> void:
	await get_tree().create_timer(ARM_DELAY, true, false, true).timeout
	for button in _buttons:
		button.disabled = false
	_focus_first()


func _focus_first() -> void:
	if not _buttons.is_empty() and _buttons[0].is_inside_tree():
		_buttons[0].grab_focus()


func _label(text: String, size_px: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	return label
