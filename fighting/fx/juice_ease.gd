class_name JuiceEase
extends RefCounted
## Curvas de suavização dos efeitos (ease.ts). Tempo em 0..1.


static func out_cubic(t: float) -> float:
	return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)


static func in_out_sine(t: float) -> float:
	return -(cos(PI * clampf(t, 0.0, 1.0)) - 1.0) * 0.5


## Passa um pouco do alvo e volta.
static func out_back(t: float) -> float:
	var x := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + 2.70158 * x * x * x + 1.70158 * x * x
