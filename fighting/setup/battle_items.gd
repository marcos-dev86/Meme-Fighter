class_name BattleItems
extends RefCounted
## Mochila de luta de um lado: dois espaços de uso único. Bônus do mesmo item não acumulam.

var slots: Array[StringName] = [&"", &""]
var _applied: Array[StringName] = []


func _init(items: Array[StringName] = []) -> void:
	for index in mini(items.size(), slots.size()):
		slots[index] = items[index]


static func draw_offer(rng: RandomNumberGenerator, size: int = ItemTable.OFFER_SIZE) -> Array[StringName]:
	var pool := ItemTable.POOL.duplicate()
	var result: Array[StringName] = []
	while result.size() < size and not pool.is_empty():
		result.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return result


func first_slot() -> int:
	for index in slots.size():
		if slots[index] != &"":
			return index
	return -1


## Usa o item do espaço e devolve o id (vazio se não havia nada).
func use(index: int, user: FighterModel, opponent: FighterModel) -> StringName:
	if index < 0 or index >= slots.size() or slots[index] == &"" or user.is_ko:
		return &""
	var id := slots[index]
	slots[index] = &""
	_apply(id, user, opponent)
	return id


## A CPU cura com pouca vida, recarrega com pouca energia e usa o resto de vez em quando.
func cpu_choice(user: FighterModel, rng: RandomNumberGenerator) -> int:
	for index in slots.size():
		if slots[index] == &"":
			continue
		var effect: StringName = ItemTable.ITEMS[slots[index]]["effect"]
		var wanted := rng.randf() < 0.22
		if effect == &"heal":
			wanted = user.health / user.max_health < 0.4
		elif effect == &"energy":
			wanted = user.energy / CombatConfig.MAX_ENERGY < 0.3
		if wanted:
			return index
	return -1


func _apply(id: StringName, user: FighterModel, opponent: FighterModel) -> void:
	var item: Dictionary = ItemTable.ITEMS[id]
	var value := float(item["value"])
	var effect: StringName = item["effect"]
	if effect == &"heal":
		user.health = minf(user.max_health, user.health + value)
	elif effect == &"energy":
		user.energy = minf(CombatConfig.MAX_ENERGY, user.energy + value)
	elif effect == &"bomb":
		opponent.take_hit(value)
	elif not _applied.has(id):
		_applied.append(id)
		if effect == &"guard":
			user.damage_taken_mult *= value
		elif effect == &"damage":
			user.flash_damage *= value
			user.strong_damage *= value
			user.ultimate_damage *= value
		elif effect == &"speed":
			user.speed *= value
			user.dash_speed *= value
