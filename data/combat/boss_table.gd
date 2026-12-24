class_name BossTable
extends RefCounted
## Chefes do protótipo (bossState.ts): quem luta, onde, com que força e quem libera ao cair.

const BOSSES: Array[Dictionary] = [
	{"id": "boss_main", "name": "Sombra Ladra-Memes", "fighter": &"ninja", "stage": 2, "hp": 1.0, "dmg": 1.0, "unlock": "ninja"},
	{"id": "boss_chill", "name": "Cara Tranquilo", "fighter": &"cara_tranquilo", "stage": 1, "hp": 0.9, "dmg": 0.8, "unlock": "cara_tranquilo"},
	{"id": "boss_sahur", "name": "Sahur", "fighter": &"sahur", "stage": 2, "hp": 1.0, "dmg": 0.9, "unlock": "sahur"},
	{"id": "boss_misteriosa", "name": "Encapuzado Misterioso", "fighter": &"mystic", "stage": 7, "hp": 1.3, "dmg": 1.1, "unlock": "mystic"},
	{"id": "boss_troll", "name": "Troll Face", "fighter": &"troll_face", "stage": 8, "hp": 1.2, "dmg": 1.0, "unlock": "troll_face"},
	{"id": "boss_camp", "name": "Capitão Ferro", "fighter": &"soldier", "stage": 10, "hp": 1.0, "dmg": 1.0, "unlock": "soldier"},
	{"id": "boss_fragments", "name": "Dragão da Floresta", "fighter": &"green_dragon", "stage": 9, "hp": 1.6, "dmg": 1.2, "unlock": "green_dragon"},
	{"id": "boss_chill_2", "name": "Cara Tranquilo", "fighter": &"cara_tranquilo", "stage": 9, "hp": 1.6, "dmg": 1.2},
	{"id": "boss_dogisland", "name": "Rei dos Cães", "fighter": &"dogking", "stage": 11, "hp": 1.0, "dmg": 1.0, "unlock": "dogking"},
	{"id": "boss_sahur_god", "name": "Sahur God", "fighter": &"sahur_god", "stage": 5, "hp": 1.5, "dmg": 1.15, "unlock": "sahur_god"},
	{"id": "boss_gelo", "name": "Dragão do Gelo", "fighter": &"ice_dragon", "stage": 5, "hp": 2.0, "dmg": 1.35, "unlock": "ice_dragon"},
	{"id": "boss_vulcao", "name": "Guardião do Vulcão", "fighter": &"tank", "stage": 4, "hp": 1.0, "dmg": 1.0, "unlock": "tank"},
	{"id": "boss_sahur_evil", "name": "Sahur Evil", "fighter": &"sahur_evil", "stage": 4, "hp": 1.9, "dmg": 1.3, "unlock": "sahur_evil"},
	{"id": "boss_trevas", "name": "Dragão Sombrio", "fighter": &"shadow_dragon", "stage": 6, "hp": 2.6, "dmg": 1.5, "unlock": "shadow_dragon"},
	{"id": "boss_sea_beast", "name": "Sea Beast", "fighter": &"sea_beast", "stage": 13, "hp": 2.4, "dmg": 1.4, "unlock": "poseidon"},
]


static func find(id: String) -> Dictionary:
	for boss in BOSSES:
		if boss["id"] == id:
			return boss
	return {}
