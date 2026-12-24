class_name DamageNumbers
extends Node2D
## Números de dano que sobem e somem. Na escala de RPG: cada ponto de vida aparece como 10.

const MAX_NUMBERS := 8
const RISE := 72.0
const DISPLAY_SCALE := 10
const DISPLAY_MAX := 999
const SIZE_MIN := 30.0
const SIZE_MAX := 104.0

var rng := RandomNumberGenerator.new()
var _items: Array[Entry] = []


class Entry:
	var position := Vector2.ZERO
	var text := ""
	var label := ""
	var size := 40
	var color := Color.RED
	var life := 0.0
	var max_life := 1.0
	var target := 0


static func display_damage(real: float) -> int:
	return mini(DISPLAY_MAX, maxi(1, roundi(real)) * DISPLAY_SCALE)


static func number_size(real: float, kind: StringName) -> float:
	var scale := float(HitTuning.STYLE[kind]["number_scale"])
	return clampf((34.0 + minf(real, 40.0) * 1.1) * scale, SIZE_MIN, SIZE_MAX)


func clear() -> void:
	_items.clear()
	queue_redraw()


## Números seguidos no mesmo alvo sobem um pouco mais e alternam o lado.
func add(at: Vector2, real: float, kind: StringName, target: int, label: String = "") -> void:
	var recent := 0
	for entry in _items:
		if entry.target == target and entry.max_life - entry.life < 0.35:
			recent += 1
	var side := -1.0 if recent % 2 == 0 else 1.0
	var entry := Entry.new()
	entry.position = at + Vector2(side * rng.randf_range(10, 24) + rng.randf_range(-4, 4), -minf(recent, 3) * 22.0)
	entry.text = str(display_damage(real))
	entry.label = label
	entry.size = roundi(number_size(real, kind))
	entry.color = HitTuning.STYLE[kind]["number_color"]
	entry.life = float(HitTuning.STYLE[kind]["number_life"])
	entry.max_life = entry.life
	entry.target = target
	while _items.size() >= MAX_NUMBERS:
		_items.pop_front()
	_items.append(entry)


func step(delta: float) -> void:
	if _items.is_empty():
		return
	for entry in _items:
		entry.life -= delta
	_items = _items.filter(func(entry: Entry) -> bool: return entry.life > 0.0)
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	for entry in _items:
		var progress := clampf(1.0 - entry.life / entry.max_life, 0.0, 1.0)
		var alpha := 1.0 if progress < 0.55 else clampf(1.0 - (progress - 0.55) / 0.45, 0.0, 1.0)
		var scale := 1.0
		if progress < 0.12:
			scale = 0.55 + progress / 0.12 * 0.75
		elif progress < 0.25:
			scale = 1.3 - (progress - 0.12) / 0.13 * 0.3
		var at := entry.position - Vector2(0, (1.0 - (1.0 - progress) * (1.0 - progress)) * RISE)
		draw_set_transform(at, 0.0, Vector2(scale, scale))
		_text(font, Vector2.ZERO, entry.text, entry.size, Color(entry.color, alpha))
		if not entry.label.is_empty():
			_text(font, Vector2(0, -entry.size * 0.8), entry.label, roundi(entry.size * 0.45), Color(1.0, 0.84, 0.27, alpha))
	draw_set_transform(Vector2.ZERO)


func _text(font: Font, at: Vector2, text: String, size: int, color: Color) -> void:
	var from := at - Vector2(150, 0)
	draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_CENTER, 300, size, maxi(6, size / 6), Color(0, 0, 0, color.a))
	draw_string(font, from, text, HORIZONTAL_ALIGNMENT_CENTER, 300, size, color)
