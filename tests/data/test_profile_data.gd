extends TestCase
## Perfil local: edição de apelido, aparência, estatísticas, conquistas e persistência.

const ProfileDataScript: GDScript = preload("res://autoload/profile_data.gd")
const TMP_PATH := "user://test_profile.cfg"
var _profile: Node

func before_each() -> void:
	_remove_tmp()
	_profile = ProfileDataScript.new()
	_profile.config_path = TMP_PATH
	_profile.data = ProfileDataScript.DEFAULTS.duplicate(true)

func after_each() -> void:
	_profile.free()
	_remove_tmp()

func test_profile_fields_accept_valid_values() -> void:
	_profile.set_value("nick", "DEV")
	_profile.set_value("avatar", "dogge")
	_profile.set_value("favorite", "gadigago")
	check_eq(_profile.get_value("nick"), "DEV", "apelido atualizado")
	check_eq(_profile.get_value("favorite"), "gadigago", "favorito atualizado")

func test_invalid_profile_keys_and_types_are_ignored() -> void:
	_profile.set_value("unknown", "value")
	_profile.set_value("diamonds", "muitos")
	check_eq(_profile.get_value("diamonds"), 0, "tipo inválido não altera diamantes")
	check_eq(_profile.get_value("unknown"), null, "chave desconhecida não é criada")

func test_achievement_unlock_is_persisted() -> void:
	_profile.unlock_achievement("first_win")
	check(_profile.is_achievement_unlocked("first_win"), "conquista desbloqueada")
	check_eq(_profile.unlocked_count(), 1, "contador de conquistas")
	var reloaded: Node = ProfileDataScript.new()
	reloaded.config_path = TMP_PATH
	reloaded.load_profile()
	check(reloaded.is_achievement_unlocked("first_win"), "desbloqueio permanece após recarregar")
	reloaded.free()

func test_stats_are_non_negative_and_persisted() -> void:
	_profile.set_stat("fights_won", 5)
	_profile.add_stat("fights_won", 2)
	_profile.set_stat("deaths", -4)
	check_eq(_profile.get_stat("fights_won"), 7, "estatística incrementada")
	check_eq(_profile.get_stat("deaths"), 0, "estatística não fica negativa")
	var reloaded: Node = ProfileDataScript.new()
	reloaded.config_path = TMP_PATH
	reloaded.load_profile()
	check_eq(reloaded.get_stat("fights_won"), 7, "estatística permanece após recarregar")
	reloaded.free()

func _remove_tmp() -> void:
	if FileAccess.file_exists(TMP_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TMP_PATH))
