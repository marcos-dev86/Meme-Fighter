class_name ComboManager
extends RefCounted
## Única fonte de verdade do combo (comboManager.ts). Seis módulos independentes e doze presets.
## Só conta e desenha: nunca mexe em dano, vida ou balanceamento. Tempos em segundos.

signal tier_changed(tier: int)

const OFF := 0
const DEFAULT_PRESET := 12
const PRESETS: Array[Array] = [
	[],
	[&"punch"], [&"shake"], [&"tiers"], [&"timer"], [&"rolling"], [&"spark"],
	[&"tiers", &"timer"], [&"timer", &"spark"], [&"tiers", &"timer", &"spark"],
	[&"shake", &"tiers", &"timer", &"spark"], [&"punch", &"timer"],
	[&"punch", &"shake", &"tiers", &"timer", &"rolling", &"spark"],
]
const PUNCH_PEAK := 1.5
const PUNCH_UP := 0.05
const PUNCH_DOWN := 0.3
const FLASH_TIME := 0.1
const SHAKE_PIXELS := 6.0
const SHAKE_PIXELS_LIGHT := 3.0
const SHAKE_TIME := 0.25
const TIER_COLORS: Array[Color] = [Color("#fff1cf"), Color("#ffd23c"), Color("#ff8a1f")]
const TIER_BUMP := 0.18
const TIER_BUMP_TIME := 0.26
const TIER_COLOR_TIME := 0.22
const TIMER_TIME := 1.0
const TIMER_WARN := 0.3
const TIMER_GREEN := Color("#4cd964")
const TIMER_ORANGE := Color("#ff9a28")
const ROLL_TIME := 0.16
const SPARK_TIME := 0.22
const ANCHOR := Vector2(132, 190)
const NEVER := 1000.0

var count := 0
var best := 0
var timer_left := 0.0
var light := false
## Onde o contador fica no HUD (o do jogador 2 é espelhado).
var anchor := ANCHOR
var preset := DEFAULT_PRESET
var punch_age := NEVER
var shake_age := NEVER
var roll_age := NEVER
var bump_age := NEVER
var color_age := NEVER
var color_from := 0
var tier := 0
var roll_from := 0
var sparks: Array[Spark] = []


class Spark:
	var from := Vector2.ZERO
	var age := 0.0


static func tier_of(value: int) -> int:
	if value >= 9:
		return 2
	return 1 if value >= 5 else 0


## Ciclo das opções: 12 -> desligado -> 1 ... 12.
static func next_preset(current: int) -> int:
	return OFF if current >= DEFAULT_PRESET else current + 1


func spark_point(from: Vector2, t: float) -> Vector2:
	var point := from.lerp(anchor, JuiceEase.in_out_sine(t))
	point.y -= sin(PI * clampf(t, 0.0, 1.0)) * 26.0
	return point


func set_preset(value: int) -> void:
	preset = value if value > OFF and value < PRESETS.size() else OFF
	if preset == OFF:
		break_combo()
	if not has_module(&"spark"):
		sparks.clear()


func has_module(module: StringName) -> bool:
	return PRESETS[preset].has(module)


## Um golpe confirmado do jogador (acertou e não foi bloqueado). Chame uma vez por golpe.
func confirm_hit(origin: Vector2) -> void:
	if preset == OFF:
		return
	if has_module(&"spark"):
		var spark := Spark.new()
		spark.from = origin
		sparks.append(spark)
	else:
		_apply(0.0)


## O jogador apanhou ou o round acabou.
func break_combo() -> void:
	count = 0
	timer_left = 0.0
	sparks.clear()
	punch_age = NEVER
	shake_age = NEVER
	roll_age = NEVER
	bump_age = NEVER
	color_age = NEVER
	tier = 0
	color_from = 0


func step(delta: float) -> void:
	if delta <= 0.0:
		return
	punch_age += delta
	shake_age += delta
	roll_age += delta
	bump_age += delta
	color_age += delta
	var landed: Array[float] = []
	for spark in sparks:
		spark.age += delta
		if spark.age >= SPARK_TIME:
			landed.append(minf(spark.age - SPARK_TIME, delta))
	if not landed.is_empty():
		sparks = sparks.filter(func(spark: Spark) -> bool: return spark.age < SPARK_TIME)
		for extra in landed:
			_apply(extra)
	# Uma faísca a caminho segura o combo.
	elif count > 0 and sparks.is_empty():
		timer_left -= delta
		if timer_left <= 0.0:
			break_combo()


func is_visible() -> bool:
	return preset != OFF and count > 0


func number_scale() -> float:
	var scale := 1.0
	if has_module(&"punch") and punch_age < PUNCH_UP + PUNCH_DOWN:
		var peak := 1.0 + (PUNCH_PEAK - 1.0) * (0.6 if light else 1.0)
		if punch_age < PUNCH_UP:
			scale = lerpf(1.0, peak, punch_age / PUNCH_UP)
		else:
			scale = lerpf(peak, 1.0, JuiceEase.out_cubic((punch_age - PUNCH_UP) / PUNCH_DOWN))
	if bump_age < TIER_BUMP_TIME:
		scale *= 1.0 + TIER_BUMP * (1.0 - JuiceEase.out_cubic(bump_age / TIER_BUMP_TIME))
	return scale


func shake_offset() -> float:
	if shake_age >= SHAKE_TIME:
		return 0.0
	var p := shake_age / SHAKE_TIME
	var pixels := SHAKE_PIXELS_LIGHT if light else SHAKE_PIXELS
	return pixels * (1.0 - p) * (1.0 - p) * sin(p * PI * 6.0)


func color() -> Color:
	var result := TIER_COLORS[0]
	if has_module(&"tiers"):
		result = TIER_COLORS[tier]
		if color_age < TIER_COLOR_TIME:
			result = TIER_COLORS[color_from].lerp(TIER_COLORS[tier], color_age / TIER_COLOR_TIME)
	if has_module(&"shake") and shake_age < FLASH_TIME:
		var whiteness := 1.0 if shake_age < FLASH_TIME * 0.7 else 1.0 - (shake_age - FLASH_TIME * 0.7) / (FLASH_TIME * 0.3)
		result = result.lerp(Color.WHITE, whiteness)
	return result


## 0..1, ou -1 quando o preset não tem barra de tempo.
func timer_ratio() -> float:
	if not has_module(&"timer"):
		return -1.0
	if count <= 0:
		return 0.0
	return 1.0 if not sparks.is_empty() else clampf(timer_left / TIMER_TIME, 0.0, 1.0)


func is_rolling() -> bool:
	return has_module(&"rolling") and roll_age < ROLL_TIME


func _apply(extra: float) -> void:
	count += 1
	best = maxi(best, count)
	timer_left = TIMER_TIME - extra
	if has_module(&"punch"):
		punch_age = extra
	if has_module(&"shake"):
		shake_age = extra
	if has_module(&"rolling"):
		roll_from = count - 1
		roll_age = extra
	var next_tier := tier_of(count)
	if next_tier != tier:
		if has_module(&"tiers"):
			color_from = tier
			color_age = extra
			bump_age = extra
		tier = next_tier
		tier_changed.emit(next_tier)
