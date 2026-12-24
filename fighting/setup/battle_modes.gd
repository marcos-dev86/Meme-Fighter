class_name BattleModes
extends RefCounted
## Monta cada modo como o battleModes.ts do protótipo.

const TOWER_BOSSES: Array[StringName] = [&"ninja", &"mystic", &"green_dragon", &"ice_dragon", &"shadow_dragon"]
const TOWER_ROUND_TIME := 90.0
const TOWER_STAGES := 13


static func versus(player: StringName, opponent: StringName, stage: int, cpu: bool, difficulty: StringName) -> BattleSetup:
	var setup := BattleSetup.new()
	setup.player_id = player
	setup.opponent_id = opponent
	setup.stage = stage
	setup.opponent_is_cpu = cpu
	setup.difficulty = difficulty
	return setup


static func boss(player: StringName, boss_id: String) -> BattleSetup:
	var data := BossTable.find(boss_id)
	if data.is_empty():
		return null
	var setup := BattleSetup.new()
	setup.kind = BattleSetup.BOSS
	setup.player_id = player
	setup.boss_id = boss_id
	setup.opponent_id = data["fighter"]
	setup.stage = int(data["stage"])
	setup.hp_mult = float(data["hp"])
	setup.dmg_mult = float(data["dmg"])
	setup.title = String(data["name"])
	setup.boss_fight = true
	return setup


static func tower(player: StringName, floor_number: int, level: int, rival_wins: int) -> BattleSetup:
	var floor_index := maxi(1, floor_number)
	var setup := BattleSetup.new()
	setup.kind = BattleSetup.TOWER
	setup.player_id = player
	setup.floor_number = floor_index
	setup.opponent_id = tower_opponent(floor_index)
	setup.stage = floor_index % TOWER_STAGES + 1
	setup.rounds_to_win = 1
	setup.round_time = TOWER_ROUND_TIME
	var is_boss := is_tower_boss_floor(floor_index)
	if is_tower_rival_floor(floor_index):
		var scale := rival_scale(level, rival_wins)
		setup.hp_mult = scale.x * (1.0 + floor_index * 0.02)
		setup.dmg_mult = scale.y * (1.0 + floor_index * 0.01)
		setup.extra_procs = rival_procs(rival_wins)
		setup.title = "RIVAL"
		setup.boss_fight = true
	else:
		setup.hp_mult = 1.0 + floor_index * 0.07 + (0.5 if is_boss else 0.0)
		setup.dmg_mult = 1.0 + floor_index * 0.035 + (0.15 if is_boss else 0.0)
		setup.boss_fight = is_boss
	return setup


static func rival(player: StringName, level: int, wins: int) -> BattleSetup:
	var setup := BattleSetup.new()
	setup.kind = BattleSetup.RIVAL
	setup.player_id = player
	setup.opponent_id = &"gadigago"
	setup.stage = wins % TOWER_STAGES + 1
	var scale := rival_scale(level, wins)
	setup.hp_mult = scale.x
	setup.dmg_mult = scale.y
	setup.extra_procs = rival_procs(wins)
	setup.title = "RIVAL"
	setup.boss_fight = true
	return setup


## Missão de duelo: adversário e cenário vêm da própria missão.
static func quest(player: StringName, quest_id: String, opponent: StringName, stage: int) -> BattleSetup:
	var setup := versus(player, opponent, stage, true, &"medium")
	setup.kind = BattleSetup.QUEST
	setup.quest_id = quest_id
	return setup


static func rival_scale(level: int, wins: int) -> Vector2:
	return Vector2(1.0 + level * 0.045 + wins * 0.12, 1.0 + level * 0.02 + wins * 0.06)


static func rival_procs(wins: int) -> Array[Dictionary]:
	var procs: Array[Dictionary] = []
	if wins >= 1:
		procs.append({"kind": &"freeze", "chance": 0.2, "time": 2.0, "on": [&"flash"]})
	if wins >= 3:
		procs.append({"kind": &"poison", "chance": 0.25, "time": 5.0, "on": [&"strong"]})
	if wins >= 5:
		procs.append({"kind": &"stun", "chance": 0.18, "time": 0.9, "on": [&"strong"]})
	return procs


static func is_tower_boss_floor(floor_number: int) -> bool:
	return floor_number % 10 == 0


static func is_tower_rival_floor(floor_number: int) -> bool:
	return floor_number % 25 == 0 and floor_number % 10 != 0


static func tower_opponent(floor_number: int) -> StringName:
	if is_tower_boss_floor(floor_number):
		return TOWER_BOSSES[(floor_number / 10 - 1) % TOWER_BOSSES.size()]
	if is_tower_rival_floor(floor_number):
		return &"gadigago"
	var pool: Array[StringName] = [&"dogking", &"mystic", &"green_dragon", &"ice_dragon", &"tank"]
	if floor_number <= 4:
		pool = [&"orc", &"soldier"]
	elif floor_number <= 9:
		pool = [&"gadigago", &"soldier", &"ninja"]
	elif floor_number <= 19:
		pool = [&"soldier", &"ninja", &"tank", &"gadigago"]
	elif floor_number <= 39:
		pool = [&"tank", &"dogking", &"mystic", &"ninja"]
	return pool[int(floorf(_hash(floor_number) * pool.size()))]


## Mesmo sorteio fixo por andar do protótipo (aritmética de 32 bits).
static func _hash(n: int, salt: int = 0) -> float:
	var x := (_imul(n + 1, 374761393) + _imul(salt + 7, 668265263)) & 0xFFFFFFFF
	x = _imul(x ^ (x >> 13), 1274126177)
	return float((x ^ (x >> 16)) & 0xFFFFFFFF) / 4294967296.0


static func _imul(a: int, b: int) -> int:
	return (a * b) & 0xFFFFFFFF
