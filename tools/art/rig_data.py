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


ORC = {
    "base": (140, 198),
    "hip": (140, 140),
    "parts": {
        "rear_arm": part("torso", (112, 96), [
            (94, 95), (116, 92), (122, 104), (118, 114), (112, 120), (118, 130), (125, 140), (124, 150), (114, 156),
            (102, 154), (96, 150), (94, 156), (80, 156), (80, 122), (86, 114), (88, 102)], joint=12),
        "front_arm": part("torso", (168, 118), [
            (160, 118), (176, 118), (185, 122), (199, 126), (199, 150), (180, 154), (170, 141), (159, 131)], joint=8),
        "leg_back": part("hips", (125, 146), [
            (110, 148), (134, 150), (130, 165), (116, 179), (96, 176), (95, 166), (104, 157)],
            exclusive=False, cut_outline=False),
        "foot_back": part("leg_back", (106, 172), [
            (88, 166), (114, 169), (118, 184), (116, 200), (80, 200), (82, 186)], exclusive=False, cut_outline=False),
        "leg_front": part("hips", (162, 150), [
            (158, 148), (176, 150), (184, 162), (180, 177), (162, 177), (158, 164)],
            exclusive=False, cut_outline=False),
        "foot_front": part("leg_front", (170, 174), [
            (148, 173), (178, 172), (192, 188), (192, 200), (148, 200)], exclusive=False, cut_outline=False),
    },
    "legs_below": 156,
    "crotch": [(130, 150), (162, 150), (166, 179), (132, 179)],
    "fill": [[(158, 118), (170, 118), (168, 138), (158, 136)]],
    "order": ["leg_back", "foot_back", "leg_front", "foot_front", "torso", "front_arm", "rear_arm"],
}

SOLDIER = {
    "base": (75, 193),
    "hip": (85, 108),
    "shadow_from": 193,
    "parts": {
        "rear_arm": part("torso", (60, 70), [
            (44, 60), (64, 56), (76, 66), (74, 76), (60, 83), (58, 92), (61, 106), (67, 115), (67, 128), (48, 131),
            (37, 123), (33, 108), (29, 95), (33, 86), (40, 78)], joint=12),
        "front_arm": part("torso", (110, 82), [
            (107, 80), (118, 88), (123, 98), (134, 106), (134, 123), (117, 124), (110, 112), (108, 98), (105, 87)], joint=8),
        "leg_back": part("hips", (90, 112), [
            (82, 105), (99, 108), (93, 130), (80, 146), (66, 158), (54, 175), (29, 171), (33, 157), (44, 144),
            (58, 135), (72, 121)], joint=16, cut_outline=False),
        "foot_back": part("leg_back", (40, 172), [
            (26, 168), (57, 170), (57, 196), (18, 196), (18, 182)], exclusive=False, cut_outline=False),
        "leg_front": part("hips", (105, 140), [
            (94, 144), (124, 143), (125, 160), (117, 173), (95, 173), (93, 158)], exclusive=False, cut_outline=False),
        "foot_front": part("leg_front", (105, 171), [
            (89, 168), (119, 169), (133, 182), (133, 196), (89, 196)], exclusive=False, cut_outline=False),
    },
    "legs_below": 150,
    "fill": [[(70, 112), (100, 106), (98, 138), (80, 147), (62, 140)]],
    # A coxa de perto passa por cima da saia.
    "order": ["leg_front", "foot_front", "torso", "leg_back", "foot_back", "front_arm", "rear_arm"],
}


# Ninja: o pulo e o gancho saem da guarda (o idle é uma capa fechada, sem pernas).
NINJA_SHADOW = {"top": 174, "hard": 186, "colors": [(27, 22, 38), (33, 29, 43), (20, 18, 27)], "oval": (177, 198),
                "line": 3}
NINJA_ARM = [(134, 122), (144, 114), (150, 122), (158, 130), (170, 134), (178, 142), (177, 152), (168, 158),
             (154, 158), (146, 150), (146, 140), (138, 134)]
