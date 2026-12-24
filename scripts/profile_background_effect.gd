extends Control

var effect_kind := "solid"
var palette: Array[Color] = []
var elapsed := 0.0

func configure(kind: String, colors: Array) -> void:
	effect_kind = kind
	palette.clear()
	for color_value: Variant in colors:
		if color_value is Color:
			palette.append(color_value)
	if palette.is_empty():
		palette.append(Color("#C79A3C"))
	set_process(effect_kind != "solid")
	queue_redraw()

func _process(delta: float) -> void:
	elapsed = fmod(elapsed + delta, 1000.0)
	queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	var base := palette[0]
	draw_rect(bounds, base, true)
	if size.x <= 1.0 or size.y <= 1.0:
		return
	match effect_kind:
		"gradient":
			_draw_gradient(false)
		"stars":
			_draw_stars()
		"rain":
			_draw_rain()
		"aurora":
			_draw_aurora()
		"pulse":
			_draw_pulse()
		"rainbow":
			_draw_gradient(true)

func _sample_palette(progress: float, cycle: bool = false) -> Color:
	if palette.size() == 1:
		return palette[0]
	var t := clampf(progress, 0.0, 1.0)
	if cycle:
		t = fposmod(progress, 1.0)
	var scaled := t * float(palette.size() - 1)
	var index := mini(int(floor(scaled)), palette.size() - 2)
	return palette[index].lerp(palette[index + 1], scaled - float(index))

func _draw_gradient(rainbow: bool) -> void:
	var segments := 28
	for index in range(segments):
		var progress := float(index) / float(segments - 1)
		var color := _sample_palette(progress, rainbow)
		var x := size.x * float(index) / float(segments)
		var width := size.x / float(segments) + 1.0
		draw_rect(Rect2(x, 0.0, width, size.y), color, true)

func _draw_stars() -> void:
	var points := [Vector2(0.14, 0.18), Vector2(0.34, 0.31), Vector2(0.72, 0.16), Vector2(0.84, 0.43), Vector2(0.22, 0.76), Vector2(0.58, 0.67), Vector2(0.76, 0.83), Vector2(0.43, 0.88), Vector2(0.92, 0.72)]
	for index in range(points.size()):
		var phase := elapsed * 1.8 + float(index) * 0.71
		var alpha := 0.35 + 0.65 * (0.5 + 0.5 * sin(phase))
		var tint := palette[1] if index % 3 != 0 else palette[2]
		tint.a = alpha
		var radius := 1.0 + float(index % 3) * 0.45
		draw_circle(Vector2(points[index].x * size.x, points[index].y * size.y), radius, tint)

func _draw_rain() -> void:
	for index in range(7):
		var x := size.x * (float(index) + 0.5) / 7.0
		var phase := fposmod(elapsed * (0.18 + float(index % 3) * 0.035) + float(index) * 0.17, 1.0)
		var y := phase * (size.y + 10.0) - 5.0
		var tint := palette[1] if index % 2 == 0 else palette[2]
		tint.a = 0.82
		draw_line(Vector2(x, y), Vector2(x - 2.0, y + 8.0 + float(index % 3) * 2.0), tint, 1.3, true)

func _draw_aurora() -> void:
	for band in range(2):
		var points := PackedVector2Array()
		for step in range(17):
			var x := size.x * float(step) / 16.0
			var wave := sin(float(step) * 0.42 + elapsed * 0.35 + float(band) * 1.7)
			var y := size.y * (0.30 + float(band) * 0.26) + wave * size.y * 0.12
			points.append(Vector2(x, y))
		for bottom_step in range(16, -1, -1):
			var bottom_x := size.x * float(bottom_step) / 16.0
			var bottom_wave := sin(float(bottom_step) * 0.42 + elapsed * 0.35 + float(band) * 1.7)
			var bottom_y := size.y * (0.48 + float(band) * 0.26) + bottom_wave * size.y * 0.12
			points.append(Vector2(bottom_x, bottom_y))
		var tint := palette[1] if band == 0 else palette[2]
		tint.a = 0.40
		draw_colored_polygon(points, tint)

func _draw_pulse() -> void:
	var center := size * 0.5
	var max_radius := maxf(size.x, size.y) * 0.78
	for index in range(3):
		var phase := fposmod(elapsed * 0.34 + float(index) / 3.0, 1.0)
		var radius := max_radius * (0.18 + phase * 0.78)
		var tint := palette[1] if index % 2 == 0 else palette[2]
		tint.a = 1.0 - phase
		draw_arc(center, radius, 0.0, TAU, 32, tint, 1.5, true)
