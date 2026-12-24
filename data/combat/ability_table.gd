class_name AbilityTable
extends RefCounted
## Passiva de luta de cada personagem (abilities.ts do protótipo, parte de Versus).
## Vale sempre para o jogador e, na luta livre, também para o adversário.

const ALL_ATTACKS: Array[StringName] = [&"flash", &"strong", &"ultimate"]

const ABILITIES: Dictionary = {
	&"dogge": {"id": &"segundo_folego", "second_wind": 0.25},
	&"gadigago": {"id": &"soco_certeiro", "crit_bonus": 0.18},
	&"orc": {"id": &"casca_grossa", "damage_taken": 0.85},
	&"soldier": {"id": &"disciplina_ferro", "start_energy": 35.0, "shield_cost": 0.6},
	&"dogking": {"id": &"uivo_real", "procs": [
		{"kind": &"stun", "chance": 0.15, "time": 0.9, "on": ALL_ATTACKS}]},
	&"tank": {"id": &"pele_de_rocha", "immune": [&"burn", &"poison"]},
	&"ninja": {"id": &"passo_de_sombra", "dash_cooldown": 0.5, "dash_speed": 1.15},
	&"mystic": {"id": &"mente_aberta", "extra_lives": 1},
	&"green_dragon": {"id": &"raizes_firmes", "status_duration": 0.5, "immune": [&"freeze"]},
	&"ice_dragon": {"id": &"toque_de_gelo", "procs": [
		{"kind": &"freeze", "chance": 0.08, "time": 2.0, "on": [&"flash"]},
		{"kind": &"freeze", "chance": 0.14, "time": 2.0, "on": [&"strong"]},
		{"kind": &"freeze", "chance": 0.3, "time": 2.0, "on": [&"ultimate"]}]},
	&"shadow_dragon": {"id": &"sede_de_sombra", "lifesteal": 0.07},
	&"troll_face": {"id": &"pegadinha_de_sorte", "dodge": 0.12},
	&"cara_tranquilo": {"id": &"cara_de_paisagem", "ult_taken": 0.7},
	&"sahur": {"id": &"batida_contagiante", "energy_gain": 1.4},
	&"sahur_god": {"id": &"halo_radiante", "block_heal": 0.03},
	&"poseidon": {"id": &"mare_contraria", "block_energy": 10.0},
	&"sahur_evil": {"id": &"brasa_no_calor", "burn_dot": 1.5, "immune": [&"burn"], "procs": [
		{"kind": &"burn", "chance": 0.25, "time": 4.0, "on": [&"flash", &"strong"]},
		{"kind": &"burn", "chance": 0.6, "time": 4.5, "on": [&"ultimate"]}]},
}
