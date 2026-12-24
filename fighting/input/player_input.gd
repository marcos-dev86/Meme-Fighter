class_name PlayerInput
extends RefCounted
## Traduz as ações do InputMap de um lado em comandos para a luta.
## Toques únicos chegam por evento (não se perdem em quadros longos); segurar é lido a cada passo.

const DOUBLE_TAP_ACTIONS: Array[StringName] = [&"move_left", &"move_right"]
## Ação do InputMap -> comando da luta.
const PRESS_COMMANDS: Dictionary[StringName, StringName] = {
	&"jump": &"jump", &"attack_light": &"flash", &"attack_heavy": &"strong",
	&"special": &"ultimate", &"use_item": &"item",
}

var index := 0
var prefix: StringName = InputActions.SOLO_PREFIX
var _last_tap: Array[float] = [-10.0, -10.0]


func _init(side: int = 0, action_prefix: StringName = InputActions.SOLO_PREFIX) -> void:
	index = side
	prefix = action_prefix


## Devolve true quando o evento era deste jogador.
func handle(event: InputEvent, sim: BattleSim, now: float) -> bool:
	if event.is_echo():
		return false
	var used := false
	for base: StringName in PRESS_COMMANDS:
		if event.is_action_pressed(_action(base)):
			sim.command(index, PRESS_COMMANDS[base])
			used = true
	if event.is_action_pressed(_action(&"charge")):
		sim.command(index, &"charge", true)
		used = true
	elif event.is_action_released(_action(&"charge")):
		sim.command(index, &"charge", false)
		used = true
	for direction in DOUBLE_TAP_ACTIONS.size():
		if event.is_action_pressed(_action(DOUBLE_TAP_ACTIONS[direction])):
			_tap(direction, sim, now)
			used = true
	if event.is_action_pressed(_action(&"dash")):
		_dash_key(sim)
		used = true
	return used


## Estado das teclas seguradas, antes de cada passo da luta.
func poll(sim: BattleSim) -> void:
	sim.set_held(index,
		Input.is_action_pressed(_action(&"move_left")),
		Input.is_action_pressed(_action(&"move_right")),
		Input.is_action_pressed(_action(&"block")))
	# A tecla pode ter sido solta enquanto a luta estava pausada.
	if sim.fighters[index].charging and not Input.is_action_pressed(_action(&"charge")):
		sim.command(index, &"charge", false)


func forget_taps() -> void:
	_last_tap = [-10.0, -10.0]


func _tap(direction: int, sim: BattleSim, now: float) -> void:
	if now - _last_tap[direction] <= CombatConfig.DOUBLE_TAP_WINDOW:
		sim.command(index, &"dash_left" if direction == 0 else &"dash_right")
		_last_tap[direction] = -10.0
	else:
		_last_tap[direction] = now


## Tecla de dash: vai para o lado segurado; sem direção, para onde o lutador olha.
func _dash_key(sim: BattleSim) -> void:
	var direction := int(Input.is_action_pressed(_action(&"move_right"))) - int(Input.is_action_pressed(_action(&"move_left")))
	if direction == 0:
		direction = sim.fighters[index].facing
	sim.command(index, &"dash_right" if direction > 0 else &"dash_left")


func _action(base: StringName) -> StringName:
	return StringName("%s_%s" % [prefix, base])
