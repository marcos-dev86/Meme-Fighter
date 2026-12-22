class_name TestCase
extends RefCounted
## Classe-base dos testes. Métodos "test_*" são executados pelo runner (podem usar await).
## before_each/after_each são opcionais. Uma falha não interrompe o teste, só registra.

var tree: SceneTree
var failures: Array[String] = []
var checks: int = 0


## Ganchos opcionais; podem usar await.
func before_each() -> void:
	pass


func after_each() -> void:
	pass


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)


func check_eq(actual: Variant, expected: Variant, message: String) -> void:
	checks += 1
	if actual != expected:
		failures.append("%s (esperado: %s, obtido: %s)" % [message, str(expected), str(actual)])


func check_near(actual: float, expected: float, tolerance: float, message: String) -> void:
	checks += 1
	if absf(actual - expected) > tolerance:
		failures.append("%s (esperado: %s ±%s, obtido: %s)" % [message, str(expected), str(tolerance), str(actual)])


## Atalho para autoloads sem depender do identificador global (o runner roda via --script).
func autoload_node(node_name: String) -> Node:
	return tree.root.get_node_or_null(node_name)
