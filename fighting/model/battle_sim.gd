class_name BattleSim
extends RefCounted
## Regras da luta sem nós: fases, relógio, rounds, comandos, CPU, itens e acertos.
## O jogador 0 é o da esquerda. A tela só lê o estado e escuta os sinais.

signal round_started(number: int)
signal fight_called
signal attack_started(index: int, attack_id: StringName)
signal jumped(index: int)
signal landed(index: int)
signal dashed(index: int)
signal hit_landed(result: HitResult)
signal phase_two(index: int)
signal item_used(index: int, item: StringName)
signal ability_triggered(index: int, ability: StringName)
signal round_ended(winner: int, by_time: bool)
signal match_ended(winner: int)

const INTRO := &"intro"
const FIGHT := &"fight"
const ROUND_END := &"round_end"
const MATCH_END := &"match_end"
const CPU_ITEM_INTERVAL := 2.5

var setup: BattleSetup
var fighters: Array[FighterModel] = []
var brains: Array[CpuBrain] = [null, null]
var items: Array[BattleItems] = []
var tally := FightTally.new()
var rng: RandomNumberGenerator
var phase: StringName = INTRO
var phase_time := 0.0
var time_left := 0.0
var round_number := 0
var winner := -1

var _fight_called := false
var _cpu_item_clock := 0.0
var _held_left: Array[bool] = [false, false]
var _held_right: Array[bool] = [false, false]
var _held_shield: Array[bool] = [false, false]
var _seen_attacks: Array[AttackState] = [null, null]
var _seen_grounded: Array[bool] = [true, true]
var _seen_dash: Array[bool] = [false, false]


func _init(battle_setup: BattleSetup, aspects: Vector2, random: RandomNumberGenerator) -> void:
	setup = battle_setup
	rng = random
	var player := FighterModel.new(CombatLibrary.fighter(setup.player_id), aspects.x)
	var opponent := FighterModel.new(CombatLibrary.fighter(setup.opponent_id), aspects.y)
	if setup.opponent_is_cpu:
		_scale_opponent(opponent)
		brains[1] = CpuBrain.new(setup.difficulty, rng)
	fighters = [player, opponent]
	FighterAbilities.apply(player, rng)
	if setup.kind == BattleSetup.FREE:
		FighterAbilities.apply(opponent, rng)
	for index in fighters.size():
		fighters[index].ability_used.connect(_on_ability_used.bind(index))
	items = [BattleItems.new(setup.player_items), BattleItems.new(setup.opponent_items)]


func start() -> void:
	round_number = 0
	_start_round()


## Comandos de toque único (e a AURA, que é pressionar e soltar). Só valem durante a luta.
func command(index: int, action: StringName, pressed: bool = true) -> void:
	if phase != FIGHT or brains[index] != null:
		return
	var fighter := fighters[index]
	if action == &"charge":
		fighter.set_charge(pressed)
		return
	if not pressed:
		return
	match action:
		&"jump":
			fighter.jump()
		&"flash", &"strong", &"ultimate":
			fighter.start_attack(CombatLibrary.attack(action))
		&"dash_left":
			fighter.start_dash(-1)
		&"dash_right":
			fighter.start_dash(1)
		&"item":
			use_item(index, items[index].first_slot())


func set_held(index: int, left: bool, right: bool, shield: bool) -> void:
	_held_left[index] = left
	_held_right[index] = right
	_held_shield[index] = shield


func use_item(index: int, slot: int) -> void:
	if phase != FIGHT:
		return
	var id := items[index].use(slot, fighters[index], fighters[1 - index])
	if id != &"":
		item_used.emit(index, id)


## delta é o tempo da luta (já com câmera lenta); real_delta é o do relógio de parede.
func step(delta: float, real_delta: float) -> void:
	if phase == INTRO:
		_step_intro(delta)
	elif phase == FIGHT:
		_step_fight(delta)
	else:
		for fighter in fighters:
			fighter.tick_visuals(delta)
			fighter.settle(delta)
		if phase == ROUND_END:
			phase_time -= real_delta
			if phase_time <= 0.0:
				_finish_round()


func match_won_by_player() -> bool:
	return winner == 0


func _step_intro(delta: float) -> void:
	phase_time -= delta
	if not _fight_called and phase_time <= CombatConfig.FIGHT_CALL_TIME:
		_fight_called = true
		fight_called.emit()
	if phase_time <= 0.0:
		phase = FIGHT


func _step_fight(delta: float) -> void:
	tally.tick(delta)
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		_end_round(true)
		return
	for index in 2:
		if brains[index] == null:
			_apply_held(index, delta)
		else:
			brains[index].tick(fighters[index], fighters[1 - index], delta)
	_step_cpu_items(delta)
	for fighter in fighters:
		fighter.update(delta)
		fighter.clamp_to_arena()
	_separate()
	_check_phase_two()
	_announce_actions()
	for index in 2:
		_resolve_hit(index)
	if fighters[0].is_ko or fighters[1].is_ko:
		_end_round(false)


