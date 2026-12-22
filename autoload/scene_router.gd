extends Node
## Troca de cenas com fade, carregamento em thread, parâmetros e tratamento de falhas.
## Falhas nunca travam: a cena atual continua e o sinal scene_change_failed informa o motivo.

signal transition_started(path: String)
signal load_progress(path: String, ratio: float)
signal scene_changed(path: String)
signal scene_change_failed(path: String, reason: String)

const REASON_BUSY := "busy"
const REASON_NOT_FOUND := "not_found"
const REASON_LOAD_FAILED := "load_failed"
const FADE_LAYER := 100

## 0 desliga o fade (usado nos testes).
var fade_duration: float = 0.25
var current_path: String = ""

var _params: Dictionary = {}
var _busy: bool = false
var _fade_rect: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = FADE_LAYER
	add_child(layer)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade_rect)


func is_busy() -> bool:
	return _busy


## Parâmetros passados no go_to da cena atual (cópia).
func get_params() -> Dictionary:
	return _params.duplicate(true)


## Devolve os parâmetros e os limpa (uso típico: _ready da cena de destino).
func take_params() -> Dictionary:
	var result: Dictionary = _params
	_params = {}
	return result


## Pode ser chamado sem await; use `await` para esperar o fim da transição.
func go_to(path: String, params: Dictionary = {}) -> void:
	if _busy:
		scene_change_failed.emit(path, REASON_BUSY)
		return
	if not ResourceLoader.exists(path, "PackedScene"):
		scene_change_failed.emit(path, REASON_NOT_FOUND)
		return
	_busy = true
	transition_started.emit(path)
	if ResourceLoader.load_threaded_request(path) != OK:
		_finish_failure(path, REASON_LOAD_FAILED)
		return
	await _fade_to(1.0)
	var packed: PackedScene = await _wait_for_load(path)
	if packed == null or get_tree().change_scene_to_packed(packed) != OK:
		await _fade_to(0.0)
		_finish_failure(path, REASON_LOAD_FAILED)
		return
	_params = params.duplicate(true)
	await get_tree().process_frame
	await get_tree().process_frame
	current_path = path
	scene_changed.emit(path)
	await _fade_to(0.0)
	_busy = false


func _wait_for_load(path: String) -> PackedScene:
	var progress: Array = []
	while true:
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path, progress)
		match status:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				load_progress.emit(path, (progress[0] as float) if not progress.is_empty() else 0.0)
				await get_tree().process_frame
			ResourceLoader.THREAD_LOAD_LOADED:
				load_progress.emit(path, 1.0)
				return ResourceLoader.load_threaded_get(path) as PackedScene
			_:
				ResourceLoader.load_threaded_get(path)  # libera a tarefa que falhou
				return null
	return null


func _fade_to(alpha: float) -> void:
	if fade_duration <= 0.0:
		_fade_rect.color.a = alpha
		return
	var tween: Tween = create_tween()
	tween.tween_property(_fade_rect, "color:a", alpha, fade_duration)
	await tween.finished


func _finish_failure(path: String, reason: String) -> void:
	_busy = false
	scene_change_failed.emit(path, reason)
