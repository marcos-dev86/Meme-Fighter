extends TestCase
## A tela de luta de ponta a ponta: monta, luta, registra recompensas e encerra.

const STEP := 1.0 / 60.0
const TMP_PROFILE := "user://test_battle_profile.cfg"

var _screen: BattleScreen
var _old_path := ""
var _old_data: Dictionary = {}


func before_each() -> void:
	var profile := autoload_node("ProfileData")
	_old_path = str(profile.get("config_path"))
	_old_data = (profile.get("data") as Dictionary).duplicate(true)
	profile.set("config_path", TMP_PROFILE)
	profile.set("data", (profile.get("DEFAULTS") as Dictionary).duplicate(true))


func after_each() -> void:
	if _screen != null:
		_screen.queue_free()
		_screen = null
	var profile := autoload_node("ProfileData")
	profile.set("config_path", _old_path)
	profile.set("data", _old_data)
	DirAccess.remove_absolute(TMP_PROFILE)
	await tree.process_frame


func test_every_fighter_builds_its_animations() -> void:
	for id: StringName in CombatLibrary.FIGHTER_IDS:
		var sprites := FighterSprites.load_for(id)
		for animation: StringName in [&"idle", &"walk", &"dash", &"flash", &"strong", &"guard", &"hurt", &"ko", &"charge", &"cast", &"release", &"recover"]:
			check(sprites.frame_count(animation) > 0, "%s tem %s" % [id, animation])
		check(sprites.portrait != null, "%s tem retrato" % id)
		var walk := 0
		for i in range(1, 6):
			if FighterSprites.texture(id, "walk%d" % i) != null:
				walk += 1
		for extra: String in ["walk1_a", "walk2_a", "walk3_a", "walk4_a", "walk5_a"]:
			if FighterSprites.texture(id, extra) != null:
				walk += 1
		# O andar refeito (stride) substitui o ciclo inteiro.
		if FighterSprites.texture(id, "stride_0") != null:
			walk = FighterSprites.STRIDE_POSES.size()
		check_eq(sprites.frame_count(&"walk"), walk, "%s usa todos os passos" % id)


func test_match_runs_to_the_result_and_rewards() -> void:
	var setup := BattleModes.versus(&"dogge", &"gadigago", 1, true, &"medium")
	await _open(setup)
	var sim := _screen.sim
	var earned: Array[Dictionary] = []
	_screen.match_recorded.connect(func(result: Dictionary) -> void: earned.append(result))
	var frames := 0
	while sim.phase != BattleSim.MATCH_END and frames < 3000:
		if sim.phase == BattleSim.FIGHT:
			sim.brains[1] = null
			sim.fighters[1].position.x = sim.fighters[0].position.x + 120.0
			sim.fighters[1].health = minf(sim.fighters[1].health, 1.0)
			sim.command(0, &"flash")
		_screen.advance(STEP)
		frames += 1
	check_eq(sim.winner, 0, "o jogador venceu com golpes de verdade")
	check_eq(earned.size(), 1, "resultado registrado uma vez")
	var profile := autoload_node("ProfileData")
	check_eq(profile.call("get_stat", "fights_won"), 1, "vitória contada")
	check_eq(profile.call("get_stat", "versus_wins"), 1, "vitória no versus")
	check_eq(int(earned[0]["diamonds"]), 2, "diamantes da dificuldade média")


func test_pause_stops_the_fight() -> void:
	await _open(BattleModes.versus(&"orc", &"ninja", 2, false, &"medium"))
	var sim := _screen.sim
	for i in 120:
		_screen.advance(STEP)
	var event := InputEventAction.new()
	event.action = InputActions.PAUSE
	event.pressed = true
	_screen._unhandled_input(event)
	check(_screen.is_paused(), "pausou")
	var left := sim.time_left
	_screen._process(0.5)
	check_eq(sim.time_left, left, "relógio parado")
	_screen._unhandled_input(event)
	check(not _screen.is_paused(), "voltou")


func test_training_and_two_players_give_no_cpu_rewards() -> void:
	var setup := BattleModes.versus(&"dogge", &"gadigago", 1, false, &"medium")
	await _open(setup)
	var sim := _screen.sim
	sim.winner = 1
	var earned := BattleRewards.apply(autoload_node("ProfileData"), sim, 1, 12)
	check_eq(int(earned["diamonds"]), 0, "entre jogadores não há diamante")
	check_eq(autoload_node("ProfileData").call("get_stat", "fights_lost"), 0, "derrota do jogador 1 não entra no perfil")


func _open(setup: BattleSetup) -> void:
	_screen = (load("res://screens/battle/battle_screen.tscn") as PackedScene).instantiate() as BattleScreen
	var names: Array[String] = ["A", "B"]
	_screen.configure(setup, func(key: String) -> String: return key, "pt", names)
	tree.root.add_child(_screen)
	_screen.set_process(false)
	await tree.process_frame