func _apply_held(index: int, delta: float) -> void:
	var fighter := fighters[index]
	fighter.set_shield(_held_shield[index])
	if not fighter.can_act():
		return
	var direction := int(_held_right[index]) - int(_held_left[index])
	if direction != 0:
		fighter.walk(direction, delta * 60.0)
	else:
		fighter.stop_walking()


func _step_cpu_items(delta: float) -> void:
	if brains[1] == null or items[1].first_slot() < 0:
		return
	_cpu_item_clock += delta
	if _cpu_item_clock < CPU_ITEM_INTERVAL:
		return
	_cpu_item_clock = 0.0
	var slot := items[1].cpu_choice(fighters[1], rng)
	if slot >= 0:
		use_item(1, slot)


## Os corpos não se atravessam (só conta a sobreposição horizontal, como no protótipo).
func _separate() -> void:
	var first := fighters[0].hurtbox()
	var second := fighters[1].hurtbox()
	var overlap := minf(first.end.x, second.end.x) - maxf(first.position.x, second.position.x)
	if overlap <= 0.0:
		return
	var push := overlap * 0.5 + CombatConfig.SEPARATION_MARGIN
	var side := -1.0 if fighters[0].position.x < fighters[1].position.x else 1.0
	fighters[0].position.x += side * push
	fighters[1].position.x -= side * push


## A fase 2 é do adversário controlado pela CPU. No modo 2 jogadores daria vantagem só ao P2.
func _check_phase_two() -> void:
	var boss := fighters[1]
	if setup.is_versus_humans() or boss.def.id == &"sea_beast" or not PhaseTwo.can_enter(boss):
		return
	PhaseTwo.enter(boss)
	if brains[1] != null:
		brains[1].enrage()
	phase_two.emit(1)


func _announce_actions() -> void:
	for index in 2:
		var fighter := fighters[index]
		if fighter.attack != null and fighter.attack != _seen_attacks[index]:
			attack_started.emit(index, fighter.attack_id())
		_seen_attacks[index] = fighter.attack
		var dashing := fighter.dash_time > 0.0
		if dashing and not _seen_dash[index]:
			dashed.emit(index)
		_seen_dash[index] = dashing
		if fighter.grounded != _seen_grounded[index]:
			if fighter.grounded:
				landed.emit(index)
			else:
				jumped.emit(index)
		_seen_grounded[index] = fighter.grounded


func _resolve_hit(index: int) -> void:
	var result := CombatResolver.resolve(fighters[index], fighters[1 - index], rng)
	if result == null:
		return
	if result.dodged:
		return
	result.attacker_index = index
	tally.hit(index == 0, result.dealt, result.blocked, result.attack_id)
	hit_landed.emit(result)


func _on_ability_used(ability: StringName, index: int) -> void:
	ability_triggered.emit(index, ability)


func _end_round(by_time: bool) -> void:
	var first := fighters[0]
	var second := fighters[1]
	var round_winner := -1
	if by_time and first.health != second.health:
		round_winner = 0 if first.health > second.health else 1
	elif not by_time and first.is_ko != second.is_ko:
		round_winner = 1 if first.is_ko else 0
	elif round_number >= CombatConfig.FINAL_ROUND_TIE_BREAK:
		round_winner = rng.randi_range(0, 1)
	if round_winner >= 0:
		fighters[round_winner].rounds_won += 1
	tally.round_ended(round_winner == 0, by_time)
	phase = ROUND_END
	phase_time = CombatConfig.ROUND_END_TIME
	round_ended.emit(round_winner, by_time)


func _finish_round() -> void:
	for index in 2:
		if fighters[index].rounds_won >= setup.rounds_to_win:
			winner = index
			phase = MATCH_END
			match_ended.emit(winner)
			return
	_start_round()


func _start_round() -> void:
	round_number += 1
	var feet := CombatConfig.feet_y(setup.stage)
	fighters[0].reset_for_round(CombatConfig.SPAWN_P1_X, feet, 1)
	fighters[1].reset_for_round(CombatConfig.SPAWN_P2_X, feet, -1)
	if setup.player_hp_ratio < 1.0:
		fighters[0].health = maxf(1.0, fighters[0].max_health * setup.player_hp_ratio)
	time_left = setup.round_time
	phase = INTRO
	phase_time = CombatConfig.INTRO_TIME
	_fight_called = false
	_cpu_item_clock = 0.0
	_seen_attacks = [null, null]
	_seen_grounded = [true, true]
	_seen_dash = [false, false]
	round_started.emit(round_number)


func _scale_opponent(opponent: FighterModel) -> void:
	var level: Dictionary = DifficultyTable.params(setup.difficulty)
	opponent.max_health = roundf(roundf(opponent.max_health * setup.hp_mult) * float(level["health"]))
	opponent.health = opponent.max_health
	var damage := setup.dmg_mult * float(level["damage"])
	opponent.flash_damage *= damage
	opponent.strong_damage *= damage
	opponent.ultimate_damage *= damage
	opponent.status_procs.append_array(setup.extra_procs.duplicate(true))
