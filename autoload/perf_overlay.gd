extends CanvasLayer
## Medidor de desempenho em tela (F3). Só consome processamento enquanto visível.

const HISTORY_SIZE := 120
const REFRESH_SECONDS := 0.25
const OVERLAY_LAYER := 128

var _label: Label
var _frame_ms: PackedFloat32Array = PackedFloat32Array()
var _next_slot: int = 0
var _since_refresh: float = 0.0


func _ready() -> void:
	layer = OVERLAY_LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_frame_ms.resize(HISTORY_SIZE)
	_label = Label.new()
	_label.position = Vector2(8.0, 8.0)
	_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.35))
	_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	_label.add_theme_constant_override("shadow_offset_x", 1)
	_label.add_theme_constant_override("shadow_offset_y", 1)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	set_overlay_visible(Settings.get_value("video", "show_fps") as bool)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.DEBUG_PERF):
		set_overlay_visible(not visible)
		Settings.set_value("video", "show_fps", visible)
		Settings.save()
		get_viewport().set_input_as_handled()


func set_overlay_visible(value: bool) -> void:
	visible = value
	set_process(value)
	_since_refresh = REFRESH_SECONDS


func _process(delta: float) -> void:
	_frame_ms[_next_slot] = delta * 1000.0
	_next_slot = (_next_slot + 1) % HISTORY_SIZE
	_since_refresh += delta
	if _since_refresh < REFRESH_SECONDS:
		return
	_since_refresh = 0.0
	_label.text = format_stats(
		Performance.get_monitor(Performance.TIME_FPS),
		_average_ms(),
		_worst_ms(),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
	)


static func format_stats(fps: float, avg_ms: float, worst_ms: float, nodes: int, memory_mb: float) -> String:
	return "FPS %d | quadro %.1f ms (pior %.1f) | nós %d | mem %.1f MB" % [
		roundi(fps), avg_ms, worst_ms, nodes, memory_mb,
	]


func _average_ms() -> float:
	var total: float = 0.0
	for value: float in _frame_ms:
		total += value
	return total / float(HISTORY_SIZE)


func _worst_ms() -> float:
	var worst: float = 0.0
	for value: float in _frame_ms:
		worst = maxf(worst, value)
	return worst
