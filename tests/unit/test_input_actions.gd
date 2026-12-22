extends TestCase
## InputMap: todas as ações existem, têm eventos e os jogadores não disputam teclas.


func test_all_actions_exist_with_events() -> void:
	check_eq(InputActions.all_actions().size(), InputActions.PLAYER_BASES.size() * InputActions.MAX_PLAYERS + InputActions.SHARED.size(), "quantidade de ações")
	for action_name in InputActions.all_actions():
		check(InputMap.has_action(action_name), "ação existe: %s" % action_name)
		if InputMap.has_action(action_name):
			check(not InputMap.action_get_events(action_name).is_empty(), "ação tem eventos: %s" % action_name)


func test_action_naming() -> void:
	check_eq(InputActions.action(1, &"jump"), &"p1_jump", "nome do jogador 1")
	check_eq(InputActions.action(2, &"special"), &"p2_special", "nome do jogador 2")


func test_players_do_not_share_keyboard_keys() -> void:
	var keys_p1: Array[int] = _keyboard_keys(1)
	var keys_p2: Array[int] = _keyboard_keys(2)
	check(not keys_p1.is_empty() and not keys_p2.is_empty(), "ambos têm teclas")
	for code in keys_p1:
		check(not keys_p2.has(code), "tecla %d usada pelos dois jogadores" % code)


func test_gamepad_devices_are_per_player() -> void:
	for player in range(1, InputActions.MAX_PLAYERS + 1):
		for base in InputActions.PLAYER_BASES:
			for event in InputMap.action_get_events(InputActions.action(player, base)):
				if event is InputEventJoypadButton or event is InputEventJoypadMotion:
					check_eq(event.device, player - 1, "device do controle em %s" % InputActions.action(player, base))


func test_each_player_has_gamepad_bindings_for_core_actions() -> void:
	for base: StringName in [&"jump", &"attack_light", &"attack_heavy", &"special", &"block", &"move_left", &"move_right"]:
		var has_pad: bool = false
		for event in InputMap.action_get_events(InputActions.action(1, base)):
			has_pad = has_pad or event is InputEventJoypadButton or event is InputEventJoypadMotion
		check(has_pad, "controle mapeado para p1_%s" % base)


func test_shared_actions() -> void:
	check(InputMap.has_action(InputActions.PAUSE), "pause")
	check(InputMap.has_action(InputActions.INTERACT), "interact")
	check(InputMap.has_action(InputActions.DEBUG_PERF), "debug_perf (F3)")


func _keyboard_keys(player: int) -> Array[int]:
	var result: Array[int] = []
	for base in InputActions.PLAYER_BASES:
		for event in InputMap.action_get_events(InputActions.action(player, base)):
			if event is InputEventKey:
				result.append((event as InputEventKey).physical_keycode)
	return result
