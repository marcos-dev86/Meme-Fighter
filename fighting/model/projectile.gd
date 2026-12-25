class_name Projectile
extends RefCounted
## O SUPER arremessado: anda só para a frente até sair do mapa e acerta no máximo uma vez.

## Altura da área de acerto e altura do voo (a partir dos pés), em relação a quem lançou.
## Voa baixo o bastante para dar para pular por cima.
const HEIGHT_RATIO := 0.24
const FLIGHT_RATIO := 0.36
## Só o miolo do efeito acerta (fração do alcance do golpe).
const WIDTH_RATIO := 0.55

var owner_index := 0
var def: AttackDef
var position := Vector2.ZERO
var size := Vector2.ZERO
var direction := 1
var age := 0.0
var has_hit := false


func _init(index: int, caster: FighterModel, attack_def: AttackDef) -> void:
	owner_index = index
	def = attack_def
	direction = caster.facing
	size = Vector2(def.reach * WIDTH_RATIO, caster.height() * HEIGHT_RATIO)
	var hurt := caster.hurtbox()
	var front := hurt.end.x if direction > 0 else hurt.position.x
	position = Vector2(front + direction * size.x * 0.5, caster.feet().y - caster.height() * FLIGHT_RATIO)


## Velocidade em pixels por quadro de 60 Hz, como o resto da física.
func advance(delta: float) -> void:
	age += delta
	position.x += float(direction) * def.projectile_speed * delta * 60.0


func hitbox() -> Rect2:
	return Rect2(position - size * 0.5, size)


func is_gone() -> bool:
	return position.x < -size.x or position.x > CombatConfig.ARENA_SIZE.x + size.x
