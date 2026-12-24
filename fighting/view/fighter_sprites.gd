class_name FighterSprites
extends RefCounted
## Quadros e texturas de um personagem, carregados de assets/sprites-v2 sem alterar os arquivos.

const ROOT := "res://assets/sprites-v2"
const EXPRESSIONS: Array[String] = ["exp1", "exp2", "exp3", "exp4"]
## Faixa de baixo da imagem usada para achar o centro dos pés.
const FEET_BAND := 0.14

var id: StringName
var frames := SpriteFrames.new()
## Deslocamento horizontal (em px da textura) do apoio do personagem, por animação e quadro.
var anchors: Dictionary[StringName, PackedFloat32Array] = {}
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
	return "%s/%s/%s.png" % [ROOT, fighter_id, pose]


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
	for face: String in ["face1", "face2", "face3", "face4"]:
		var found := texture(id, face)
		if found != null:
			faces.append(found)


## Só entram as poses que existem; animação sem nenhuma cai na pose parada.
func _add(animation: StringName, poses: Array[String], center_on_body: bool = false) -> void:
	var textures: Array[Texture2D] = []
	for pose in poses:
		var found := texture(id, pose)
		if found != null:
			textures.append(found)
	if textures.is_empty():
		var fallback := texture(id, "idle")
		if fallback == null:
			return
		textures.append(fallback)
	frames.add_animation(animation)
	var offsets := PackedFloat32Array()
	for tex in textures:
		frames.add_frame(animation, tex)
		offsets.append(_support_offset(tex, center_on_body))
	anchors[animation] = offsets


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
