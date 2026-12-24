class_name ParticleField
extends Node2D
## Faíscas, anéis, riscos, brasas e poeira (combatFx.ts). Valores de movimento em px por quadro de 60 Hz.

const MAX_PARTICLES := 56
const MAX_PARTICLES_LIGHT := 28
const DOT := 0
const RING := 1
const STREAK := 2
const EMBER := 3

var light := false
var rng := RandomNumberGenerator.new()
var _items: Array[Particle] = []


class Particle:
	var position := Vector2.ZERO
	var velocity := Vector2.ZERO
	var life := 0.0
	var max_life := 1.0
	var color := Color.WHITE
	var size := 6.0
	var grow := 1.0
	var gravity := 0.0
	var shape := 0


func clear() -> void:
	_items.clear()
	queue_redraw()


func count() -> int:
	return _items.size()


func add(at: Vector2, velocity: Vector2, life: float, color: Color, size: float, grow: float, gravity: float = 0.0, shape: int = DOT) -> void:
	var cap := MAX_PARTICLES_LIGHT if light else MAX_PARTICLES
	while _items.size() >= cap:
		_items.pop_front()
	var particle := Particle.new()
	particle.position = at
	particle.velocity = velocity
	particle.life = life
	particle.max_life = life
	particle.color = color
	particle.size = size
	particle.grow = grow
	particle.gravity = gravity
	particle.shape = shape
	_items.append(particle)


## Flash de contato e faíscas jogadas na direção do golpe.
func impact(at: Vector2, direction: int, kind: StringName) -> void:
	var style: Dictionary = HitTuning.STYLE[kind]
	var flash_color := Color(1, 1, 1) if kind == &"normal" else (style["color"] as Color).lightened(0.55)
	add(at, Vector2.ZERO, float(style["flash_time"]), flash_color, float(style["flash_size"]) * 0.4, 2.5)
	var sparks := int(style["sparks"])
	if light:
		sparks = maxi(3, ceili(sparks * 0.5))
	var base := 0.0 if direction > 0 else PI
	for i in sparks:
		var angle := base + rng.randf_range(-PI, PI) * 0.39 if rng.randf() < 0.7 else rng.randf() * TAU
		var speed := float(style["speed"]) * rng.randf_range(0.6, 1.4)
		add(at, Vector2(cos(angle), sin(angle)) * speed - Vector2(0, 0.6), rng.randf_range(0.26, 0.38), style["color"], 6.0, 0.4, 0.12)
	_shapes(at, base, kind, style, flash_color)


func burst(at: Vector2, amount: int, speed: float, life: float, color: Color, rise: float = 0.0) -> void:
	var total := maxi(3, ceili(amount * 0.5)) if light else amount
	for i in total:
		var angle := TAU * i / total
		add(at, Vector2(cos(angle), sin(angle)) * speed + Vector2(0, rise), life, color, 8.0, 0.5)


func block_sparks(at: Vector2, direction: int) -> void:
	var back := PI if direction > 0 else 0.0
	var total := 5 if light else 10
	for i in total:
		var angle := back + rng.randf_range(-PI, PI) * 0.45
		var color := Color.WHITE if i % 3 == 0 else Color8(160, 215, 255)
		add(at, Vector2(cos(angle), sin(angle)) * rng.randf_range(4.0, 8.0) - Vector2(0, 0.3), rng.randf_range(0.2, 0.32), color, 5.0, 0.3, 0.1)


## Poeira de pouso (direction 0) ou de arrancada.
func dust(at: Vector2, strength: float, direction: int) -> void:
	var total := maxi(2, roundi((4.0 if light else 9.0) * strength))
	for i in total:
		var side := float(-direction) if direction != 0 else (-1.0 if i % 2 == 0 else 1.0)
		var velocity := Vector2(side * rng.randf_range(0.8, 3.2) * (0.5 + strength), -rng.randf_range(0.2, 1.4))
		add(at + Vector2(rng.randf_range(-22, 22), 0), velocity, rng.randf_range(0.26, 0.46), Color(0.84, 0.74, 0.55, 0.75), rng.randf_range(7, 12), 1.8, 0.04)


func step(delta: float) -> void:
	if _items.is_empty():
		return
	var frame_scale := delta * 60.0
	var alive: Array[Particle] = []
	for particle in _items:
		particle.position += particle.velocity * frame_scale
		particle.velocity.y += particle.gravity * frame_scale
		particle.life -= delta
		if particle.life > 0.0:
			alive.append(particle)
	_items = alive
	queue_redraw()


func _draw() -> void:
	for particle in _items:
		var t := clampf(1.0 - particle.life / particle.max_life, 0.0, 1.0)
		var size := particle.size * lerpf(1.0, particle.grow, t)
		var color := particle.color
		color.a *= clampf(particle.life / particle.max_life, 0.0, 1.0)
		if particle.shape == RING:
			draw_arc(particle.position, size * 0.5, 0.0, TAU, 40, color, maxf(2.0, size * 0.07), true)
		elif particle.shape == STREAK:
			var half := particle.velocity.normalized() * size * 0.5
			draw_line(particle.position - half, particle.position + half, color, 4.0, true)
		elif particle.shape == EMBER:
			var r := size * 0.6
			var p := particle.position
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), color)
		else:
			draw_circle(particle.position, size * 0.5, color)


## Formas extras: anel (FORTE), anel e riscos (crítico), anel duplo, riscos e brasas (SUPER).
func _shapes(at: Vector2, base: float, kind: StringName, style: Dictionary, flash_color: Color) -> void:
	if kind == &"normal" or kind == &"block":
		return
	var ring := 70.0 if kind == &"ult" else (56.0 if kind == &"crit" else 44.0)
	var time := 0.32 if kind == &"ult" else 0.24
	add(at, Vector2.ZERO, time, flash_color, ring * 0.4, 4.6 if kind == &"ult" else 3.4, 0.0, RING)
	if kind == &"ult":
		add(at, Vector2.ZERO, time + 0.12, style["color"], ring * 0.25, 6.5, 0.0, RING)
	if light:
		return
	var streaks := 8 if kind == &"ult" else (6 if kind == &"crit" else 0)
	for i in streaks:
		var angle := base + rng.randf_range(-PI, PI) * 0.55
		var velocity := Vector2(cos(angle), sin(angle)) * float(style["speed"]) * rng.randf_range(1.1, 2.0)
		add(at, velocity, rng.randf_range(0.2, 0.32), Color.WHITE if i % 2 == 1 else flash_color, rng.randf_range(22, 36), 0.5, 0.0, STREAK)
	if kind == &"ult":
		for i in 6:
			var spread := Vector2(rng.randf_range(-26, 26), rng.randf_range(-16, 16))
			add(at + spread, Vector2(rng.randf_range(-1.2, 1.2), rng.randf_range(-3.0, -1.4)), rng.randf_range(0.6, 0.9), Color8(255, 150, 40), rng.randf_range(6, 9), 0.2, 0.035, EMBER)
