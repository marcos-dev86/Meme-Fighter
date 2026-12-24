extends SceneTree
## Gera as ações do InputMap em project.godot (seção [input]).
## Uso: godot --headless --path . --script res://tools/dev/generate_input_map.gd
## Rode de novo para regenerar; os eventos ficam editáveis em Configurações do Projeto > Mapa de Entrada.

# Um jogador: WASD ou setas para mover, J/K/L para os golpes, U segura a AURA, E usa item.
const KEYS_SOLO: Dictionary = {
	"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
	"jump": [KEY_W, KEY_UP, KEY_SPACE], "attack_light": [KEY_J], "attack_heavy": [KEY_K],
	"special": [KEY_L], "block": [KEY_S, KEY_DOWN], "charge": [KEY_U], "dash": [KEY_SHIFT], "use_item": [KEY_E],
}
# Dois jogadores no mesmo teclado. Jogador 1 (WASD): F FLASH, G FORTE, H SUPER, T AURA, R item.
# Jogador 2 (setas): K/L/Ç ou o teclado numérico 1/2/3. No layout americano o "Ç" é a tecla ";".
const KEYS_P1: Dictionary = {
	"move_left": [KEY_A], "move_right": [KEY_D], "move_up": [KEY_W], "move_down": [KEY_S],
	"jump": [KEY_W, KEY_SPACE], "attack_light": [KEY_F], "attack_heavy": [KEY_G],
	"special": [KEY_H], "block": [KEY_S], "charge": [KEY_T], "dash": [KEY_SHIFT], "use_item": [KEY_R],
}
const KEYS_P2: Dictionary = {
	"move_left": [KEY_LEFT], "move_right": [KEY_RIGHT], "move_up": [KEY_UP], "move_down": [KEY_DOWN],
	"jump": [KEY_UP], "attack_light": [KEY_KP_1, KEY_K], "attack_heavy": [KEY_KP_2, KEY_L],
	"special": [KEY_KP_3, KEY_SEMICOLON], "block": [KEY_DOWN, KEY_KP_4], "charge": [KEY_KP_5, KEY_O],
	"dash": [KEY_SHIFT, KEY_KP_0], "use_item": [KEY_KP_6, KEY_P],
}
# Qual Shift: o do jogador 1 é o esquerdo, o do jogador 2 é o direito.
const SHIFT_SIDE: Dictionary = {"p1": KEY_LOCATION_LEFT, "p2": KEY_LOCATION_RIGHT}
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
	_add_set("solo", KEYS_SOLO, -1)
	_add_set("p1", KEYS_P1, 0)
	_add_set("p2", KEYS_P2, 1)
	_set_action("interact", [_key(KEY_E, -1), _pad_button(JOY_BUTTON_A, -1)])
	_set_action("pause", [_key(KEY_ESCAPE, -1), _pad_button(JOY_BUTTON_START, -1)])
	_set_action("debug_perf", [_key(KEY_F3, -1)])
	var err: Error = ProjectSettings.save()
	print("GENERATE_INPUT_MAP ", "OK" if err == OK else "ERRO %d" % err)
	quit(0 if err == OK else 1)


func _add_set(prefix: String, keys: Dictionary, device: int) -> void:
	for base: String in keys:
		var events: Array[InputEvent] = []
		for code: Key in keys[base]:
			var event := _key(code, -1)
			if code == KEY_SHIFT and SHIFT_SIDE.has(prefix):
				event.location = SHIFT_SIDE[prefix]
			events.append(event)
		if PAD_BUTTONS.has(base):
			for button: JoyButton in PAD_BUTTONS[base]:
				events.append(_pad_button(button, device))
		if PAD_AXES.has(base):
			events.append(_pad_axis(PAD_AXES[base][0], PAD_AXES[base][1], device))
		_set_action("%s_%s" % [prefix, base], events)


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
