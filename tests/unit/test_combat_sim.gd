extends TestCase
## Comportamento do combate, simulado passo a passo a 60 Hz sem interface.

const STEP := 1.0 / 60.0

var _hits: Array[HitResult] = []


func before_each() -> void:
	_hits = []


func test_round_intro_then_fight() -> void:
	var sim := _sim()
	check_eq(sim.phase, BattleSim.INTRO, "começa na introdução")
	check_near(sim.fighters[0].position.x, 200.0, 0.01, "posição do jogador")
	check_near(sim.fighters[1].position.x, 900.0, 0.01, "posição do adversário")
	check_near(sim.fighters[0].feet().y, 600.0, 0.01, "pés no chão do cenário 1")
	sim.command(0, &"flash")
	check(sim.fighters[0].attack == null, "sem golpe na introdução")
	_run(sim, 1.5)
	check_eq(sim.phase, BattleSim.FIGHT, "vai para a luta")


func test_walk_jump_and_bounds() -> void:
	var sim := _fight()
	var player := sim.fighters[0]
	sim.set_held(0, false, true, false)
	_run(sim, 0.5)
	check_near(player.position.x, 200.0 + 4.0 * 30, 4.1, "anda 4 px por quadro de 60 Hz")
	check_eq(player.state, &"walk", "estado andando")
	sim.set_held(0, true, false, false)
	_run(sim, 4.0)
	check_near(player.position.x, 50.0, 0.01, "limite esquerdo")
	sim.set_held(0, false, false, false)
	sim.command(0, &"jump")
	_run(sim, 0.2)
	check(not player.grounded and player.position.y < player.ground_y, "pulo sai do chão")
	sim.command(0, &"jump")
	_run(sim, 1.0)
	check(player.grounded and is_equal_approx(player.position.y, player.ground_y), "volta ao chão")


func test_frame_rate_independence() -> void:
	var slow := _fight()
	var fast := _fight()
	slow.set_held(0, false, true, false)
	fast.set_held(0, false, true, false)
	for i in 30:
		slow.step(1.0 / 30.0, 1.0 / 30.0)
	for i in 144:
		fast.step(1.0 / 144.0, 1.0 / 144.0)
	check_near(slow.fighters[0].position.x, fast.fighters[0].position.x, 4.0, "30 e 144 Hz andam o mesmo")


func test_dash_and_cooldown() -> void:
	var sim := _fight()
	var player := sim.fighters[0]
	sim.command(0, &"dash_right")
	_run(sim, 0.18)
	check_near(player.position.x, 200.0 + 16.0 * 11, 17.0, "distância do dash")
	var after := player.position.x
	sim.command(0, &"dash_right")
	check(player.dash_time <= 0.0, "recarga do dash")
	_run(sim, 0.3)
	check_near(player.position.x, after, 0.01, "parado durante a recarga")
	sim.command(0, &"dash_right")
	check(player.dash_time > 0.0, "dash de novo após a recarga")


func test_attack_hits_once_only_in_active_phase() -> void:
	var sim := _fight()
	_close_in(sim)
	sim.command(0, &"flash")
	_run(sim, 0.07)
	check(_hits.is_empty(), "nada no início do golpe")
	_run(sim, 0.4)
	check_eq(_hits.size(), 1, "um golpe acerta uma vez")
	check_near(sim.fighters[0].energy, 8.0, 0.001, "energia do FLASH")
	var dealt := _hits[0].dealt
	var base := sim.fighters[0].flash_damage
	var low := base * 0.85 - 0.01
	var high := base * 1.15 * (1.75 if _hits[0].kind == &"crit" else 1.0) + 0.01
	check(dealt >= low and dealt <= high, "dano na faixa (%f)" % dealt)
	check_near(sim.fighters[1].health, sim.fighters[1].max_health - dealt, 0.001, "vida")


func test_no_hit_out_of_range_or_invulnerable() -> void:
	var sim := _fight()
	sim.command(0, &"strong")
	_run(sim, 1.0)
	check(_hits.is_empty(), "longe não acerta")
	_close_in(sim)
	sim.fighters[1].invulnerable = 2.0
	sim.command(0, &"strong")
	_run(sim, 1.0)
	check(_hits.is_empty(), "invulnerável não apanha")
	check_near(sim.fighters[1].health, sim.fighters[1].max_health, 0.001, "vida intacta")


