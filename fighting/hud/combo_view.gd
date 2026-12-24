class_name ComboView
extends Control
## Desenha o contador de combo conforme os módulos ligados no preset.

const NUMBER_SIZE := 62
const LABEL_SIZE := 22
const BAR_SIZE := Vector2(132, 7)
const WORD_STEPS: Array[int] = [5, 10, 20, 30, 50]
const WORD_COLORS: Array[Color] = [Color("#fff3a0"), Color("#ffd23f"), Color("#ff9a2e"), Color("#ff5a3c"), Color("#ff3bd0")]
const WORD_TIME := 0.95

var combo: ComboManager
var label := "COMBO"
var words: Array[String] = []
var _word := -1
var _word_age := 0.0
var _seen := 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func step(delta: float) -> void:
	_word_age += delta
	if combo.count != _seen:
		if combo.count > _seen:
			for index in WORD_STEPS.size():
				if _seen < WORD_STEPS[index] and combo.count >= WORD_STEPS[index]:
					_word = index
					_word_age = 0.0
		_seen = combo.count
	if _word >= 0 and (_word_age >= WORD_TIME or combo.count == 0):
		_word = -1
	queue_redraw()


func _draw() -> void:
	if combo == null:
		return
	var anchor := combo.anchor
	_draw_sparks()
	if not combo.is_visible():
		return
	var at := anchor + Vector2(combo.shake_offset(), 0)
	var scale_factor := combo.number_scale()
	var color := combo.color()
	draw_set_transform(at, 0.0, Vector2(scale_factor, scale_factor))
	if combo.is_rolling():
		var t := JuiceEase.out_cubic(combo.roll_age / ComboManager.ROLL_TIME)
		HudText.draw(self, str(combo.roll_from), Vector2(0, -t * 34.0), NUMBER_SIZE, Color(color, 1.0 - t))
		HudText.draw(self, str(combo.count), Vector2(0, (1.0 - t) * 34.0), NUMBER_SIZE, Color(color, t))
	else:
		HudText.draw(self, str(combo.count), Vector2.ZERO, NUMBER_SIZE, color)
	draw_set_transform(Vector2.ZERO)
	HudText.draw(self, label, anchor + Vector2(0, 42), LABEL_SIZE, color)
	var ratio := combo.timer_ratio()
	if ratio >= 0.0:
		var origin := anchor + Vector2(-BAR_SIZE.x * 0.5, 58)
		draw_rect(Rect2(origin, BAR_SIZE), Color(0, 0, 0, 0.55))
		var fill := ComboManager.TIMER_GREEN if ratio > ComboManager.TIMER_WARN else ComboManager.TIMER_ORANGE
		draw_rect(Rect2(origin, Vector2(BAR_SIZE.x * ratio, BAR_SIZE.y)), fill)
	_draw_word(anchor)


func _draw_sparks() -> void:
	for spark in combo.sparks:
		var t := clampf(spark.age / ComboManager.SPARK_TIME, 0.0, 1.0)
		if not combo.light:
			for i in 3:
				var back := maxf(0.0, t - 0.09 * (i + 1))
				draw_circle(combo.spark_point(spark.from, back), 6.0 - i * 1.4, Color(1.0, 0.8, 0.3, 0.5 - i * 0.14))
		draw_circle(combo.spark_point(spark.from, t), 8.0, Color(1.0, 0.95, 0.6))


func _draw_word(anchor: Vector2) -> void:
	if _word < 0 or _word >= words.size():
		return
	var grow := lerpf(0.5, 1.0, JuiceEase.out_back(clampf(_word_age / 0.17, 0.0, 1.0))) * (1.0 + _word * 0.06)
	var alpha := clampf((WORD_TIME - _word_age) / 0.26, 0.0, 1.0)
	var rise := 40.0 * JuiceEase.out_cubic(_word_age / WORD_TIME)
	draw_set_transform(anchor + Vector2(40 if anchor.x < 640.0 else -40, 104 - rise), -0.06, Vector2(grow, grow))
	HudText.draw(self, words[_word], Vector2.ZERO, 34, Color(WORD_COLORS[_word], alpha))
	draw_set_transform(Vector2.ZERO)
