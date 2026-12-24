class_name HudText
extends RefCounted
## Texto com contorno, centralizado num ponto, para HUD e letreiros desenhados à mão.

const BOX := 1200.0
const GOLD := Color("#ffd700")


## `at` é o centro do texto; `align` -1 encosta à esquerda, 0 centraliza, 1 encosta à direita.
static func draw(canvas: CanvasItem, text: String, at: Vector2, size: int, color: Color, align: int = 0) -> void:
	var font := ThemeDB.fallback_font
	var alignment := HORIZONTAL_ALIGNMENT_CENTER
	var from := at - Vector2(BOX * 0.5, 0)
	if align < 0:
		alignment = HORIZONTAL_ALIGNMENT_LEFT
		from = at
	elif align > 0:
		alignment = HORIZONTAL_ALIGNMENT_RIGHT
		from = at - Vector2(BOX, 0)
	from.y += (font.get_ascent(size) - font.get_descent(size)) * 0.5
	canvas.draw_string_outline(font, from, text, alignment, BOX, size, maxi(4, size / 5), Color(0, 0, 0, color.a * 0.9))
	canvas.draw_string(font, from, text, alignment, BOX, size, color)
