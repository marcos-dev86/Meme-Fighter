class_name AttackDef
extends Resource
## Um golpe: tempos das três fases, alcance, energia ganha ao acertar e variação de dano.

@export var id: StringName = &""
@export var startup: float = 0.1
@export var active: float = 0.1
@export var recovery: float = 0.2
@export var reach: float = 75.0
@export var energy_gain: float = 0.0
@export var damage_spread: float = 0.1
## Alcance acima da cabeça (gancho pega quem está pulando baixo).
@export var rise: float = 0.0
## Arremessado: em vez de hitbox no corpo, sai um projétil (a largura vem do reach).
@export var projectile: bool = false
@export var projectile_speed: float = 0.0
