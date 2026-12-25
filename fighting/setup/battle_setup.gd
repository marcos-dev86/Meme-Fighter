class_name BattleSetup
extends RefCounted
## O que é uma luta: quem, onde, com que força e quais regras.

const FREE := &"free"
const QUEST := &"quest"
const BOSS := &"boss"
const TOWER := &"tower"
const RIVAL := &"rival"

var kind: StringName = FREE
var player_id: StringName = &"dogge"
var opponent_id: StringName = &"gadigago"
var stage := 1
var hp_mult := 1.0
var dmg_mult := 1.0
var rounds_to_win := 2
var round_time := 120.0
var boss_fight := false
var title := ""
var floor_number := 0
var boss_id := ""
var quest_id := ""
var extra_procs: Array[Dictionary] = []
var opponent_is_cpu := true
var difficulty: StringName = &"medium"
var training := false
## Vida com que o jogador entra (a Torre carrega o desgaste entre andares).
var player_hp_ratio := 1.0
var player_items: Array[StringName] = []
var opponent_items: Array[StringName] = []


func is_versus_humans() -> bool:
	return kind == FREE and not opponent_is_cpu


## Vida e força do adversário controlado pela CPU, conforme o modo e a dificuldade.
func scale_opponent(opponent: FighterModel) -> void:
	var level: Dictionary = DifficultyTable.params(difficulty)
	opponent.max_health = roundf(roundf(opponent.max_health * hp_mult) * float(level["health"]))
	opponent.health = opponent.max_health
	var damage := dmg_mult * float(level["damage"])
	opponent.flash_damage *= damage
	opponent.strong_damage *= damage
	opponent.ultimate_damage *= damage
	opponent.status_procs.append_array(extra_procs.duplicate(true))
