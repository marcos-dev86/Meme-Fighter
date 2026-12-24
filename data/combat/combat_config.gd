class_name CombatConfig
extends RefCounted
## Constantes do combate, portadas do protótipo (Fighter.ts e BattleScreen.tsx).
## Velocidades e gravidade estão em "pixels por quadro de 60 Hz", como no original;
## a simulação multiplica por frame_scale = delta * 60.

const ARENA_SIZE := Vector2(1280, 720)
const BOUND_LEFT := 50.0
const BOUND_RIGHT := 1230.0
const SPAWN_P1_X := 200.0
const SPAWN_P2_X := 900.0

const GRAVITY := 0.8
const JUMP_POWER := 15.0
const HURTBOX_WIDTH_RATIO := 0.625
const HURTBOX_OFFSET_RATIO := 0.1875
const SEPARATION_MARGIN := 3.0

const DASH_DURATION := 0.18
const DASH_COOLDOWN := 0.26
const DOUBLE_TAP_WINDOW := 0.3

const MAX_ENERGY := 100.0
const CHARGE_PER_SECOND := 90.0
const SHIELD_COST := 20.0
const SHIELD_REDUCTION := 0.8
const BLOCK_HITSTUN := 0.12
const HITSTUN_BASE := 0.22
const HITSTUN_PER_DAMAGE := 0.012

const BURN_DPS := 4.5
const POISON_DPS := 2.4
const FREEZE_SPEED := 0.45

const HIT_FLASH_TIME := 0.13
const HIT_REACT_TIME := 0.17
const WALK_FRAME_TIME := 0.12

const CRIT_CHANCE := 0.05
const CRIT_MULT := 1.75
const CRIT_CHANCE_CAP := 0.9

const PHASE2_HEALTH_RATIO := 0.5
const PHASE2_INVULN := 1.1

const INTRO_TIME := 1.4
## Parte final da introdução em que o letreiro troca de "ROUND" para "LUTEM!".
const FIGHT_CALL_TIME := 0.52
const ROUND_END_TIME := 1.8
const FINAL_ROUND_TIE_BREAK := 5


## Altura dos pés em cada cenário (stages.ts).
static func feet_y(stage: int) -> float:
	match stage:
		2:
			return 670.0
		3:
			return 630.0
		8:
			return 612.0
	return 600.0
