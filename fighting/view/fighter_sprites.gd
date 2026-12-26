class_name FighterSprites
extends RefCounted
## Quadros e texturas de um personagem, carregados de assets/sprites-v2 sem alterar os arquivos.

const ROOT := "res://assets/sprites-v2"
## Teste de quadros extras: apagar esta pasta devolve o jogo às animações originais.
const ROOT_EXTRA := "res://assets/sprites-v2-extra"
## Sequências usadas por quem tem quadros extras.
const EXTENDED: Dictionary[StringName, Array] = {
	&"idle": ["idle", "idle_c", "idle_a", "idle_c", "idle", "idle_d", "idle_b", "idle_d"],
	&"walk": ["walk1", "walk1_a", "walk2", "walk2_a", "walk3", "walk3_a", "walk4", "walk4_a", "walk5", "walk5_a"],
	&"dash": ["dash_a", "dash", "dash2", "dash_b"],
	&"flash": ["flash_a", "flash", "flash_b"],
	&"strong": ["strong_1", "strong_2", "strong_3", "strong_4", "strong_5"],
	&"guard": ["guard_a", "guard", "guard_b"],
	&"hurt": ["hurt_a", "hurt", "hurt_b"],
	&"charge": ["charge", "charge_a", "charge_c", "charge_b", "charge_d"],
	&"cast": ["cast_a", "cast", "cast_b"],
	&"ko": ["ko_a", "ko", "ko_b"],
	&"recover": ["cast_b"],
	&"intro": ["exp1", "exp1_a", "exp1_b", "exp2", "exp3", "exp3_a", "exp3_b", "exp4"],
	&"victory": ["exp1", "exp1_a", "exp1_b", "exp2", "exp3", "exp3_a", "exp3_b", "exp4", "front", "back"],
}
## Ciclo de andar refeito (as duas pernas se mexem); substitui o walk de quem tiver.
const STRIDE_POSES: Array[String] = [
	"stride_0", "stride_1", "stride_2", "stride_3", "stride_4",
	"stride_5", "stride_6", "stride_7", "stride_8", "stride_9",
]
## Aura de seis quadros (arte-chave do autor). Só existe para quem tem o charge_e.
## Ela já vem centrada nos pés, por isso não usa o apoio de outro quadro.
const AURA_POSES: Array[String] = ["charge_a", "charge_b", "charge_c", "charge_d", "charge_e", "charge_f"]
const JUMP_POSES: Array[String] = ["jump1", "jump2", "jump3", "jump4", "jump5"]
## Pose de onde saíram o pulo e o gancho de quem não usa a de sempre (idle e strong).
## O apoio dos quadros extras tem de vir dela, senão o golpe aparece deslocado.
const JUMP_SOURCE: Dictionary[StringName, String] = {&"ninja": "guard"}
const UPPERCUT_SOURCE: Dictionary[StringName, String] = {
	&"orc": "idle", &"soldier": "idle", &"ninja": "guard", &"mystic": "idle",
}
const EXPRESSIONS: Array[String] = ["exp1", "exp2", "exp3", "exp4"]
## Faixa de baixo da imagem usada para achar o centro dos pés.
const FEET_BAND := 0.14

var id: StringName
var frames := SpriteFrames.new()
## Deslocamento horizontal (em px da textura) do apoio do personagem, por animação e quadro.
var anchors: Dictionary[StringName, PackedFloat32Array] = {}
## Correção vertical dos quadros com folga em cima (o pé continua no chão).
var lifts: Dictionary[StringName, PackedFloat32Array] = {}
## Animações que receberam quadros extras.
var extended: Dictionary[StringName, bool] = {}
var ult_frames: Array[Texture2D] = []
var orb_frames: Array[Texture2D] = []
var frame_height := 200.0
var portrait: Texture2D
var ult_effect: Texture2D
var blast_effect: Texture2D
var orb: Texture2D
var burst: Texture2D
var faces: Array[Texture2D] = []


static func load_for(fighter_id: StringName) -> FighterSprites:
	var result := FighterSprites.new()
	result._load(fighter_id)
	return result


static func pose_path(fighter_id: StringName, pose: String) -> String:
	var path := "%s/%s/%s.png" % [ROOT, fighter_id, pose]
	if ResourceLoader.exists(path):
		return path
	return "%s/%s/%s.png" % [ROOT_EXTRA, fighter_id, pose]


static func texture(fighter_id: StringName, pose: String) -> Texture2D:
	var path := pose_path(fighter_id, pose)
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


static func _pose_types(fighter_id: StringName) -> Dictionary:
	var path := "%s/%s/ORIGEM.json" % [ROOT, fighter_id]
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if parsed is Dictionary:
		return (parsed as Dictionary).get("poses", {})
	return {}


func frame_count(animation: StringName) -> int:
	return frames.get_frame_count(animation) if frames.has_animation(animation) else 0


func anchor(animation: StringName, frame: int) -> float:
	var list: PackedFloat32Array = anchors.get(animation, PackedFloat32Array())
	return list[frame] if frame >= 0 and frame < list.size() else 0.0


func lift(animation: StringName, frame: int) -> float:
	var list: PackedFloat32Array = lifts.get(animation, PackedFloat32Array())
	return list[frame] if frame >= 0 and frame < list.size() else 0.0


