extends TestCase
## SceneRouter: troca de cena, parâmetros, fade e falhas (sem travar).
## Nota: o teste da cena corrompida (criada em user://) faz a engine imprimir um erro de parse. Isso é esperado.

const SCENE_A := "res://tests/fixtures/scene_a.tscn"
const SCENE_B := "res://tests/fixtures/scene_b.tscn"
const SCENE_BROKEN := "user://test_scene_broken.tscn"

var _router: Node
var _failures: Array[String] = []


func before_each() -> void:
	_router = autoload_node("SceneRouter")
	_router.fade_duration = 0.0
	_failures.clear()
	_router.scene_change_failed.connect(_on_failed)


func after_each() -> void:
	_router.scene_change_failed.disconnect(_on_failed)
	_router.fade_duration = 0.25
	if FileAccess.file_exists(SCENE_BROKEN):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCENE_BROKEN))


func test_change_scene_and_params() -> void:
	await _router.go_to(SCENE_A, {"modo": "teste", "nivel": 3})
	check_eq(tree.current_scene.name, "SceneA", "cena A ativa")
	check_eq(_router.current_path, SCENE_A, "current_path")
	check_eq(_router.get_params(), {"modo": "teste", "nivel": 3}, "parâmetros chegam ao destino")
	var taken: Dictionary = _router.take_params()
	check_eq(taken.get("nivel"), 3, "take_params devolve")
	check(_router.get_params().is_empty(), "take_params limpa")
	await _router.go_to(SCENE_B)
	check_eq(tree.current_scene.name, "SceneB", "cena B ativa")
	check(not _router.is_busy(), "livre ao terminar")


func test_missing_scene_does_not_break() -> void:
	await _router.go_to(SCENE_A)
	await _router.go_to("res://nao_existe.tscn")
	check_eq(_failures, [_router.REASON_NOT_FOUND] as Array[String], "falha informada: not_found")
	check_eq(tree.current_scene.name, "SceneA", "cena atual preservada")
	check(not _router.is_busy(), "livre após falha")


func test_non_scene_path_is_rejected() -> void:
	await _router.go_to("res://project.godot")
	check_eq(_failures, [_router.REASON_NOT_FOUND] as Array[String], "arquivo que não é cena")


func test_broken_scene_reports_load_failed() -> void:
	var file: FileAccess = FileAccess.open(SCENE_BROKEN, FileAccess.WRITE)
	file.store_string("[gd_scene format=3]\n\n[node name=\"Broken\" type=\"Control\" parent=\"NaoExiste\"\n@@@ cena invalida\n")
	file.close()
	await _router.go_to(SCENE_A)
	await _router.go_to(SCENE_BROKEN)
	check_eq(_failures, [_router.REASON_LOAD_FAILED] as Array[String], "falha informada: load_failed")
	check_eq(tree.current_scene.name, "SceneA", "cena atual preservada")
	check(not _router.is_busy(), "livre após falha")
	await _router.go_to(SCENE_B)
	check_eq(tree.current_scene.name, "SceneB", "continua funcionando depois da falha")


func test_second_request_while_busy_is_refused() -> void:
	_router.go_to(SCENE_A)
	_router.go_to(SCENE_B)
	check_eq(_failures, [_router.REASON_BUSY] as Array[String], "segunda chamada recusada: busy")
	while _router.is_busy():
		await tree.process_frame
	check_eq(tree.current_scene.name, "SceneA", "a primeira chamada vence")


func test_fade_returns_to_transparent() -> void:
	_router.fade_duration = 0.05
	await _router.go_to(SCENE_B)
	var rect: ColorRect = _router.get_child(0).get_child(0) as ColorRect
	check_near(rect.color.a, 0.0, 0.001, "fade termina transparente")
	check_eq(tree.current_scene.name, "SceneB", "trocou com fade")


func test_signals_are_emitted_in_order() -> void:
	var order: Array[String] = []
	var on_started: Callable = func(_path: String) -> void: order.append("started")
	var on_changed: Callable = func(_path: String) -> void: order.append("changed")
	_router.transition_started.connect(on_started)
	_router.scene_changed.connect(on_changed)
	await _router.go_to(SCENE_A)
	_router.transition_started.disconnect(on_started)
	_router.scene_changed.disconnect(on_changed)
	check_eq(order, ["started", "changed"] as Array[String], "ordem dos sinais")


func _on_failed(_path: String, reason: String) -> void:
	_failures.append(reason)
