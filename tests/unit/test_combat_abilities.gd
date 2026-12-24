extends TestCase
## Passiva de cada personagem, como no protótipo (abilities.ts).

const STEP := 1.0 / 60.0


func test_only_player_gets_it_outside_free_fights() -> void:
	var boss := _make(BattleModes.boss(&"gadigago", "boss_gelo"))
	check_near(boss.fighters[0].perks.crit_bonus, 0.18, 0.001, "jogador tem a passiva")
	check_eq(boss.fighters[1].perks.ability, &"", "chefe sem passiva")
	var free := _duel(&"gadigago", &"orc")
	check_eq(free.fighters[1].perks.ability, &"casca_grossa", "na luta livre os dois têm")


func test_stat_passives() -> void:
	var sim := _duel(&"soldier", &"ninja")
	var soldier := sim.fighters[0]
	check_near(soldier.energy, 35.0, 0.001, "começa com 35 de energia")
	check_near(soldier.shield_cost, CombatConfig.SHIELD_COST * 0.6, 0.001, "escudo mais barato")
	var ninja := sim.fighters[1]
	check_near(ninja.dash_speed, CombatLibrary.fighter(&"ninja").dash_speed * 1.15, 0.001, "dash mais rápido")
	ninja.start_dash(1)
	check_near(ninja.dash_cooldown, CombatConfig.DASH_COOLDOWN * 0.5, 0.001, "recarrega na metade")
	var orc := _duel(&"dogge", &"orc").fighters[1]
	var before := orc.health
	orc.take_hit(20.0)
	check_near(before - orc.health, 17.0, 0.001, "15% menos dano")


func test_second_wind_once_per_match() -> void:
	var dogge := _duel(&"dogge", &"gadigago").fighters[0]
	dogge.health = dogge.max_health * 0.25
	dogge.take_hit(dogge.max_health * 0.1)
	check_near(dogge.health, dogge.max_health * 0.4, 0.001, "recupera 25%")
	dogge.reset_for_round(200.0, 600.0, 1)
	dogge.health = dogge.max_health * 0.25
	dogge.take_hit(dogge.max_health * 0.1)
	check_near(dogge.health, dogge.max_health * 0.15, 0.001, "só uma vez na luta")


func test_extra_life_survives_the_knockout_once() -> void:
	var mystic := _duel(&"mystic", &"gadigago").fighters[0]
	mystic.take_hit(9999.0)
	check(not mystic.is_ko, "volta do nocaute")
	check_near(mystic.health, 1.0, 0.001, "com 1 de vida")
	check(mystic.invulnerable > 0.0, "imune por um instante")
	mystic.invulnerable = 0.0
	mystic.take_hit(9999.0)
	check(mystic.is_ko, "na segunda vez cai")


func test_immunities_blocks_and_luck() -> void:
	var tank := _duel(&"tank", &"green_dragon")
	check(not tank.fighters[0].apply_status(&"burn", 3.0), "imune a queimadura")
	check(not tank.fighters[1].apply_status(&"freeze", 3.0), "imune a congelamento")
	check(CombatLibrary.fighter(&"tank").status_immunities.find(&"burn") == -1, "o recurso não é alterado")
	var tide := _duel(&"poseidon", &"gadigago").fighters[0]
	tide.energy = 50.0
	tide.set_shield(true)
	tide.take_hit(10.0)
	check_near(tide.energy, 50.0 - tide.shield_cost + 10.0, 0.001, "bloqueio devolve energia")
	var lucky := _duel(&"troll_face", &"gadigago").fighters[0]
	lucky.perks.dodge_chance = 1.0
	check_eq(lucky.take_hit(10.0), 0.0, "desvia")
	check(lucky.perks.dodged, "marcado como desvio")
	check_near(lucky.health, lucky.max_health, 0.001, "sem dano")


func _duel(player: StringName, foe: StringName) -> BattleSim:
	return _make(BattleModes.versus(player, foe, 1, false, &"medium"))


func _make(setup: BattleSetup) -> BattleSim:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var sim := BattleSim.new(setup, Vector2(FighterLayout.aspect(setup.player_id), FighterLayout.aspect(setup.opponent_id)), rng)
	sim.start()
	for i in roundi(1.5 / STEP):
		sim.step(STEP, STEP)
	return sim