func _load(fighter_id: StringName) -> void:
	id = fighter_id
	frames.remove_animation(&"default")
	portrait = texture(id, "portrait")
	orb = texture(id, "orb")
	burst = texture(id, "burst")
	var types := _pose_types(id)
	var ult_is_body: bool = (types.get("ult", {}) as Dictionary).get("tipo", "") == "corpo"
	var blast_is_body: bool = (types.get("blast", {}) as Dictionary).get("tipo", "") == "corpo"
	if not ult_is_body:
		ult_effect = texture(id, "ult")
	if not blast_is_body:
		blast_effect = texture(id, "blast")
	var idle := texture(id, "idle")
	if idle != null:
		frame_height = float(idle.get_height())

	_add(&"idle", ["idle"])
	_add(&"walk", ["walk1", "walk2", "walk3", "walk4", "walk5"])
	_add(&"dash", ["dash", "dash2"])
	for pose: String in ["flash", "strong", "guard", "hurt", "charge", "cast"]:
		_add(StringName(pose), [pose])
	_add(&"ko", ["ko"], true)
	# SUPER: preparo (cast), disparo (release) e volta (recover), conforme o que o personagem tem.
	var release := "blast" if blast_is_body else ("ult" if ult_is_body else "cast")
	_add(&"release", [release])
	_add(&"recover", ["ult" if ult_is_body and release != "ult" else "cast"])
	_add(&"intro", EXPRESSIONS)
	var victory := EXPRESSIONS.duplicate()
	victory.append_array(["front", "back"])
	_add(&"victory", victory)
	if texture(id, JUMP_POSES[0]) != null:
		_add(&"jump", JUMP_POSES)
	_effect_frames(ult_frames, ult_effect, "ult")
	_effect_frames(orb_frames, orb, "orb")
	for face: String in ["face1", "face2", "face3", "face4"]:
		var found := texture(id, face)
		if found != null:
			faces.append(found)


func _effect_frames(into: Array[Texture2D], first: Texture2D, pose: String) -> void:
	if first == null:
		return
	into.append(first)
	for suffix: String in ["_a", "_b"]:
		var found := texture(id, pose + suffix)
		if found != null:
			into.append(found)


## Só entram as poses que existem; animação sem nenhuma cai na pose parada.
func _add(animation: StringName, poses: Array[String], center_on_body: bool = false) -> void:
	var sequence: Array[String] = poses
	var aura := animation == &"charge" and texture(id, AURA_POSES[4]) != null
	# A volta do SUPER só troca quando ela é a própria pose de cast.
	if aura:
		sequence = AURA_POSES
		extended[animation] = true
	elif animation == &"walk" and texture(id, STRIDE_POSES[0]) != null:
		sequence = STRIDE_POSES
		extended[animation] = true
	elif _has_extras(animation) and (animation != &"recover" or poses[0] == "cast"):
		sequence.assign(EXTENDED[animation])
		extended[animation] = true
	var textures: Array[Texture2D] = []
	var names: Array[String] = []
	for pose in sequence:
		var found := texture(id, pose)
		if found != null:
			textures.append(found)
			names.append(pose)
	if textures.is_empty():
		var fallback := texture(id, "idle")
		if fallback == null:
			return
		textures.append(fallback)
		names.append("idle")
	frames.add_animation(animation)
	var offsets := PackedFloat32Array()
	var raised := PackedFloat32Array()
	for i in textures.size():
		frames.add_frame(animation, textures[i])
		var source := texture(id, _anchor_pose(names[i]))
		offsets.append(0.0 if aura else _support_offset(source if source != null else textures[i], center_on_body))
		var extra := pose_path(id, names[i]).begins_with(ROOT_EXTRA)
		raised.append((frame_height - textures[i].get_height()) * 0.5 if extra else 0.0)
	anchors[animation] = offsets
	lifts[animation] = raised


func _has_extras(animation: StringName) -> bool:
	if not EXTENDED.has(animation):
		return false
	for pose: String in EXTENDED[animation]:
		if pose_path(id, pose).begins_with(ROOT_EXTRA) and texture(id, pose) != null:
			return true
	return false


## Quadro extra usa o apoio do original de onde saiu, para não tremer.
func _anchor_pose(pose: String) -> String:
	if pose.begins_with("jump") or pose == "flash_a":
		return JUMP_SOURCE.get(id, "idle")
	if pose.begins_with("strong_"):
		return UPPERCUT_SOURCE.get(id, "strong")
	if pose.begins_with("stride_"):
		return "walk2"
	if pose.begins_with("walk"):
		return pose
	return pose.trim_suffix("_a").trim_suffix("_b")


## Os PNGs têm margens diferentes; alinhar pelo apoio evita o personagem tremer entre poses.
func _support_offset(tex: Texture2D, center_on_body: bool) -> float:
	var image := tex.get_image()
	if image == null:
		return 0.0
	if image.is_compressed():
		image.decompress()
	var size := image.get_size()
	var top := 0 if center_on_body else int(size.y * (1.0 - FEET_BAND))
	var used := image.get_region(Rect2i(0, top, size.x, size.y - top)).get_used_rect()
	if used.size.x <= 0:
		return 0.0
	return used.position.x + used.size.x * 0.5 - size.x * 0.5