NINJA = {
    "source": "guard",
    "base": (90, 184),
    "hip": (95, 140),
    "ground_shadow": NINJA_SHADOW,
    "parts": {
        "front_arm": part("torso", (140, 122), NINJA_ARM, joint=9),
        "leg_back": part("hips", (76, 142), [
            (44, 146), (56, 140), (80, 140), (74, 154), (62, 166), (58, 176), (62, 184), (20, 184), (20, 160),
            (32, 152)], joint=16, cut_outline=False),
        "foot_back": part("leg_back", (40, 166), [(18, 162), (58, 160), (64, 188), (18, 188)],
                          exclusive=False, cut_outline=False),
        "leg_front": part("hips", (112, 140), [
            (100, 140), (132, 136), (142, 148), (143, 164), (136, 174), (145, 177), (145, 184), (110, 184),
            (112, 170), (104, 160), (98, 150)], joint=12, cut_outline=False),
        "foot_front": part("leg_front", (124, 168), [(108, 170), (146, 170), (148, 183), (110, 183)],
                           exclusive=False, cut_outline=False),
    },
    "legs_below": 142,
    "crotch": [(74, 136), (106, 136), (112, 150), (106, 168), (82, 168), (72, 150)],
    "order": ["leg_back", "foot_back", "torso", "leg_front", "foot_front", "front_arm"],
}

# Mystic: túnica inteira, numa peça só; a capa solta balança por deformação.
MYSTIC_SHADOW = {"top": 188, "hard": 195, "colors": [(26, 19, 50), (35, 23, 58), (40, 27, 71), (20, 11, 40)],
                 "oval": (190, 198)}
MYSTIC = {
    "base": (90, 194),
    "hip": (92, 150),
    "ground_shadow": MYSTIC_SHADOW,
    "parts": {},
    "legs_below": 200,
    "still": [(90, 60), (115, 40), (100, 100), (100, 150), (92, 185), (70, 190), (110, 190), (130, 130), (75, 110)],
    "order": ["torso"],
}


def limbs(torso, rear, front, back_leg, front_leg, **extra):
    """Poses para quem tem perna + pé (Gadigago, Orc, Soldado)."""
    return {"torso": torso, "rear_arm": rear, "front_arm": front,
            "leg_back": (back_leg[0], 0, 0), "foot_back": (back_leg[1], 0, 0),
            "leg_front": (front_leg[0], 0, 0), "foot_front": (front_leg[1], 0, 0), **extra}


def dogge(torso, rear, front, back_leg, front_leg, **extra):
    return {"torso": torso, "rear_arm": rear, "front_arm": front,
            "thigh_back": (back_leg[0], 0, 0), "shin_back": (back_leg[1], 0, 0),
            "thigh_front": (front_leg[0], 0, 0), "shin_front": (front_leg[1], 0, 0), **extra}


def ninja(torso, arm, back_leg, front_leg, **extra):
    return {"torso": torso, "front_arm": (arm, 0, 0), "leg_back": (back_leg[0], 0, 0), "foot_back": (back_leg[1], 0, 0),
            "leg_front": (front_leg[0], 0, 0), "foot_front": (front_leg[1], 0, 0), **extra}


