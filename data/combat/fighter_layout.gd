class_name FighterLayout
extends RefCounted
## Proporção largura/altura de cada lutador na arena (getLayoutAspect do protótipo).
## Os que não estão na lista usam a proporção da própria imagem parada.
## Orc: no protótipo era 27/23 e ficava pequenino; a pedido do autor tem o porte do Soldado.

const ASPECTS: Dictionary[StringName, float] = {
	&"dogge": 146.0 / 164.0, &"gadigago": 237.0 / 359.0, &"orc": 21.0 / 26.0, &"soldier": 21.0 / 26.0,
	&"dogking": 110.0 / 118.0, &"tank": 124.0 / 122.0, &"ninja": 172.0 / 240.0, &"mystic": 158.0 / 300.0,
	&"cara_tranquilo": 134.0 / 235.0, &"troll_face": 170.0 / 337.0, &"sahur": 92.0 / 186.0,
	&"sahur_god": 170.0 / 216.0, &"sahur_evil": 160.0 / 224.0,
}


static func aspect(id: StringName) -> float:
	if ASPECTS.has(id):
		return ASPECTS[id]
	var idle := FighterSprites.texture(id, "idle")
	return float(idle.get_width()) / idle.get_height() if idle != null else 1.0
