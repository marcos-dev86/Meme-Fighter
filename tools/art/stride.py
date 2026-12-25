#!/usr/bin/env python3
"""Ciclo de andar com as duas pernas se mexendo (Dogge e Soldado).

Nos quadros originais desses dois a mesma perna fica sempre na frente. Aqui o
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


def merge_hip(canvas, leg, hip):
    """Cola a perna no tronco sem deixar riscos de contorno soltos dentro da bacia."""
    under, over = np.array(canvas), np.array(leg)
    ys, xs = np.mgrid[0:over.shape[0], 0:over.shape[1]]
    near = (xs - hip[0]) ** 2 + (ys - hip[1]) ** 2 < 27 ** 2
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

CHARACTERS = {"dogge": DOGGE, "soldier": SOLDIER}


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
        draw.rectangle([x - 14, row, x + 26, row + 2], fill=color)
    return layer


def build(char, force):
    cfg = CHARACTERS[char]
    img = np.array(Image.open(SRC / char / f"{cfg['source']}.png").convert("RGBA"))
    colors = palette_of(img)
    parts = {name: cut(img, mask_of(img.shape, cfg[name])) for name in ("thigh", "shin", "foot")}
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
        canvas.alpha_composite(outlined(leg_layers(cfg, far, far_hip, far_ankle, far_tilt), far_hip))
        canvas.alpha_composite(place(upper, (0, 0), bob, 0.0))
        merge_hip(canvas, outlined(leg_layers(cfg, near, near_hip, near_ankle, near_tilt), near_hip), near_hip)
        if cfg["arm_top"]:
            # O braço de perto continua na frente da coxa.
            arm = np.array(place(upper, (0, 0), bob, 0.0))
            arm[cfg["arm_top"]:] = 0
            arm[:, :int(hip[0])] = 0
            canvas.alpha_composite(Image.fromarray(arm, "RGBA"))
        close_outline(canvas).save(path, optimize=True)


if __name__ == "__main__":
    for name in [a for a in sys.argv[1:] if a != "--force"] or CHARACTERS:
        build(name, "--force" in sys.argv)
        print(name, "ok")
