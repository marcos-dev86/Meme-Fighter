"""Recortes e poses do boneco. Coordenadas em pixels do idle.png original.

Ângulo positivo gira no sentido horário. Cada pose: parte -> (graus, dx, dy).
"""


def part(parent, pivot, poly, **extra):
    return {"parent": parent, "pivot": pivot, "poly": poly, **extra}


DOGGE = {
    "base": (138, 198),
    "hip": (135, 145),
    "parts": {
        "rear_arm": part("torso", (90, 80), [
            (80, 62), (97, 72), (110, 86), (113, 92), (102, 101), (102, 112), (111, 128), (114, 144), (108, 158),
            (97, 164), (80, 164), (67, 153), (56, 137), (48, 117), (49, 95), (61, 78), (69, 67)], joint=22),
        "front_arm": part("torso", (174, 108), [
            (166, 100), (178, 92), (192, 99), (202, 105), (210, 115), (210, 137), (199, 146), (181, 148),
            (167, 140), (163, 126), (165, 111)], joint=14),
        "thigh_back": part("hips", (128, 148), [
            (112, 138), (142, 142), (142, 160), (130, 172), (120, 176), (102, 170), (100, 158), (106, 148)],
            exclusive=False, cut_outline=False),
        "shin_back": part("thigh_back", (112, 170), [
            (104, 164), (122, 168), (116, 184), (109, 190), (110, 200), (76, 200), (76, 188), (90, 168)],
            exclusive=False, cut_outline=False),
        "thigh_front": part("hips", (156, 148), [
            (138, 142), (170, 138), (184, 158), (184, 172), (156, 176), (150, 166), (138, 156)],
            exclusive=False, cut_outline=False),
        "shin_front": part("thigh_front", (168, 170), [
            (155, 164), (183, 164), (183, 184), (192, 190), (192, 200), (154, 200), (152, 182), (153, 170)],
            exclusive=False, cut_outline=False),
    },
    # O tronco termina no quadril; abaixo disso só as pernas (e a virilha).
    "legs_below": 153,
    "crotch": [(126, 150), (156, 150), (148, 160), (134, 162)],
    "fill": [[(92, 68), (118, 74), (121, 105), (118, 132), (112, 150), (102, 142), (99, 110), (88, 88)],
             [(156, 96), (176, 94), (181, 100), (178, 108), (170, 113), (170, 138), (158, 146), (154, 120)]],
    "order": ["shin_back", "thigh_back", "shin_front", "thigh_front", "torso", "rear_arm", "front_arm"],
}

GADIGAGO = {
    "base": (75, 193),
    "hip": (75, 142),
    "shadow_from": 178,
    "parts": {
        "rear_arm": part("torso", (50, 107), [
            (40, 98), (52, 99), (57, 107), (55, 118), (52, 125), (56, 136), (50, 145), (38, 146), (26, 141),
            (22, 130), (26, 116), (32, 105)], joint=13),
        "front_arm": part("torso", (110, 117), [
            (110, 112), (113, 101), (122, 96), (134, 99), (139, 110), (137, 119), (128, 123), (118, 123), (108, 127)],
            joint=10),
        "leg_back": part("hips", (60, 148), [
            (42, 142), (74, 150), (71, 166), (63, 180), (31, 181), (31, 163), (39, 150)],
            exclusive=False, cut_outline=False),
        "foot_back": part("leg_back", (48, 177), [
            (32, 172), (62, 172), (62, 196), (26, 196), (26, 182)], exclusive=False, cut_outline=False),
        "leg_front": part("hips", (95, 148), [
            (80, 148), (108, 136), (115, 160), (112, 181), (77, 181), (76, 162)],
            exclusive=False, cut_outline=False),
        "foot_front": part("leg_front", (95, 178), [
            (78, 172), (118, 172), (120, 196), (76, 196)], exclusive=False, cut_outline=False),
    },
    "legs_below": 153,
    "crotch": [(62, 150), (90, 150), (82, 160), (70, 161)],
    "fill": [[(44, 98), (62, 100), (66, 130), (62, 146), (48, 148), (44, 130), (42, 110)]],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "rear_arm", "front_arm"],
}


def dogge(torso, rear, front, back_leg, front_leg, **extra):
    return {"torso": torso, "rear_arm": rear, "front_arm": front,
            "thigh_back": (back_leg[0], 0, 0), "shin_back": (back_leg[1], 0, 0),
            "thigh_front": (front_leg[0], 0, 0), "shin_front": (front_leg[1], 0, 0), **extra}


def gadigago(torso, rear, front, back_leg, front_leg, **extra):
    return {"torso": torso, "rear_arm": rear, "front_arm": front,
            "leg_back": (back_leg[0], 0, 0), "foot_back": (back_leg[1], 0, 0),
            "leg_front": (front_leg[0], 0, 0), "foot_front": (front_leg[1], 0, 0), **extra}


