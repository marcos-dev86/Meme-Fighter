class_name InputActions
extends RefCounted
## Nomes das ações lógicas de entrada. O gameplay só conhece estes nomes;
## teclado, controle e (Fase 12) toque são apenas formas de dispará-los.
## Os mapeamentos padrão ficam no InputMap do project.godot
## (gerados por tools/dev/generate_input_map.gd).

## Ações por jogador. O nome real é "p1_<base>" ou "p2_<base>".
const PLAYER_BASES: Array[StringName] = [
	&"move_left", &"move_right", &"move_up", &"move_down", &"jump",
	&"attack_light", &"attack_heavy", &"special", &"block", &"charge",
	&"dash", &"use_item",
]

## Ações compartilhadas (menus, mundo, depuração).
const INTERACT := &"interact"
const PAUSE := &"pause"
const DEBUG_PERF := &"debug_perf"
const SHARED: Array[StringName] = [INTERACT, PAUSE, DEBUG_PERF]

const MAX_PLAYERS := 2
## Luta de um jogador só: WASD e setas juntos, FLASH J, FORTE K, SUPER L, AURA U, ITEM E.
const SOLO_PREFIX := &"solo"


static func action(player: int, base: StringName) -> StringName:
	assert(player >= 1 and player <= MAX_PLAYERS, "player deve ser 1 ou 2")
	return StringName("p%d_%s" % [player, base])


static func solo_action(base: StringName) -> StringName:
	return StringName("%s_%s" % [SOLO_PREFIX, base])


static func all_actions() -> Array[StringName]:
	var result: Array[StringName] = []
	for player in range(1, MAX_PLAYERS + 1):
		for base in PLAYER_BASES:
			result.append(action(player, base))
	for base in PLAYER_BASES:
		result.append(solo_action(base))
	result.append_array(SHARED)
	return result
