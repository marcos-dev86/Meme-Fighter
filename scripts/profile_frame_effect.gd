extends Control

var effect_kind := "glow"
var palette: Array[Color] = []
var elapsed := 0.0

func configure(kind: String, colors: Array) -> void:
	effect_kind = kind
	palette.clear()
	for value: Variant in colors:
		if value is Color:
			palette.append(value)
	if palette.is_empty():
		palette.append(Color("#37E2FF"))
	set_process(effect_kind in ["glow", "rainbow"])
	queue_redraw()

func _process(delta: float) -> void:
	elapsed = fmod(elapsed + delta, 1000.0)
	queue_redraw()

func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	if effect_kind == "glow":
		_draw_glow()
	elif effect_kind == "rainbow":
		_draw_rainbow()

func _draw_glow() -> void:
	var pulse := 0.45 + 0.55 * (0.5 + 0.5 * sin(elapsed * 3.2))
	var color := palette[0]
	color.a = 0.38 + pulse * 0.52
	var outer := Rect2(Vector2(2.0, 2.0), size - Vector2(4.0, 4.0))
	var inner := Rect2(Vector2(6.0, 6.0), size - Vector2(12.0, 12.0))
	var glow := color
	glow.a *= 0.55
	draw_rect(outer, glow, false, 5.0, true)
	draw_rect(inner, color, false, 2.0, true)

func _draw_rainbow() -> void:
	if palette.size() == 1:
		var single := palette[0]
		draw_rect(Rect2(Vector2(3.0, 3.0), size - Vector2(6.0, 6.0)), single, false, 4.0, true)
		return
	var points := [
		Vector2(4.0, 4.0), Vector2(size.x - 4.0, 4.0),
		Vector2(size.x - 4.0, size.y - 4.0), Vector2(4.0, size.y - 4.0)
	]
	for index in range(points.size()):
		var progress := fposmod(elapsed * 0.10 + float(index) / float(points.size()), 1.0)
		var color := _sample_palette(progress)
		draw_line(points[index], points[(index + 1) % points.size()], color, 4.0, true)

func _sample_palette(progress: float) -> Color:
	var scaled := fposmod(progress, 1.0) * float(palette.size())
	var index := int(floor(scaled)) % palette.size()
	var next_index := (index + 1) % palette.size()
	return palette[index].lerp(palette[next_index], scaled - floor(scaled))
