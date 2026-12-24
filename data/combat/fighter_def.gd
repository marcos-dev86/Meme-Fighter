class_name FighterDef
extends Resource
## Atributos de um personagem (createFighter do protótipo).

@export var id: StringName = &""
@export var display_name: String = ""
@export var draw_width: float = 160.0
@export var speed: float = 4.0
@export var dash_speed: float = 16.0
@export var flash_damage: float = 10.0
@export var strong_damage: float = 15.0
@export var ultimate_damage: float = 30.0
@export var max_health: float = 100.0
@export var has_phases: bool = false
@export var no_energy: bool = false
@export var shield_cost: float = 20.0
@export var status_duration_mult: float = 1.0
@export var status_immunities: Array[StringName] = []
## Cada item: {"kind": "burn", "chance": 0.3, "time": 4.0, "on": ["strong"]}
@export var status_procs: Array[Dictionary] = []
## Largura do efeito do SUPER em relação à largura de desenho.
@export var ult_effect_ratio: float = 0.85
## Jeito de concentrar o SUPER: crouch, rise, shake ou expand.
@export var charge_style: StringName = &"crouch"
