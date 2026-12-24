class_name ItemTable
extends RefCounted
## Itens de luta do Versus, com os valores do protótipo (cura e energia já com o bônus de raridade).

const POOL: Array[StringName] = [
	&"potion_hp_s", &"health_potion", &"potion_hp_l", &"potion_en_s", &"potion_en_l",
	&"potion_guard", &"power_brew", &"energizante", &"chili", &"w_bomb",
]
const OFFER_SIZE := 4
const PICK_COUNT := 2
const ITEMS: Dictionary[StringName, Dictionary] = {
	&"potion_hp_s": {"effect": &"heal", "value": 20.0, "icon": "pot_r_s"},
	&"health_potion": {"effect": &"heal", "value": 47.0, "icon": "pot_r_m"},
	&"potion_hp_l": {"effect": &"heal", "value": 88.0, "icon": "pot_r_l"},
	&"potion_en_s": {"effect": &"energy", "value": 30.0, "icon": "pot_y_s"},
	&"potion_en_l": {"effect": &"energy", "value": 110.0, "icon": "pot_y_l"},
	&"potion_guard": {"effect": &"guard", "value": 0.75, "icon": "pot_p_m"},
	&"power_brew": {"effect": &"damage", "value": 1.3, "icon": "pot_p_l"},
	&"energizante": {"effect": &"speed", "value": 1.2, "icon": "pot_p_s"},
	&"chili": {"effect": &"damage", "value": 1.15, "icon": "chili"},
	&"w_bomb": {"effect": &"bomb", "value": 25.0, "icon": "w_bomb"},
}
## Nomes em pt, en, es, fr e ja (itemNames.ts).
const NAMES: Dictionary[StringName, Array] = {
	&"potion_hp_s": ["Poção de Vida P", "Small Health Potion", "Poción de Vida P", "Petite potion de vie", "回復ポーション小"],
	&"health_potion": ["Poção de Vida M", "Medium Health Potion", "Poción de Vida M", "Potion de vie moyenne", "回復ポーション中"],
	&"potion_hp_l": ["Poção de Vida G", "Large Health Potion", "Poción de Vida G", "Grande potion de vie", "回復ポーション大"],
	&"potion_en_s": ["Poção de Energia P", "Small Energy Potion", "Poción de Energía P", "Petite potion d’énergie", "エネルギーポーション小"],
	&"potion_en_l": ["Poção de Energia G", "Large Energy Potion", "Poción de Energía G", "Grande potion d’énergie", "エネルギーポーション大"],
	&"potion_guard": ["Poção de Guarda", "Guard Potion", "Poción de Guardia", "Potion de garde", "ガードポーション"],
	&"power_brew": ["Poção de Fúria", "Fury Potion", "Poción de Furia", "Potion de fureur", "激昂ポーション"],
	&"energizante": ["Poção de Velocidade", "Speed Potion", "Poción de Velocidad", "Potion de vitesse", "スピードポーション"],
	&"chili": ["Pimenta", "Chili Pepper", "Chile", "Piment", "唐辛子"],
	&"w_bomb": ["Bomba", "Bomb", "Bomba", "Bombe", "爆弾"],
}
const LANGUAGES: Array[String] = ["pt", "en", "es", "fr", "ja"]


static func display_name(id: StringName, language: String) -> String:
	var names: Array = NAMES.get(id, [])
	if names.is_empty():
		return String(id)
	return String(names[maxi(0, LANGUAGES.find(language))])


static func icon_path(id: StringName) -> String:
	return "res://assets/items/%s.png" % String(ITEMS[id]["icon"]) if ITEMS.has(id) else ""
