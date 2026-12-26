#!/usr/bin/env python3
"""Ciclo de andar com as duas pernas se mexendo (Dogge, Soldado, Gadigago e Ninja).

Nos quadros originais desses quatro a mesma perna fica sempre na frente. Aqui o
tronco vem de um walk original e a perna é recortada dele e usada duas vezes:
de perto e de longe (mais escura), meio ciclo atrasada.
Saída: assets/sprites-v2-extra/<personagem>/stride_0..stride_9.png.
Uso: python3 tools/art/stride.py [--force] [personagem ...]
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import binary_dilation, distance_transform_edt, label

from extra_frames import warp
from rig import Rig
from rig_data import RIGS

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/sprites-v2"
OUT = ROOT / "assets/sprites-v2-extra"
FRAMES = 10
OUTLINE = (14, 9, 6, 255)


def mask_of(shape, polygon):
    image = Image.new("1", (shape[1], shape[0]))
    ImageDraw.Draw(image).polygon(polygon, fill=1)
    return np.array(image) & True


def cut(img, mask):
    out = np.zeros_like(img)
    out[mask] = img[mask]
    groups, count = label(out[..., 3] > 0, structure=np.ones((3, 3)))
    if count:
        sizes = np.bincount(groups.ravel())
        out[(sizes[groups] < 60) & (groups > 0)] = 0
    return out


def palette_of(img):
    return np.unique(img[img[..., 3] > 250][:, :3], axis=0).astype(float)


def tint(layer, palette, factor):
    """Clareia ou escurece uma perna usando só cores que o sprite já tem."""
    out = layer.copy()
    solid = out[..., 3] > 0
    wanted = out[solid][:, :3] * np.array(factor)
    nearest = ((wanted[:, None, :] - palette[None, :, :]) ** 2).sum(2).argmin(1)
    out[solid, :3] = palette[nearest]
    return out


def place(layer, pivot, target, angle):
    """Leva o ponto pivot até target, girando angle radianos (nearest, sem cor nova)."""
    c, s = np.cos(angle), np.sin(angle)
    move = np.array([[1, 0, target[0]], [0, 1, target[1]], [0, 0, 1.0]])
    turn = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])
    back = np.array([[1, 0, -pivot[0]], [0, 1, -pivot[1]], [0, 0, 1.0]])
    inverse = np.linalg.inv(move @ turn @ back)
    image = Image.fromarray(layer, "RGBA")
    return image.transform(image.size, Image.Transform.AFFINE, tuple(inverse[:2].ravel()), Image.Resampling.NEAREST)


def outlined(layers, hip):
    """Junta a perna e fecha o contorno, menos junto do quadril, onde ela se funde ao tronco."""
    leg = Image.new("RGBA", layers[0].size)
    for layer in layers:
        leg.alpha_composite(layer)
    out = np.array(leg)
    solid = out[..., 3] > 100
    edge = solid & binary_dilation(~solid, iterations=2) & (out[..., :3].astype(int).sum(2) > 200)
    ys, xs = np.mgrid[0:out.shape[0], 0:out.shape[1]]
    edge &= (ys > hip[1] + 5) | (xs < hip[0] - 14)
    out[edge] = OUTLINE
    return Image.fromarray(out, "RGBA")


def merge_hip(canvas, leg, hip, radius=27):
    """Cola a perna no tronco sem deixar riscos de contorno soltos dentro da bacia."""
    under, over = np.array(canvas), np.array(leg)
    ys, xs = np.mgrid[0:over.shape[0], 0:over.shape[1]]
    near = (xs - hip[0]) ** 2 + (ys - hip[1]) ** 2 < radius ** 2
    stray = near & (over[..., 3] > 0) & (over[..., :3].astype(int).sum(2) < 200)
    over[stray & (under[..., 3] > 250) & (under[..., :3].astype(int).sum(2) > 200)] = 0
    canvas.alpha_composite(Image.fromarray(over, "RGBA"))


def close_outline(canvas):
    """Contorno de 1 px onde o recorte deixou cor clara encostada no fundo."""
    out = np.array(canvas)
    solid = out[..., 3] > 100
    out[solid & binary_dilation(~solid) & (out[..., :3].astype(int).sum(2) > 200)] = OUTLINE
    return Image.fromarray(out, "RGBA")


def direction(vector):
    return np.arctan2(vector[1], vector[0])


def leg_layers(cfg, parts, hip, ankle, toe_tilt):
    """Cinemática inversa: o joelho sempre dobra para a frente."""
    thigh = np.subtract(cfg["thigh_knee"], cfg["hip"])
    shin = np.subtract(cfg["shin_ankle"], cfg["shin_knee"])
    thigh_len, shin_len = np.linalg.norm(thigh), np.linalg.norm(shin)
    reach = ankle - hip
    dist = min(np.linalg.norm(reach), thigh_len + shin_len - 0.5)
    bend = np.arccos(np.clip((thigh_len ** 2 + dist ** 2 - shin_len ** 2) / (2 * thigh_len * dist), -1, 1))
    a = direction(reach) - bend
    knee = hip + thigh_len * np.array((np.cos(a), np.sin(a)))
    foot_at = hip + reach / np.linalg.norm(reach) * dist
    return [
        place(parts["thigh"], cfg["hip"], hip, a - direction(thigh)),
        place(parts["shin"], cfg["shin_knee"], knee, direction(foot_at - knee) - direction(shin)),
        place(parts["foot"], cfg["foot_ankle"], foot_at, toe_tilt),
    ]


def stretch(layer, pivot, end, target, target_end, width):
    """Gira e estica a perna inteira para ligar o quadril ao tornozelo (perna curta, sem joelho)."""
    base, wanted = np.subtract(end, pivot), np.subtract(target_end, target)
    turn = lambda a: np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1.0]])
    matrix = np.array([[1, 0, target[0]], [0, 1, target[1]], [0, 0, 1.0]]) @ turn(direction(wanted)) \
        @ np.diag((np.linalg.norm(wanted) / np.linalg.norm(base), width, 1.0)) @ turn(-direction(base)) \
        @ np.array([[1, 0, -pivot[0]], [0, 1, -pivot[1]], [0, 0, 1.0]])
    inverse = np.linalg.inv(matrix)
    image = Image.fromarray(layer, "RGBA")
    return image.transform(image.size, Image.Transform.AFFINE, tuple(inverse[:2].ravel()), Image.Resampling.NEAREST)


def stubby_layers(cfg, parts, hip, ankle, toe_tilt):
    return [
        stretch(parts["leg"], cfg["hip"], cfg["leg_ankle"], hip, ankle, cfg.get("thickness", 1.0)),
        place(parts["foot"], cfg["foot_ankle"], ankle, toe_tilt),
    ]


def ankle_at(cfg, phase, hip_x):
    """Metade do ciclo apoiada indo para trás; metade no ar voltando para a frente."""
    stride, ground = cfg["stride"], cfg["ground"]
    if phase < 0.5:
        return np.array((hip_x + stride - 4 * stride * phase, ground)), 0.0
    swing = (phase - 0.5) / 0.5
    tilt = np.radians(16) * np.sin(2 * np.pi * swing)
    return np.array((hip_x - stride + 2 * stride * swing, ground - cfg["lift"] * np.sin(np.pi * swing))), tilt


# ---------------------------------------------------------------- Dogge (walk2.png)
def dogge_torso(img, phase):
    """Tudo acima do quadril mais a bacia, com um leve balanço dos braços."""
    keep = mask_of(img.shape, [(40, 136), (88, 134), (82, 144), (66, 150), (50, 147), (42, 142)])
    keep[:140] = True
    swing = 5.0 * np.cos(2 * np.pi * phase)
    return warp(cut(img, keep), [(20, 126, -swing, 0), (14, 108, -swing * 0.6, 0), (124, 114, swing, 0), (122, 100, swing * 0.6, 0)],
                [(75, 25), (95, 45), (70, 90), (60, 135), (85, 125)])


DOGGE = {
    "source": "walk2",
    "hip": (60.0, 139.0),
    "thigh_knee": (82.0, 164.0), "shin_knee": (82.0, 164.0), "shin_ankle": (89.0, 186.0), "foot_ankle": (89.0, 186.0),
    "thigh": [(43, 127), (64, 126), (78, 141), (91, 154), (98, 168), (90, 173), (75, 173), (64, 164), (50, 155), (41, 141)],
    "shin": [(72, 157), (95, 157), (97, 172), (98, 184), (98, 191), (92, 197), (80, 197), (73, 182), (67, 168), (68, 161)],
    "foot": [(82, 182), (97, 182), (102, 177), (112, 177), (118, 184), (116, 193), (101, 197), (84, 200), (80, 192)],
    "torso": dogge_torso,
    "far_hip": (-6.0, -2.0),
    "near_tint": None,
    "far_tint": {"thigh": (0.8, 0.7, 0.6), "shin": (0.8, 0.7, 0.6), "foot": (0.8, 0.7, 0.6)},
    "center": 4.0, "ground": 183.0, "stride": 32.0, "lift": 11.0, "bob": 4.0, "arm_top": 0,
}


# ---------------------------------------------------------------- Soldado (walk2.png)
def soldier_torso(img, phase):
    """Tronco, braços e capa do original; a saia vermelha é completada onde a coxa passava."""
    keep = mask_of(img.shape, [(168, 100), (197, 100), (197, 127), (168, 127)])
    keep[:118] = True
    upper = cut(img, keep)
    skirt = Image.new("RGBA", (img.shape[1], img.shape[0]))
    draw = ImageDraw.Draw(skirt)
    sway = int(round(3 * np.sin(4 * np.pi * phase)))
    dark, light = tuple(img[138, 160]), tuple(img[126, 170])
    draw.polygon([(134, 115), (172, 116), (180 + sway, 141), (168 + sway, 147), (158, 142), (148 - sway, 152),
                  (136 - sway, 146), (128 - sway, 134)], fill=dark, outline=OUTLINE)
    draw.polygon([(160, 118), (170, 118), (176 + sway, 140), (166 + sway, 143)], fill=light)
    skirt.alpha_composite(Image.fromarray(upper, "RGBA"))
    return np.array(skirt)


SOLDIER = {
    "source": "walk2",
    "hip": (146.0, 124.0),
    "thigh_knee": (125.0, 147.0), "shin_knee": (180.0, 146.0), "shin_ankle": (179.0, 169.0), "foot_ankle": (178.0, 171.0),
    "thigh": [(120, 126), (134, 116), (152, 119), (152, 132), (143, 143), (133, 152), (119, 149), (117, 136)],
    "shin": [(166, 136), (185, 134), (197, 141), (198, 155), (191, 160), (191, 172), (170, 172), (169, 158), (165, 148)],
    "foot": [(163, 167), (191, 165), (193, 174), (208, 178), (208, 193), (163, 193)],
    "torso": soldier_torso,
    "far_hip": (5.0, -1.0),
    # Canela e bota foram recortadas da perna de longe: clareiam na de perto.
    "near_tint": {"shin": (1.5, 1.5, 1.35), "foot": (1.25, 1.25, 1.2)},
    "far_tint": {"thigh": (0.55, 0.6, 0.78), "shin": (0.8, 0.8, 0.88), "foot": (0.8, 0.8, 0.85)},
    # Pedaços da saia que vieram junto no recorte da coxa.
    "drop_red": ("thigh", "shin"),
    "center": -6.0, "ground": 171.0, "stride": 31.0, "lift": 14.0, "bob": 3.0, "arm_top": 124,
    "shadow": 196,
}

# ---------------------------------------------------------------- Gadigago (walk3.png, tênis do walk4)
def gadigago_torso(img, phase):
    """O nugget inteiro com os punhos, que balançam ao contrário das pernas."""
    keep = mask_of(img.shape, [(42, 139), (94, 139), (90, 147), (81, 153), (68, 157), (58, 155), (48, 148)])
    keep |= mask_of(img.shape, [(18, 100), (64, 100), (66, 140), (58, 147), (42, 147), (24, 141)])
    keep |= mask_of(img.shape, [(92, 139), (124, 139), (119, 146), (97, 147)])
    keep[:140] = True
    swing = 5.0 * np.cos(2 * np.pi * phase)
    return warp(cut(img, keep), [(34, 130, swing, 0), (48, 134, swing, 0), (114, 132, -swing * 0.8, 0)],
                [(75, 50), (90, 90), (80, 125), (60, 70), (72, 148)])


GADIGAGO = {
    "source": "walk3",
    "hip": (74.0, 148.0),
    "leg_ankle": (96.0, 178.0),
    "leg": [(62, 147), (78, 143), (91, 148), (99, 157), (103, 166), (104, 173), (100, 178), (91, 183), (85, 180),
            (77, 168), (66, 161), (60, 153)],
    # O tênis do walk3 está empinado; o do walk4 já vem reto.
    "foot_from": "walk4",
    "foot": [(160, 174), (164, 170), (171, 171), (177, 170), (180, 165), (187, 167), (191, 171), (198, 174),
             (202, 181), (198, 186), (185, 185), (175, 183), (161, 181)],
    "foot_ankle": (174.0, 171.0),
    "layers": stubby_layers,
    "thickness": 1.15, "hip_radius": 12,
    "torso": gadigago_torso,
    "far_hip": (-7.0, -2.0),
    "near_tint": None,
    "far_tint": {"leg": (0.82, 0.55, 0.45), "foot": (0.74, 0.74, 0.74)},
    "center": -5.0, "ground": 179.0, "stride": 25.0, "lift": 13.0, "bob": 4.0, "arm_top": 0,
    "shadow": 193, "oval_shadow": True,
    # O quadro pronto ocupa a mesma moldura do walk2, que dá o apoio no jogo.
    "canvas": "walk2", "shift": 78,
}

CHARACTERS = {"dogge": DOGGE, "soldier": SOLDIER, "gadigago": GADIGAGO}

# O Ninja anda agachado, com os pés afastados: cada perna dá o seu passo sem cruzar com a outra.
# Usa o mesmo boneco de recorte do pulo (rig_data.NINJA), tirado da guarda.
RIG_WALKS = {"ninja": {"stride": 12.0, "lift": 12.0, "arm": 7.0}}


def step(cfg, phase):
    """Quanto o pé anda e sobe: metade do ciclo no chão indo para trás, metade no ar."""
    if phase < 0.5:
        return cfg["stride"] * (1.0 - 4.0 * phase), 0.0
    swing = (phase - 0.5) / 0.5
    return cfg["stride"] * (2.0 * swing - 1.0), cfg["lift"] * np.sin(np.pi * swing)


def build_rig_walk(char, force):
    cfg = RIG_WALKS[char]
    spec = RIGS[char]
    rig = Rig(np.array(Image.open(SRC / char / f"{spec['source']}.png").convert("RGBA")), spec)
    folder = OUT / char
    folder.mkdir(parents=True, exist_ok=True)
    for index in range(FRAMES):
        path = folder / f"stride_{index}.png"
        if path.exists() and not force:
            continue
        phase = index / FRAMES
        frame = {"torso": (0, 0, -2.0 * abs(np.sin(2 * np.pi * phase))),
                 "front_arm": (cfg["arm"] * np.cos(2 * np.pi * phase), 0, 0)}
        for side, offset in (("front", 0.0), ("back", 0.5)):
            x, lift = step(cfg, (phase + offset) % 1.0)
            # Agachado, a perna desliza inteira: girar um apoio tão aberto faria o corpo pular.
            frame[f"leg_{side}"] = (0, round(x), -round(lift))
        Image.fromarray(rig.pose(frame), "RGBA").save(path, optimize=True)


def ground_shadow(cfg, img, ankles):
    """Sombra sob cada pé, na cor da sombra desenhada no original."""
    layer = Image.new("RGBA", (img.shape[1], img.shape[0]))
    if "shadow" not in cfg:
        return layer
    row = cfg["shadow"]
    solid = np.nonzero(img[row:, :, 3] > 200)
    color = tuple(img[row + solid[0][0], solid[1][0]])
    draw = ImageDraw.Draw(layer)
    for ankle in ankles:
        x = int(round(ankle[0]))
        if cfg.get("oval_shadow"):
            draw.ellipse([x - 18, row - 1, x + 28, row + 5], fill=color)
        else:
            draw.rectangle([x - 14, row, x + 26, row + 2], fill=color)
    return layer


def build(char, force):
    if char in RIG_WALKS:
        build_rig_walk(char, force)
        return
    cfg = CHARACTERS[char]
    img = np.array(Image.open(SRC / char / f"{cfg['source']}.png").convert("RGBA"))
    colors = palette_of(img)
    layers = cfg.get("layers", leg_layers)
    parts = {name: cut(img, mask_of(img.shape, cfg[name])) for name in ("thigh", "shin", "leg") if name in cfg}
    feet = img
    if "foot_from" in cfg:
        feet = np.array(Image.open(SRC / char / f"{cfg['foot_from']}.png").convert("RGBA"))
        feet = np.array(Image.fromarray(feet).crop((0, 0, img.shape[1], img.shape[0])))
    parts["foot"] = cut(feet, mask_of(feet.shape, cfg["foot"]))
    for name in cfg.get("drop_red", ()):
        rgb = parts[name][..., :3].astype(int)
        red = (rgb[..., 0] > 80) & (rgb[..., 0] > 2 * rgb[..., 1]) & (parts[name][..., 3] > 0)
        good = (parts[name][..., 3] > 250) & ~red & (rgb.sum(2) > 200)
        _, (iy, ix) = distance_transform_edt(~good, return_indices=True)
        parts[name][red] = parts[name][iy[red], ix[red]]
    near = dict(parts)
    for name, factor in (cfg["near_tint"] or {}).items():
        near[name] = tint(parts[name], colors, factor)
    far = dict(parts)
    for name, factor in cfg["far_tint"].items():
        far[name] = tint(parts[name], colors, factor)
    folder = OUT / char
    folder.mkdir(parents=True, exist_ok=True)
    hip = np.array(cfg["hip"])
    for index in range(FRAMES):
        path = folder / f"stride_{index}.png"
        if path.exists() and not force:
            continue
        phase = index / FRAMES
        bob = np.array((0.0, -cfg["bob"] * abs(np.sin(2 * np.pi * phase))))
        upper = cfg["torso"](img, phase)
        near_hip = hip + bob
        far_hip = hip + np.array(cfg["far_hip"]) + bob
        far_ankle, far_tilt = ankle_at(cfg, (phase + 0.5) % 1.0, hip[0] + cfg["center"])
        near_ankle, near_tilt = ankle_at(cfg, phase, hip[0] + cfg["center"])
        canvas = ground_shadow(cfg, img, (far_ankle, near_ankle))
        canvas.alpha_composite(outlined(layers(cfg, far, far_hip, far_ankle, far_tilt), far_hip))
        canvas.alpha_composite(place(upper, (0, 0), bob, 0.0))
        merge_hip(canvas, outlined(layers(cfg, near, near_hip, near_ankle, near_tilt), near_hip), near_hip,
                  cfg.get("hip_radius", 27))
        if cfg["arm_top"]:
            # O braço de perto continua na frente da coxa.
            arm = np.array(place(upper, (0, 0), bob, 0.0))
            arm[cfg["arm_top"]:] = 0
            arm[:, :int(hip[0])] = 0
            canvas.alpha_composite(Image.fromarray(arm, "RGBA"))
        frame = close_outline(canvas)
        if "canvas" in cfg:
            with Image.open(SRC / char / f"{cfg['canvas']}.png") as sized:
                moved = Image.new("RGBA", sized.size)
            moved.alpha_composite(frame.crop((0, 0, min(frame.width, moved.width - cfg["shift"]), frame.height)),
                                  (cfg["shift"], 0))
            frame = moved
        frame.save(path, optimize=True)


if __name__ == "__main__":
    for name in [a for a in sys.argv[1:] if a != "--force"] or [*CHARACTERS, *RIG_WALKS]:
        build(name, "--force" in sys.argv)
        print(name, "ok")
