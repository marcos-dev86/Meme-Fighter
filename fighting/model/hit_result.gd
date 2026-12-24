class_name HitResult
extends RefCounted
## O que um golpe confirmado fez. Os efeitos visuais e sonoros só leem isto.

var attacker_index := 0
var attack_id: StringName = &""
## normal, strong, crit, ult ou block
var kind: StringName = &"normal"
var dealt := 0.0
var blocked := false
## Desviado pela sorte: não conta como acerto.
var dodged := false
var defender_max_health := 100.0
var direction := 1
var point := Vector2.ZERO
var number_point := Vector2.ZERO
var applied_status: Array[StringName] = []