def mystic(torso, cape, **extra):
    """cape: (dx, dy) da ponta da capa; positivo em dy desce."""
    dx, dy = cape
    moves = [(8, 95, dx, dy), (45, 55, dx * 0.5, dy * 0.5), (8, 165, dx, dy), (30, 130, dx * 0.6, dy * 0.6),
             (145, 165, -dx * 0.3, dy * 0.5)]
    return {"torso": torso, "warp": moves, **extra}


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
        "jump1": limbs((6, 0, 10), (24, 0, 0), (20, 0, 0), (24, -26), (-24, 28), squash=(1.05, 0.94)),
        "jump2": limbs((-3, 0, -5), (-20, 0, -2), (-26, 3, -1), (4, 14), (-8, -8), squash=(0.96, 1.05), airborne=True),
        "jump3": limbs((5, 0, -2), (40, 0, -3), (-22, 3, -1), (-28, 38), (-32, 34), airborne=True),
        "jump4": limbs((-2, 0, 0), (62, 0, -4), (-30, 4, -2), (10, 12), (-20, 20), airborne=True),
        "jump5": limbs((8, 0, 13), (-12, 0, -1), (32, 0, 1), (32, -38), (-32, 40), squash=(1.08, 0.91)),
        "flash_a": limbs((-6, -3, 1), (-8, 0, 0), (25, -12, -1), (0, 0), (0, 0)),
    },
    "orc": {
        "jump1": limbs((6, 0, 9), (20, 0, 0), (20, 0, 0), (26, -28), (-24, 28), squash=(1.05, 0.94)),
        "jump2": limbs((-3, 0, -5), (-22, 0, -2), (-30, 1, -1), (6, 12), (-8, -8), squash=(0.96, 1.05), airborne=True),
        "jump3": limbs((5, 0, -2), (28, 0, -3), (-34, 1, -1), (30, 36), (-52, 58), airborne=True),
        "jump4": limbs((-2, 0, 0), (40, 0, -4), (-44, 2, -2), (4, 22), (-30, 28), airborne=True),
        "jump5": limbs((8, 0, 11), (-10, 0, -1), (30, 0, 1), (32, -38), (-30, 38), squash=(1.07, 0.92)),
        "flash_a": limbs((-6, -3, 1), (30, -4, 0), (-20, 0, 0), (0, 0), (0, 0)),
    },
    "soldier": {
        "jump1": limbs((6, 0, 10), (22, 0, 0), (20, 0, 0), (16, -22), (-20, 24), squash=(1.04, 0.94)),
        "jump2": limbs((-3, 0, -5), (-20, 0, -2), (-30, 0, -1), (-8, 8), (-10, -6), squash=(0.97, 1.04), airborne=True),
        "jump3": limbs((5, 0, -2), (32, 0, -3), (-35, 0, -1), (26, 38), (-52, 56), airborne=True),
        "jump4": limbs((-2, 0, 0), (48, 0, -4), (-46, 0, -2), (4, 22), (-30, 28), airborne=True),
        "jump5": limbs((8, 0, 12), (-10, 0, -1), (30, 0, 1), (22, -30), (-26, 34), squash=(1.06, 0.92)),
        "flash_a": limbs((-6, -4, 1), (34, -4, 0), (-18, 0, 0), (0, 0), (0, 0)),
    },
    "ninja": {
        "jump1": ninja((6, 0, 9), 20, (14, -14), (-16, 18), squash=(1.05, 0.94)),
        "jump2": ninja((-3, 0, -5), -30, (8, 4), (-8, -4), squash=(0.96, 1.05), airborne=True),
        "jump3": ninja((5, 0, -2), -28, (-12, 14), (-24, 22), airborne=True),
        "jump4": ninja((-2, 0, 0), -40, (4, 8), (-14, 12), airborne=True),
        "jump5": ninja((8, 0, 11), 26, (16, -18), (-18, 22), squash=(1.07, 0.92)),
        "flash_a": ninja((-6, -3, 1), 36, (0, 0), (0, 0)),
    },
    "mystic": {
        "jump1": mystic((7, 0, 8), (-2, 3), squash=(1.07, 0.9)),
        "jump2": mystic((-4, 0, -6), (4, 14), squash=(0.93, 1.08), airborne=True),
        "jump3": mystic((4, 0, -4), (-5, -8), airborne=True),
        "jump4": mystic((-2, 0, 0), (2, -18), squash=(0.97, 1.03), airborne=True),
        "jump5": mystic((8, 0, 6), (-6, -4), squash=(1.1, 0.88)),
        "flash_a": mystic((-6, -3, 1), (5, 2)),
    },
}

