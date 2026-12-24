class_name Announcer
extends Control
## Letreiros de round, chamada de luta, KO e fim de round, com o clarão branco.

const ROUND := &"round"
const FINAL := &"final"
const FIGHT := &"fight"
const RESULT := &"result"
const BANNER := &"banner"

var reduce := false
var light := false
var _text := ""
var _sub := ""
var _style: StringName = &""
var _age := 0.0
var _duration := 0.0
var _flash := 0.0
var _flash_total := 0.0
var _flash_alpha := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func announce(style: StringName, text: String, duration: float, sub: String = "") -> void:
	_style = style
	_text = text
	_sub = sub
	_age = 0.0
	_duration = duration
	queue_redraw()


func flash(alpha: float, seconds: float) -> void:
	if reduce:
		return
	_flash_alpha = alpha * (0.55 if light else 1.0)
	_flash = seconds
	_flash_total = seconds


func clear() -> void:
	_style = &""
	_flash = 0.0
	queue_redraw()


func step(delta: float) -> void:
	_age += delta
	_flash = maxf(0.0, _flash - delta)
	if _style != &"" and _duration > 0.0 and _age >= _duration:
		_style = &""
	queue_redraw()


func _draw() -> void:
	if _flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, CombatConfig.ARENA_SIZE), Color(1, 1, 1, _flash_alpha * _flash / _flash_total))
	if _style == &"":
		return
	var middle := Vector2(640, 280)
	var scale_factor := 1.0
	var color := HudText.GOLD
	var size := 46
	var wobble := 0.0
	match _style:
		ROUND:
			size = 78
			if not reduce:
				scale_factor = lerpf(2.4, 1.0, JuiceEase.out_back(clampf(_age / 0.28, 0.0, 1.0)))
		FINAL:
			size = 78
			color = Color(1.0, 0.25, 0.2)
			if not reduce:
				scale_factor = lerpf(3.0, 1.0, JuiceEase.out_back(clampf(_age / 0.3, 0.0, 1.0)))
				wobble = sin(_age * 38.0) * 0.035 * maxf(0.0, 1.0 - _age / 0.6)
		FIGHT:
			size = 104
			color = Color(1.0, 0.55, 0.15)
			if not reduce:
				var up := clampf(_age / 0.12, 0.0, 1.0)
				var down := clampf((_age - 0.12) / 0.12, 0.0, 1.0)
				scale_factor = lerpf(lerpf(0.4, 1.5, up), 1.0, down)
		RESULT:
			middle = Vector2(640, 230)
			size = 64
			if not reduce:
				scale_factor = lerpf(1.6, 1.0, JuiceEase.out_back(clampf(_age / 0.25, 0.0, 1.0)))
		BANNER:
			middle = Vector2(640, 150)
			size = 46
			if not reduce:
				scale_factor = lerpf(1.4, 1.0, JuiceEase.out_cubic(_age / 0.18))
	draw_set_transform(middle, wobble, Vector2(scale_factor, scale_factor))
	HudText.draw(self, _text, Vector2.ZERO, size, color)
	draw_set_transform(Vector2.ZERO)
	if not _sub.is_empty():
		HudText.draw(self, _sub, middle + Vector2(0, size * 0.85), 30, Color.WHITE)
