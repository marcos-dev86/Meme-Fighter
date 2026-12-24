class_name DifficultyTable
extends RefCounted
## Níveis da CPU (state/difficulty.ts). Só mudam o adversário; o jogador não muda.

const LEVELS: Array[StringName] = [&"beginner", &"easy", &"medium", &"hard", &"hardcore"]
const PARAMS: Dictionary = {
	&"beginner": {"react_min": 0.8, "react_max": 1.3, "shield": 0.05, "attack": 0.35, "ult": 0.4, "farms_aura": false, "health": 0.7, "damage": 0.6},
	&"easy": {"react_min": 0.55, "react_max": 0.9, "shield": 0.18, "attack": 0.55, "ult": 0.7, "farms_aura": false, "health": 0.85, "damage": 0.8},
	&"medium": {"react_min": 0.3, "react_max": 0.6, "shield": 0.35, "attack": 0.7, "ult": 1.0, "farms_aura": false, "health": 1.0, "damage": 1.0},
	&"hard": {"react_min": 0.2, "react_max": 0.42, "shield": 0.5, "attack": 0.85, "ult": 1.0, "farms_aura": true, "health": 1.2, "damage": 1.15},
	&"hardcore": {"react_min": 0.11, "react_max": 0.26, "shield": 0.72, "attack": 0.95, "ult": 1.0, "farms_aura": true, "health": 1.5, "damage": 1.4},
}


static func params(level: StringName) -> Dictionary:
	var table: Dictionary = PARAMS.get(level, PARAMS[&"medium"])
	return table.duplicate()
