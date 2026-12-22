extends SceneTree
## Gera as ações do InputMap em project.godot (seção [input]).
## Uso: godot --headless --path . --script res://tools/dev/generate_input_map.gd
## Rode de novo para regenerar; os eventos ficam editáveis em Configurações do Projeto > Mapa de Entrada.

# Teclado: Jogador 1 (esquerda do teclado) e Jogador 2 (setas + teclado numérico).
const KEYS_P1: Dictionary = {
	"move_left": [KEY_A], "move_right": [KEY_D], "move_up": [KEY_W], "move_down": [KEY_S],
	"jump": [KEY_W, KEY_SPACE], "attack_light": [KEY_J], "attack_heavy": [KEY_K],
	"special": [KEY_L], "block": [KEY_U], "charge": [KEY_I], "dash": [KEY_SHIFT], "use_item": [KEY_O],
}
const KEYS_P2: Dictionary = {
	"move_left": [KEY_LEFT], "move_right": [KEY_RIGHT], "move_up": [KEY_UP], "move_down": [KEY_DOWN],
	"jump": [KEY_UP], "attack_light": [KEY_KP_1], "attack_heavy": [KEY_KP_2],
	"special": [KEY_KP_3], "block": [KEY_KP_4], "charge": [KEY_KP_5], "dash": [KEY_KP_0], "use_item": [KEY_KP_6],
}
# Controle: botões por ação (mesmo mapa para os dois jogadores; o device separa quem é quem).
const PAD_BUTTONS: Dictionary = {
	"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT],
	"move_up": [JOY_BUTTON_DPAD_UP], "move_down": [JOY_BUTTON_DPAD_DOWN],
	"jump": [JOY_BUTTON_A], "attack_light": [JOY_BUTTON_X], "attack_heavy": [JOY_BUTTON_Y],
	"special": [JOY_BUTTON_RIGHT_SHOULDER], "block": [JOY_BUTTON_LEFT_SHOULDER],
	"charge": [JOY_BUTTON_B], "use_item": [JOY_BUTTON_RIGHT_STICK],
}
# Eixos: [eixo, valor]
const PAD_AXES: Dictionary = {
	"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
	"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0],
	"dash": [JOY_AXIS_TRIGGER_RIGHT, 1.0],
}


func _initialize() -> void:
	for player in [1, 2]:
		var keys: Dictionary = KEYS_P1 if player == 1 else KEYS_P2
		for base: String in keys:
			var events: Array[InputEvent] = []
			for code: Key in keys[base]:
				events.append(_key(code, -1))
			if PAD_BUTTONS.has(base):
				for button: JoyButton in PAD_BUTTONS[base]:
					events.append(_pad_button(button, player - 1))
			if PAD_AXES.has(base):
				events.append(_pad_axis(PAD_AXES[base][0], PAD_AXES[base][1], player - 1))
			_set_action("p%d_%s" % [player, base], events)
	_set_action("interact", [_key(KEY_E, -1), _pad_button(JOY_BUTTON_A, -1)])
	_set_action("pause", [_key(KEY_ESCAPE, -1), _pad_button(JOY_BUTTON_START, -1)])
	_set_action("debug_perf", [_key(KEY_F3, -1)])
	var err: Error = ProjectSettings.save()
	print("GENERATE_INPUT_MAP ", "OK" if err == OK else "ERRO %d" % err)
	quit(0 if err == OK else 1)


func _set_action(action_name: String, events: Array) -> void:
	ProjectSettings.set_setting("input/" + action_name, {"deadzone": 0.5, "events": events})


func _key(code: Key, device: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.device = device
	return event


func _pad_button(button: JoyButton, device: int) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.device = device
	return event


func _pad_axis(axis: JoyAxis, value: float, device: int) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	event.device = device
	return event