RIGS = {"dogge": DOGGE, "gadigago": GADIGAGO, "orc": ORC, "soldier": SOLDIER, "ninja": NINJA, "mystic": MYSTIC}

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
    # Orc e Soldado: corpo parado do idle com o braço esticado do soco do strong.
    "orc": {
        "source": "idle",
        "base": (140, 198),
        "hip": (140, 140),
        "parts": {
            "arm": part("torso", (152, 112), [
                (128, 96), (150, 92), (165, 100), (197, 101), (205, 103), (216, 108), (216, 124), (205, 130),
                (190, 126), (163, 124), (140, 122), (128, 112)], graft=("strong", 12, 4)),
        },
        "legs_below": 200,
        "erase": [[(160, 118), (176, 118), (185, 122), (199, 126), (199, 152), (180, 155), (170, 141), (159, 131)]],
        "order": ["torso", "arm"],
    },
    "soldier": {
        "source": "idle",
        "base": (75, 193),
        "hip": (85, 108),
        "shadow_from": 193,
        "parts": {
            "arm": part("torso", (106, 82), [
                (80, 80), (100, 79), (120, 80), (126, 73), (142, 73), (152, 82), (150, 92), (140, 99), (122, 101),
                (100, 101), (80, 99)], graft=("strong", 26, -7)),
        },
        "legs_below": 200,
        "erase": [[(108, 82), (118, 88), (123, 98), (134, 106), (134, 123), (117, 124), (110, 112), (108, 98)]],
        "order": ["torso", "arm"],
    },
    # Ninja: corpo da guarda (sem o punho parado) com o braço do soco do strong.
    "ninja": {
        "source": "guard",
        "base": (90, 184),
        "hip": (95, 140),
        "ground_shadow": NINJA_SHADOW,
        "widen": 34,
        "parts": {
            "arm": part("torso", (142, 114), [
                (204, 112), (216, 108), (232, 116), (244, 110), (250, 96), (260, 86), (270, 80), (282, 88),
                (298, 92), (314, 104), (315, 152), (300, 162), (262, 164), (246, 152), (242, 140), (228, 138),
                (206, 132)], graft=("strong", -68, -8)),
        },
        "legs_below": 200,
        "erase": [NINJA_ARM],
        "order": ["torso", "arm"],
    },
    "mystic": {
        "source": "idle",
        "base": (90, 194),
        "hip": (92, 150),
        "ground_shadow": MYSTIC_SHADOW,
        # A moldura do idle é estreita para o braço esticado.
        "widen": 34,
        "parts": {
            "arm": part("torso", (110, 82), [
                (190, 90), (215, 90), (234, 88), (246, 80), (252, 70), (264, 66), (292, 66), (304, 82), (304, 112),
                (290, 128), (262, 130), (248, 118), (238, 114), (222, 112), (204, 106), (190, 104)],
                graft=("strong", -79, -17)),
        },
        "legs_below": 200,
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
    "orc": [
        upper((10, -3, 4), (62, -4, 4), (1.07, 0.89)),
        upper((4, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-7, 2, -3), (-52, 14, -2), (0.94, 1.09), behind=True),
        upper((-10, 0, -4), (-68, 16, -6), (0.96, 1.06), behind=True),
        upper((-2, 0, 0), (-18, 4, -2)),
    ],
    "ninja": [
        upper((9, -3, 4), (60, -4, 4), (1.06, 0.9)),
        upper((4, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-7, 2, -3), (-52, 8, -2), (0.95, 1.08), behind=True),
        upper((-10, 0, -4), (-66, 10, -6), (0.96, 1.06), behind=True),
        upper((-2, 0, 0), (-18, 4, -2)),
    ],
    "mystic": [
        upper((8, -3, 4), (60, -4, 4), (1.07, 0.9)),
        upper((3, 0, 2), (28, 0, 2), (1.02, 0.96)),
        upper((-6, 2, -3), (-38, 8, 0), (0.95, 1.07), behind=True),
        upper((-9, 0, -4), (-44, 10, -2), (0.96, 1.05), behind=True),
        upper((-2, 0, 0), (-16, 4, -2)),
    ],
    "soldier": [
        upper((5, -2, 4), (62, -4, 4), (1.05, 0.92)),
        upper((2, 0, 2), (28, 0, 2), (1.02, 0.97)),
        upper((-4, 2, -2), (-58, 4, -2), (0.96, 1.06)),
        upper((-6, 0, -3), (-74, 6, -6), (0.97, 1.04)),
        upper((-1, 0, 0), (-20, 2, -2)),
    ],
}
