class_name FightTally
extends RefCounted
## Contadores de uma partida (fightTally.ts). Só observa: não muda o combate.

const STREAK_GAP := 2.4
const QUICK_WIN_TIME := 40.0
const CLUTCH_HP := 0.1
const CLUTCH_1PCT_HP := 0.02
const NIGHT_TO_HOUR := 5

var hits_landed := 0
var hits_taken := 0
var blocks := 0
var ults_landed := 0
var fight_time := 0.0
var best_streak := 0
var rounds: Array[bool] = []
var rounds_won_by_time := 0
var _streak := 0
var _since_hit := 0.0
var _last_hit_by_player := false
var _last_player_attack: StringName = &""
var _last_round_by_ko := false


func hit(by_player: bool, dealt: float, blocked: bool, attack_id: StringName) -> void:
	if by_player:
		if blocked or dealt <= 0.0:
			return
		hits_landed += 1
		if attack_id == &"ultimate":
			ults_landed += 1
		_streak += 1
		_since_hit = 0.0
		best_streak = maxi(best_streak, _streak)
		_last_hit_by_player = true
		_last_player_attack = attack_id
	else:
		if blocked:
			blocks += 1
		if dealt > 0.0:
			hits_taken += 1
			_streak = 0
			_last_hit_by_player = false


func tick(delta: float) -> void:
	fight_time += delta
	_since_hit += delta
	if _streak > 0 and _since_hit > STREAK_GAP:
		_streak = 0


func round_ended(player_won: bool, by_time: bool) -> void:
	rounds.append(player_won)
	if player_won and by_time:
		rounds_won_by_time += 1
	_last_round_by_ko = not by_time
	_streak = 0


func rounds_lost() -> int:
	return rounds.count(false)


func is_perfect() -> bool:
	return hits_taken == 0


func finished_with_ultimate() -> bool:
	return _last_round_by_ko and _last_hit_by_player and _last_player_attack == &"ultimate"


## Contadores a somar ("add") e recordes ("max") ao fim da partida.
func stat_updates(won: bool, hp_ratio: float, hardcore_versus: bool, hour: int) -> Dictionary:
	var add: Dictionary[String, int] = {
		"hits_landed": hits_landed, "blocks_total": blocks, "ults_landed": ults_landed,
		"rounds_won_by_time": rounds_won_by_time,
	}
	var best: Dictionary[String, int] = {
		"best_combo": best_streak, "max_blocks_fight": blocks, "max_ults_fight": ults_landed,
	}
	if hour >= 0 and hour < NIGHT_TO_HOUR:
		add["night_fights"] = 1
	if won:
		if is_perfect():
			add["perfect_wins"] = 1
		if rounds_lost() == 0:
			add["sweep_wins"] = 1
		if not rounds.is_empty() and not rounds[0]:
			add["comeback_wins"] = 1
		if hp_ratio <= CLUTCH_HP:
			add["clutch_wins"] = 1
		if hp_ratio > 0.0 and hp_ratio <= CLUTCH_1PCT_HP:
			add["clutch_1pct"] = 1
		if fight_time > 0.0 and fight_time <= QUICK_WIN_TIME:
			add["quick_wins"] = 1
		if finished_with_ultimate():
			add["ult_finishers"] = 1
			if is_perfect():
				add["perfect_ult_finishers"] = 1
		if hardcore_versus and is_perfect():
			add["hardcore_perfect_wins"] = 1
	return {"add": add, "max": best}
