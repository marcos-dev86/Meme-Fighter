class_name AttackState
extends RefCounted
## O golpe em andamento: fase (início, ativo, recuperação) e se já acertou.

const STARTUP := &"startup"
const ACTIVE := &"active"
const RECOVERY := &"recovery"

var def: AttackDef
var phase: StringName = STARTUP
var time := 0.0
var has_hit := false
## O projétil deste golpe já saiu.
var launched := false


func _init(attack_def: AttackDef) -> void:
	def = attack_def


## Avança no máximo uma fase por passo. Devolve true quando o golpe termina.
func advance(delta: float) -> bool:
	time += delta
	if phase == STARTUP and time >= def.startup - 0.0001:
		phase = ACTIVE
		time = 0.0
	elif phase == ACTIVE and time >= def.active - 0.0001:
		phase = RECOVERY
		time = 0.0
	elif phase == RECOVERY and time >= def.recovery - 0.0001:
		return true
	return false