func test_block_costs_energy_and_reduces_damage() -> void:
	var sim := _fight()
	_close_in(sim)
	var foe := sim.fighters[1]
	foe.energy = 50.0
	sim.set_held(1, false, false, true)
	_run(sim, 0.05)
	sim.command(0, &"strong")
	_run(sim, 0.8)
	check_eq(_hits.size(), 1, "contato com o escudo")
	check(_hits[0].blocked and _hits[0].kind == &"block", "bloqueado")
	check_near(foe.energy, 30.0, 0.001, "custa 20 de energia")
	var base := sim.fighters[0].strong_damage
	check(_hits[0].dealt <= base * 1.1 * 1.75 * 0.2 + 0.01, "80% a menos")
	foe.energy = 10.0
	sim.command(0, &"strong")
	_run(sim, 0.8)
	check(not _hits[1].blocked, "sem energia o escudo não segura")


func test_ultimate_needs_and_spends_energy() -> void:
	var sim := _fight()
	_close_in(sim)
	var player := sim.fighters[0]
	player.energy = 99.0
	sim.command(0, &"ultimate")
	check(player.attack == null, "sem energia cheia não sai")
	player.energy = 100.0
	sim.command(0, &"ultimate")
	check_eq(player.attack_id(), &"ultimate", "SUPER")
	check_near(player.energy, 0.0, 0.001, "gasta tudo")
	_run(sim, 1.0)
	check_eq(_hits.size(), 1, "um acerto")
	check_near(player.energy, 0.0, 0.001, "SUPER não devolve energia")


func test_aura_charges_only_while_held() -> void:
	var sim := _fight()
	var player := sim.fighters[0]
	_run(sim, 0.5)
	check_near(player.energy, 0.0, 0.001, "sem recarga passiva")
	sim.command(0, &"charge", true)
	_run(sim, 0.5)
	check_near(player.energy, 45.0, 2.0, "90 por segundo")
	sim.command(0, &"flash")
	check(player.attack == null, "carregando não ataca")
	sim.command(0, &"charge", false)
	var stopped := player.energy
	_run(sim, 0.5)
	check_near(player.energy, stopped, 0.001, "soltou, parou")


func test_status_effects() -> void:
	var sim := _fight()
	var foe := sim.fighters[1]
	foe.apply_status(&"burn", 2.0)
	_run(sim, 1.0)
	check_near(foe.health, foe.max_health - 4.5, 0.2, "queimadura 4,5 por segundo")
	foe.apply_status(&"stun", 0.5)
	check(not foe.can_act(), "atordoado não age")
	_run(sim, 0.6)
	check(foe.can_act(), "atordoamento passa")
	var player := sim.fighters[0]
	player.apply_status(&"freeze", 5.0)
	check(not player.can_dash(), "congelado não dá dash")
	var before := player.position.x
	sim.set_held(0, false, true, false)
	_run(sim, 0.5)
	check_near(player.position.x - before, 4.0 * 0.45 * 30, 2.0, "congelado anda a 45%")


func test_ko_rounds_and_match_end() -> void:
	var sim := _fight()
	for expected_round: int in [1, 2]:
		check_eq(sim.round_number, expected_round, "número do round")
		_close_in(sim)
		sim.fighters[1].health = 1.0
		sim.command(0, &"flash")
		_run(sim, 0.4)
		check(sim.fighters[1].is_ko and sim.fighters[1].state == &"ko", "nocaute")
		check_eq(sim.fighters[0].rounds_won, expected_round, "round contado uma vez")
		_run(sim, 2.0)
		if expected_round == 1:
			check_near(sim.fighters[1].health, sim.fighters[1].max_health, 0.001, "vida reiniciada")
			check_near(sim.fighters[1].position.x, 900.0, 0.01, "posição reiniciada")
			_run(sim, 1.5)
	check_eq(sim.phase, BattleSim.MATCH_END, "fim da partida")
	check_eq(sim.winner, 0, "jogador venceu")
	check(sim.tally.finished_with_ultimate() == false and sim.tally.rounds_lost() == 0, "placar")


func test_time_up_uses_health() -> void:
	var sim := _fight()
	sim.fighters[0].health -= 5.0
	sim.time_left = 0.05
	_run(sim, 0.1)
	check_eq(sim.phase, BattleSim.ROUND_END, "tempo esgotado encerra")
	check_eq(sim.fighters[1].rounds_won, 1, "mais vida vence")


