class_name BattleRewards
extends RefCounted
## O que o fim de uma partida registra no perfil (contadores, diamantes e desbloqueios).
## Treino não conta. Entre dois jogadores só a vitória do jogador 1 é registrada.

const VERSUS_DIAMONDS: Dictionary[StringName, int] = {
	&"beginner": 1, &"easy": 1, &"medium": 2, &"hard": 3, &"hardcore": 5,
}
const VERSUS_DAILY_CAP := 30
const BOSS_DIAMONDS := 3
const TOWER_UNLOCK_FLOOR := 10
const TOWER_UNLOCK := "orc"


## `profile` é o ProfileData (passado por fora para os testes). Devolve o que foi ganho.
static func apply(profile: Node, sim: BattleSim, day: int, hour: int) -> Dictionary:
	var setup := sim.setup
	var won := sim.match_won_by_player()
	var earned := {"diamonds": 0, "unlocked": [] as Array[String]}
	if setup.training:
		return earned
	if setup.is_versus_humans():
		if won:
			profile.call("add_stat", "fights_won", 1)
		return earned
	var player := sim.fighters[0]
	var hardcore := setup.kind == BattleSetup.FREE and setup.difficulty == &"hardcore"
	var updates := sim.tally.stat_updates(won, player.health / maxf(1.0, player.max_health), hardcore, hour)
	for key: String in updates["add"]:
		if int(updates["add"][key]) > 0:
			profile.call("add_stat", key, int(updates["add"][key]))
	for key: String in updates["max"]:
		profile.call("set_best_stat", key, int(updates["max"][key]))
	if won:
		profile.call("add_stat", "fights_won", 1)
		profile.call("add_stat", "win_streak", 1)
		profile.call("set_best_stat", "win_streak_best", profile.call("get_stat", "win_streak"))
		_apply_victory(profile, sim, day, earned)
	else:
		profile.call("add_stat", "fights_lost", 1)
		profile.call("set_stat", "win_streak", 0)
		if setup.kind != BattleSetup.FREE:
			profile.call("add_stat", "deaths", 1)
	return earned


static func _apply_victory(profile: Node, sim: BattleSim, day: int, earned: Dictionary) -> void:
	var setup := sim.setup
	match setup.kind:
		BattleSetup.FREE:
			profile.call("add_stat", "versus_wins", 1)
			if setup.difficulty == &"hard" or setup.difficulty == &"hardcore":
				profile.call("add_stat", "versus_hard_wins", 1)
			if setup.difficulty == &"hardcore":
				profile.call("add_stat", "versus_hardcore_wins", 1)
			_grant_daily(profile, VERSUS_DIAMONDS.get(setup.difficulty, 1), day, earned)
		BattleSetup.BOSS:
			if profile.call("record_set", "bosses", setup.boss_id):
				_grant(profile, BOSS_DIAMONDS, earned)
			if sim.tally.is_perfect():
				profile.call("add_stat", "flawless_bosses", 1)
				profile.call("add_stat", "flawless_" + setup.boss_id, 1)
			var unlock := str(BossTable.find(setup.boss_id).get("unlock", ""))
			if not unlock.is_empty():
				_unlock(profile, unlock, earned)
		BattleSetup.TOWER:
			if setup.floor_number > int(profile.call("get_stat", "tower_best")):
				profile.call("set_best_stat", "tower_best", setup.floor_number)
				_grant(profile, _floor_diamonds(setup.floor_number), earned)
			if setup.floor_number >= TOWER_UNLOCK_FLOOR:
				_unlock(profile, TOWER_UNLOCK, earned)
		BattleSetup.RIVAL:
			profile.call("add_stat", "rival_wins", 1)


static func _floor_diamonds(floor_number: int) -> int:
	if floor_number % 10 == 0:
		return 5
	return 3 if floor_number % 5 == 0 else 1


static func _grant(profile: Node, amount: int, earned: Dictionary) -> void:
	profile.call("grant_diamonds", amount)
	earned["diamonds"] = int(earned["diamonds"]) + amount


static func _grant_daily(profile: Node, amount: int, day: int, earned: Dictionary) -> void:
	if int(profile.call("get_stat", "versus_day")) != day:
		profile.call("set_stat", "versus_day", day)
		profile.call("set_stat", "versus_day_gain", 0)
	var gained := int(profile.call("get_stat", "versus_day_gain"))
	var allowed := mini(amount, VERSUS_DAILY_CAP - gained)
	if allowed <= 0:
		return
	profile.call("set_stat", "versus_day_gain", gained + allowed)
	_grant(profile, allowed, earned)


static func _unlock(profile: Node, id: String, earned: Dictionary) -> void:
	if profile.call("unlock_fighter", id):
		(earned["unlocked"] as Array[String]).append(id)
