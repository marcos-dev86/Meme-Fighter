#!/usr/bin/env python3
"""Gera quadros extras de luta a partir dos sprites originais, sem alterá-los.

Movimentos curtos são deformações suaves de um quadro original; pulo e preparo de
golpe usam o boneco de recortes (rig.py). Em ambos a cor nunca é interpolada.
Saída: assets/sprites-v2-extra/<personagem>/<origem>_<a|b>.png e jump1..jump5.png.
Uso: python3 tools/art/extra_frames.py [--force] [personagem ...]
Sem --force, só cria os quadros que ainda não existem (retoques manuais ficam).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.interpolate import RBFInterpolator
from scipy.ndimage import binary_dilation

from extra_frames_data import CHARACTERS
from rig import Rig
from rig_data import FRAMES, RIGS, UPPERCUT_FRAMES, UPPERCUTS

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "assets/sprites-v2"
OUT = ROOT / "assets/sprites-v2-extra"


def load(char, pose):
    return np.array(Image.open(SRC / char / f"{pose}.png").convert("RGBA"))


def sample(img, xs, ys):
    """Vizinho mais próximo; fora da imagem fica transparente."""
    xi, yi = np.rint(xs).astype(int), np.rint(ys).astype(int)
    h, w = img.shape[:2]
    inside = (xi >= 0) & (xi < w) & (yi >= 0) & (yi < h)
    out = np.zeros(xs.shape + (4,), np.uint8)
    out[inside] = img[yi[inside], xi[inside]]
    return out


def grid(img):
    ys, xs = np.mgrid[0:img.shape[0], 0:img.shape[1]]
    return xs.astype(float), ys.astype(float)


def warp(img, moves, pins=()):
    """moves: (x, y, dx, dy). pins: (x, y) que não saem do lugar."""
    h, w = img.shape[:2]
    src = [(x, y) for x, y, _, _ in moves]
    dst = [(x + dx, y + dy) for x, y, dx, dy in moves]
    for p in pins:
        src.append(p)
        dst.append(p)
    for x in (0, w // 3, 2 * w // 3, w - 1):
        for y in (0, h - 1):
            if all(abs(x - a) + abs(y - b) > 24 for a, b in dst):
                src.append((x, y))
                dst.append((x, y))
    inverse = RBFInterpolator(np.array(dst, float), np.array(src, float), kernel="thin_plate_spline", smoothing=0.5)
    xs, ys = grid(img)
    back = inverse(np.stack([xs.ravel(), ys.ravel()], 1)).reshape(h, w, 2)
    return sample(img, back[..., 0], back[..., 1])


def polygon_mask(img, points):
    mask = Image.new("1", (img.shape[1], img.shape[0]))
    ImageDraw.Draw(mask).polygon([tuple(p) for p in points], fill=1)
    return np.array(mask)


def over(base, top):
    out = base.copy()
    solid = top[..., 3] > 110
    out[solid] = top[solid]
    return out


def flames(img, phase, amp, keep_bottom=14):
    """Chamas sobem e descem em ondas; a base fica presa no chão."""
    xs, ys = grid(img)
    h = img.shape[0]
    weight = np.clip((h - keep_bottom - ys) / (h * 0.6), 0, 1)
    lift = amp * np.sin(xs * 0.17 + phase) * weight
    sway = amp * 0.55 * np.sin(ys * 0.11 + phase * 1.7) * weight
    return sample(img, xs + sway, ys * (1 + 0.035 * np.sin(phase) * weight) + lift)


def aura(img, outline, phase, amp, moves, pins):
    """Separa o personagem da aura: a aura tremula e o corpo só respira."""
    mask = polygon_mask(img, outline) & (img[..., 3] > 0)
    body = np.where(mask[..., None], img, 0).astype(np.uint8)
    back = img.copy()
    # Atrás do corpo entra a cor clara do miolo da aura, para não abrir buraco.
    ring = polygon_mask(img, outline)
    values, counts = np.unique(img[(~ring) & (img[..., 3] > 250)], axis=0, return_counts=True)
    bright = values[values[:, :3].sum(1) > 600]
    fill = bright[0] if len(bright) == 0 else bright[np.argmax(counts[values[:, :3].sum(1) > 600])]
    back[mask] = fill
    # Sobras do contorno antigo logo fora do recorte (acima da sombra do chão).
    remnant = binary_dilation(ring, iterations=3) & (img[..., :3].astype(int).sum(2) < 200) & (img[..., 3] > 0)
    remnant[int(img.shape[0] * 0.86):] = False
    back[remnant] = fill
    return over(flames(back, phase, amp), warp(body, moves, pins))


def projectile(img, phase, amp, stretch):
    """Bola de energia: a cauda ondula e o miolo pulsa."""
    xs, ys = grid(img)
    h, w = img.shape[:2]
    tail = np.clip((w * 0.75 - xs) / (w * 0.75), 0, 1)
    src_x = xs + amp * np.sin(ys * 0.42 + phase) * tail
    src_x = w * 0.75 + (src_x - w * 0.75) / (1 + (stretch - 1) * tail)
    src_y = h / 2 + (ys - h / 2) / (1 + 0.06 * np.sin(phase))
    return sample(img, src_x, src_y)


def orb(img, degrees, scale):
    xs, ys = grid(img)
    cx, cy = (img.shape[1] - 1) / 2, (img.shape[0] - 1) / 2
    a = np.radians(degrees)
    dx, dy = (xs - cx) / scale, (ys - cy) / scale
    return sample(img, cx + dx * np.cos(a) + dy * np.sin(a), cy - dx * np.sin(a) + dy * np.cos(a))


def ball_charge(img, ball, scale, degrees, moves, pins):
    """Aura em forma de bola nas mãos: o corpo respira e a bola pulsa."""
    cx, cy, radius = ball
    body = warp(img, moves, pins)
    xs, ys = grid(img)
    a = np.radians(degrees)
    dx, dy = (xs - cx) / scale, (ys - cy) / scale
    grown = sample(img, cx + dx * np.cos(a) + dy * np.sin(a), cy - dx * np.sin(a) + dy * np.cos(a))
    grown[dx ** 2 + dy ** 2 > radius ** 2] = 0
    return over(body, grown)


def walk_between(first, second, t=0.5):
    """Quadro intermediário da caminhada por fluxo óptico entre dois originais."""
    import cv2

    h = max(first.shape[0], second.shape[0])
    w = max(first.shape[1], second.shape[1])

    def center(img):
        canvas = np.zeros((h, w, 4), np.uint8)
        left = (w - img.shape[1]) // 2
        canvas[:, left:left + img.shape[1]] = img
        return canvas

    def gray(img):
        alpha = img[..., 3:] / 255.0
        rgb = (img[..., :3] * alpha + 128 * (1 - alpha)).astype(np.uint8)
        return cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)

    a, b = center(first), center(second)
    flow = cv2.calcOpticalFlowFarneback(gray(a), gray(b), None, 0.5, 4, 25, 5, 7, 1.5, 0)
    flow = cv2.GaussianBlur(flow, (0, 0), 3.0)
    xs, ys = grid(a)
    # Fica com a largura do maior dos dois, para nenhum braço ou pé ser cortado.
    return sample(a, xs - flow[..., 0] * t, ys - flow[..., 1] * t)


def save(img, char, name):
    folder = OUT / char
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / f"{name}.png"
    # Quadro que já existe pode ter sido retocado à mão: só é refeito com --force.
    if path.exists() and "--force" not in sys.argv:
        return
    Image.fromarray(img, "RGBA").save(path, optimize=True)


def build(char):
    data = CHARACTERS[char]
    cut = UPPERCUTS[char]
    upper = Rig(load(char, cut.get("source", "strong")), cut, {"strong": load(char, "strong")})
    for index, frame in enumerate(UPPERCUT_FRAMES[char], 1):
        save(upper.pose(frame), char, f"strong_{index}")

    for pose, spec in data["poses"].items():
        if pose == "strong":
            continue
        source = load(char, pose)
        for suffix in ("a", "b"):
            if f"{pose}_{suffix}" in FRAMES[char]:
                continue
            moves, pins = spec[suffix], spec.get("pins", [])
            save(warp(source, moves, pins), char, f"{pose}_{suffix}")
            if pose == "idle":
                # Meio caminho: a respiração fica em 8 passos.
                half = [(x, y, dx * 0.5, dy * 0.5) for x, y, dx, dy in moves]
                save(warp(source, half, pins), char, f"idle_{'c' if suffix == 'a' else 'd'}")

    charge = data["charge"]
    source = load(char, "charge")
    for suffix, phase, key in (("a", 1.25, "a"), ("b", 3.75, "b"), ("c", 2.5, "a"), ("d", 5.0, "b")):
        moves = charge[key]
        if "ball" in charge:
            scale = {"a": 1.14, "b": 1.22, "c": 1.07, "d": 1.17}[suffix]
            frame = ball_charge(source, charge["ball"], scale, phase * 20, moves, charge["pins"])
        elif "outline" not in charge:
            # Aura misturada com pedras: ondula o desenho inteiro, sem separar o corpo.
            frame = warp(flames(source, phase, charge.get("amp", 7.0)), moves, charge["pins"])
        else:
            frame = aura(source, charge["outline"], phase, charge.get("amp", 7.0), moves, charge["pins"])
        save(frame, char, f"charge_{suffix}")

    for suffix, phase, stretch in (("a", 2.1, 1.08), ("b", 4.2, 0.93)):
        save(projectile(load(char, "ult"), phase, 9.0, stretch), char, f"ult_{suffix}")
    for suffix, degrees, scale in (("a", 24, 0.9), ("b", -27, 1.08)):
        save(orb(load(char, "orb"), degrees, scale), char, f"orb_{suffix}")

    # Quem tem o andar refeito (stride.py) não usa quadros intermediários do walk.
    for step in range(1, 6) if data.get("walk_between", True) else ():
        first, second = load(char, f"walk{step}"), load(char, f"walk{step % 5 + 1}")
        save(walk_between(first, second), char, f"walk{step}_a")

    rig = Rig(load(char, "idle"), RIGS[char])
    for name, frame in FRAMES[char].items():
        save(rig.pose(frame), char, name)


if __name__ == "__main__":
    for name in [a for a in sys.argv[1:] if a != "--force"] or CHARACTERS:
        build(name)
        print(name, "ok")