func test_phase_two_only_for_boss_opponent() -> void:
	var setup := BattleModes.boss(&"dogge", "boss_gelo")
	var sim := _make(setup)
	_run(sim, 1.5)
	var boss := sim.fighters[1]
	if not boss.def.has_phases:
		check(false, "chefe do gelo deveria ter fases")
		return
	var strong := boss.strong_damage
	boss.health = boss.max_health * 0.4
	_run(sim, 0.02)
	check_eq(boss.phase, 2, "fase 2")
	check_near(boss.strong_damage, strong * 1.25, 0.001, "mais forte")
	boss.reset_for_round(900.0, 600.0, -1)
	check_near(boss.strong_damage, strong, 0.001, "fase desfeita no round seguinte")


func test_no_phase_two_between_two_players() -> void:
	var sim := _make(BattleModes.versus(&"dogge", &"soldier", 1, false, &"medium"))
	_run(sim, 1.5)
	var second := sim.fighters[1]
	check(second.def.has_phases, "soldado tem fases contra a CPU")
	second.health = second.max_health * 0.4
	_run(sim, 0.02)
	check_eq(second.phase, 1, "sem fase 2 entre dois jogadores")


func test_difficulty_scales_only_cpu() -> void:
	var setup := BattleModes.versus(&"dogge", &"gadigago", 1, true, &"hardcore")
	var sim := _make(setup)
	var base := CombatLibrary.fighter(&"gadigago")
	check_near(sim.fighters[1].max_health, roundf(base.max_health * 1.5), 0.001, "vida da CPU")
	check_near(sim.fighters[1].flash_damage, base.flash_damage * 1.4, 0.001, "dano da CPU")
	check_near(sim.fighters[0].flash_damage, CombatLibrary.fighter(&"dogge").flash_damage, 0.001, "jogador igual")


func test_two_humans_receive_commands() -> void:
	var sim := _fight()
	sim.command(1, &"flash")
	check(sim.fighters[1].attack != null, "2º jogador ataca")
	sim.set_held(1, true, false, false)
	_run(sim, 1.0)
	check(sim.fighters[1].position.x < 900.0, "2º jogador anda")


func test_cpu_fights_to_the_end_at_every_level() -> void:
	for level in DifficultyTable.LEVELS:
		var setup := BattleModes.versus(&"gadigago", &"ninja", 1, true, level)
		setup.player_items = [&"w_bomb", &"potion_hp_s"]
		setup.opponent_items = [&"health_potion", &"chili"]
		var sim := _make(setup)
		sim.brains[0] = CpuBrain.new(&"medium", sim.rng)
		var steps := 0
		var inside := true
		while sim.phase != BattleSim.MATCH_END and steps < 60 * 900:
			sim.step(STEP, STEP)
			steps += 1
			for fighter in sim.fighters:
				inside = inside and fighter.position.x > -40.0 and fighter.position.x < 1320.0
		check_eq(sim.phase, BattleSim.MATCH_END, "CPU x CPU termina (%s)" % level)
		check(inside, "ninguém sai da arena (%s)" % level)
		check(not _hits.is_empty(), "houve golpes (%s)" % level)


func _sim() -> BattleSim:
	return _make(BattleModes.versus(&"dogge", &"gadigago", 1, false, &"medium"))


func _make(setup: BattleSetup) -> BattleSim:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	var sim := BattleSim.new(setup, Vector2(0.75, 0.75), rng)
	sim.hit_landed.connect(func(result: HitResult) -> void: _hits.append(result))
	sim.start()
	return sim


func _fight() -> BattleSim:
	var sim := _sim()
	_run(sim, 1.45)
	return sim


func _close_in(sim: BattleSim) -> void:
	var player := sim.fighters[0]
	var foe := sim.fighters[1]
	player.position.x = 500.0
	foe.position.x = player.hurtbox().end.x + 10.0 - foe.def.draw_width * CombatConfig.HURTBOX_OFFSET_RATIO
	player.facing = 1
	foe.facing = -1


func _run(sim: BattleSim, seconds: float) -> void:
	for i in roundi(seconds / STEP):
		sim.step(STEP, STEP)