# jump1 agacha, jump2 decola, jump3 topo, jump4 cai, jump5 aterrissa.
FRAMES = {
    "dogge": {
        "jump1": dogge((7, 0, 0), (20, 0, 0), (16, 0, 2), (-34, 66), (-26, 46)),
        "jump2": dogge((-3, 0, -5), (-12, 0, -2), (-45, -1, -3), (8, 10), (-6, -4), airborne=True),
        "jump3": dogge((5, 0, -2), (24, -2, -3), (-30, 0, -2), (-38, 72), (-40, 52), airborne=True),
        "jump4": dogge((-2, 0, 0), (34, -2, -5), (-48, 0, -3), (6, 16), (-18, 22), airborne=True),
        "jump5": dogge((10, 0, 0), (-8, 0, -2), (24, 0, 2), (-42, 78), (-34, 56), squash=(1.04, 0.96)),
        "flash_a": dogge((-5, -4, 0), (0, 0, 0), (30, -14, -2), (-10, 18), (-8, 12)),
    },
    "gadigago": {
        "jump1": gadigago((6, 0, 10), (24, 0, 0), (20, 0, 0), (24, -26), (-24, 28), squash=(1.05, 0.94)),
        "jump2": gadigago((-3, 0, -5), (-20, 0, -2), (-26, 3, -1), (4, 14), (-8, -8), squash=(0.96, 1.05), airborne=True),
        "jump3": gadigago((5, 0, -2), (40, 0, -3), (-22, 3, -1), (-28, 38), (-32, 34), airborne=True),
        "jump4": gadigago((-2, 0, 0), (62, 0, -4), (-30, 4, -2), (10, 12), (-20, 20), airborne=True),
        "jump5": gadigago((8, 0, 13), (-12, 0, -1), (32, 0, 1), (32, -38), (-32, 40), squash=(1.08, 0.91)),
        "flash_a": gadigago((-6, -3, 1), (-8, 0, 0), (25, -12, -1), (0, 0), (0, 0)),
    },
}

RIGS = {"dogge": DOGGE, "gadigago": GADIGAGO}

# ---------------------------------------------------------------- Gancho (golpe forte)
# Recortado do strong.png: o braço do soco gira de baixo para cima.
UPPERCUTS = {
    "dogge": {
        "base": (75, 193),
        "hip": (80, 145),
        "parts": {
            "arm": part("torso", (116, 92), [
                (108, 78), (126, 74), (150, 74), (160, 68), (180, 68), (189, 80), (188, 96), (178, 103), (158, 102),
                (140, 106), (124, 110), (108, 106)], exclusive=False, cut_outline=False),
        },
        "legs_below": 200,
        "erase": [[(127, 66), (195, 62), (195, 112), (127, 112)]],
        "order": ["torso", "arm"],
    },
    "gadigago": {
        "base": (125, 193),
        "hip": (130, 145),
        "shadow_from": 178,
        "parts": {
            "arm": part("torso", (165, 118), [
                (163, 106), (188, 102), (195, 93), (216, 91), (229, 97), (229, 123), (206, 127), (192, 122),
                (178, 125), (162, 132)], joint=10),
        },
        "legs_below": 200,
        "fill": [[(150, 100), (167, 104), (165, 134), (150, 140)]],
        "order": ["torso", "arm"],
    },
}


def upper(torso, arm, squash=(1.0, 1.0), behind=False):
    frame = {"torso": torso, "arm": arm, "squash": squash}
    if behind:
        # Braço atrás do corpo: a raiz fica escondida e o rosto nunca é coberto.
        frame["order"] = ["arm", "torso"]
    return frame


# 1 agacha, 2 sobe, 3 topo (golpe), 4 passa do ponto, 5 volta.
UPPERCUT_FRAMES = {
    "dogge": [
        upper((10, -4, 4), (82, -8, 8), (1.06, 0.9)),
        upper((4, 0, 2), (30, 4, 4), (1.02, 0.96)),
        upper((-8, 2, -3), (-55, 8, 2), (0.95, 1.08), behind=True),
        upper((-11, 0, -4), (-66, 10, -4), (0.96, 1.06), behind=True),
        upper((-2, 0, 0), (-22, 6, -2)),
    ],
    "gadigago": [
        upper((10, -3, 4), (66, 2, 0), (1.08, 0.88), behind=True),
        upper((4, 0, 2), (30, 2, 0), (1.02, 0.96), behind=True),
        upper((-7, 2, -3), (-55, 4, 0), (0.93, 1.1), behind=True),
        upper((-10, 0, -4), (-66, 6, -4), (0.95, 1.07), behind=True),
        upper((-2, 0, 0), (-24, 0, -2), behind=True),
    ],
}
