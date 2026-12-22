#!/usr/bin/env python3
"""Gera a arte PROVISÓRIA do projeto, 100% por código (nenhuma imagem de terceiros).

Autoria: este script e tudo que ele gera são dedicados ao domínio público (CC0 1.0).
Determinístico: mesma entrada, mesmos pixels (sem aleatoriedade fora de sementes fixas).

Uso (na raiz do projeto):  python3 tools/placeholders/make_placeholders.py [--only avatars items scenes stage13 logo icons]

Substitui, com os MESMOS nomes de arquivo, o que foi removido por política de direitos
(ver docs/ASSETS_LEDGER.md): assets/avatars, assets/items, assets/scenes, assets/images
as 3 versões de assets/stages/stage13 e 39 ícones de assets/icons. Quando houver arte própria confirmada pelo autor,
basta sobrescrever os arquivos e atualizar o ledger.
"""
import colorsys
import math
import os
import random
import sys
import zlib

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SS = 2  # supersampling

AVATARS = """cara_tranquilo dogge dogking gadigago green_dragon ice_dragon mystic ninja npc_azulao npc_barqueiro
npc_bebe_risonho npc_bento npc_brasa npc_cantora_chuva npc_corvao npc_croupier npc_eremita npc_espinho npc_footman
npc_garoto_sombrio npc_gato_arco_iris npc_gato_bocao npc_gemada npc_guardiao_pedra npc_iara npc_iracema
npc_madame_dourada npc_marina npc_maximilian npc_mercador_gelo npc_mercador_noturno npc_mestre_guilda npc_moai
npc_npc_padrao npc_penumbra npc_pipoca npc_polen npc_rei_dourado npc_rocha npc_seis_sete npc_shiba_manso
npc_silvana npc_tank_dog npc_tico npc_toinho npc_turista npc_vermelhao npc_violeta npc_zeca orc poseidon sahur
sahur_evil sahur_god shadow_dragon soldier tank troll_face""".split()

ITEMS = """banana bread cherries chili chocolate drumstick honey milk mushroom pot_p_l pot_p_m pot_p_s pot_r_l pot_r_m
pot_r_s pot_y_l pot_y_m pot_y_s pumpkin strawberry w_axe w_bomb w_club w_cutlass w_dagger w_hammer w_shield
w_sword""".split()

# nome: (topo, base, destaque, motivo)
SCENES = {
    "scene_lava": ((40, 8, 12), (190, 50, 20), (255, 160, 40), "glow"),
    "scene_ice": ((20, 40, 80), (150, 210, 240), (235, 250, 255), "spikes"),
    "scene_shadow": ((10, 8, 24), (60, 30, 90), (150, 90, 200), "moon"),
    "scene_tree": ((60, 120, 70), (170, 210, 110), (255, 240, 160), "sun"),
    "scene_sunset": ((70, 30, 100), (250, 140, 70), (255, 220, 120), "sun"),
    "scene_trio": ((30, 50, 110), (120, 170, 230), (255, 255, 255), "sun"),
    "scene_battle": ((50, 20, 20), (150, 70, 40), (255, 190, 90), "glow"),
    "scene_city": ((20, 24, 60), (110, 80, 150), (255, 220, 130), "city"),
    "scene_casino": ((30, 6, 40), (110, 20, 80), (255, 205, 70), "neon"),
    "scene_cave": ((8, 10, 16), (40, 50, 70), (90, 200, 220), "stalactites"),
    "scene_forest": ((16, 50, 40), (80, 150, 90), (200, 240, 150), "sun"),
    "scene_duel": ((90, 50, 30), (230, 170, 90), (255, 240, 200), "sun"),
    "scene_sea": ((20, 70, 130), (60, 160, 200), (255, 255, 230), "waves"),
}
# Ícones removidos: 17 "recortados das imagens do usuário", 20 de um pacote de armadura de terceiros
# e 2 capas derivadas delas (origem: tools/make_icons.py e make_cosmetics.py do projeto original).
ICONS = """fire snow poison star skull dice card roulette coin lock tower arrow crate orb shadowstar slime ingot
hat_iron hat_leather hat_gold hat_knight hat_fur hat_hood hat_leaf hat_wizard cape_brown cape_red cape_green
cape_blue cape_violet cape_gold gem ring_green ring_gold ring_blue amulet_pink amulet_red amulet_green
amulet_gold""".split()

STAGE13 = {
    "stage13": ((90, 170, 235), (170, 225, 250), (255, 245, 200), (20, 110, 170), (60, 170, 200)),
    "stage13_dusk": ((70, 50, 120), (250, 150, 90), (255, 220, 140), (40, 60, 120), (200, 110, 110)),
    "stage13_night": ((8, 12, 40), (30, 40, 90), (230, 235, 255), (8, 20, 60), (30, 60, 110)),
}


def seed_of(name):
    return zlib.crc32(name.encode("utf8"))


def hsv(h, s, v):
    r, g, b = colorsys.hsv_to_rgb((h % 360) / 360.0, s, v)
    return (int(r * 255), int(g * 255), int(b * 255))


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def canvas(w, h, mode="RGBA", color=(0, 0, 0, 0)):
    return Image.new(mode, (w * SS, h * SS), color)


def finish(img, size):
    return img.resize(size, Image.LANCZOS)


def vgrad(w, h, top, bottom):
    img = Image.new("RGB", (1, h))
    px = img.load()
    for y in range(h):
        px[0, y] = mix(top, bottom, y / max(1, h - 1))
    return img.resize((w, h))


def save_png(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, optimize=True)


# ----------------------------------------------------------------- avatares
def make_avatar(name):
    s = seed_of(name)
    hue = s % 360
    body = hsv(hue, 0.55, 0.75)
    dark = hsv(hue, 0.7, 0.35)
    skin = hsv((s >> 9) % 360, 0.25, 0.92)
    img = canvas(160, 160)
    d = ImageDraw.Draw(img)
    k = SS
    d.ellipse([22 * k, 112 * k, 138 * k, 215 * k], fill=body, outline=dark, width=3 * k)
    accent = (s >> 12) % 4
    if accent == 0:  # orelhas
        for sx in (-1, 1):
            cx = 80 + sx * 30
            d.polygon([(cx * k, 22 * k), ((cx + sx * 16) * k, 52 * k), ((cx - sx * 10) * k, 56 * k)], fill=body, outline=dark)
    elif accent == 1:  # chifres
        for sx in (-1, 1):
            cx = 80 + sx * 26
            d.polygon([(cx * k, 40 * k), ((cx + sx * 14) * k, 14 * k), ((cx + sx * 4) * k, 44 * k)], fill=(235, 225, 190), outline=dark)
    elif accent == 2:  # antena
        d.line([(80 * k, 34 * k), (80 * k, 12 * k)], fill=dark, width=3 * k)
        d.ellipse([72 * k, 4 * k, 88 * k, 20 * k], fill=hsv(hue + 120, 0.8, 0.95), outline=dark, width=2 * k)
    d.ellipse([40 * k, 30 * k, 120 * k, 118 * k], fill=skin, outline=dark, width=3 * k)
    for sx in (-1, 1):
        ex = 80 + sx * 18
        d.ellipse([(ex - 9) * k, 64 * k, (ex + 9) * k, 84 * k], fill="white", outline=dark, width=2 * k)
        d.ellipse([(ex - 4 + sx * 1) * k, 70 * k, (ex + 4 + sx * 1) * k, 80 * k], fill=dark)
    mouth = (s >> 8) % 3
    if mouth == 0:
        d.arc([62 * k, 84 * k, 98 * k, 108 * k], 20, 160, fill=dark, width=3 * k)
    elif mouth == 1:
        d.line([(66 * k, 98 * k), (94 * k, 98 * k)], fill=dark, width=3 * k)
    else:
        d.ellipse([72 * k, 92 * k, 88 * k, 108 * k], fill=dark)
    return finish(img, (160, 160))


# -------------------------------------------------------------------- itens
def make_item(name):
    s = seed_of(name)
    img = canvas(64, 64)
    d = ImageDraw.Draw(img)
    k = SS
    outline = (34, 24, 44)

    def circ(cx, cy, r, fill):
        d.ellipse([(cx - r) * k, (cy - r) * k, (cx + r) * k, (cy + r) * k], fill=fill, outline=outline, width=2 * k)

    def poly(pts, fill):
        d.polygon([(x * k, y * k) for x, y in pts], fill=fill, outline=outline)

    metal, wood = (190, 200, 215), (140, 90, 50)
    if name.startswith("pot_"):
        liquid = {"p": (200, 70, 200), "r": (220, 50, 60), "y": (240, 200, 50)}[name[4]]
        size = {"s": 0.8, "m": 1.0, "l": 1.2}[name[6]]
        r = 15 * size
        circ(32, 40, r, liquid)
        d.rectangle([(32 - 5) * k, (40 - r - 12) * k, (32 + 5) * k, (40 - r + 4) * k], fill=(210, 230, 240), outline=outline, width=2 * k)
        d.rectangle([(32 - 7) * k, (40 - r - 16) * k, (32 + 7) * k, (40 - r - 11) * k], fill=wood, outline=outline, width=2 * k)
    elif name == "w_sword":
        poly([(30, 6), (34, 6), (35, 40), (29, 40)], metal); poly([(20, 40), (44, 40), (44, 45), (20, 45)], (220, 180, 60))
        d.rectangle([29 * k, 45 * k, 35 * k, 58 * k], fill=wood, outline=outline, width=2 * k)
    elif name == "w_dagger":
        poly([(30, 10), (34, 10), (36, 36), (28, 36)], metal); d.rectangle([24 * k, 36 * k, 40 * k, 41 * k], fill=(220, 180, 60), outline=outline, width=2 * k)
        d.rectangle([29 * k, 41 * k, 35 * k, 54 * k], fill=wood, outline=outline, width=2 * k)
    elif name == "w_cutlass":
        d.arc([8 * k, 4 * k, 60 * k, 56 * k], 200, 330, fill=metal, width=7 * k); d.arc([8 * k, 4 * k, 60 * k, 56 * k], 200, 330, fill=outline, width=2 * k)
        d.rectangle([14 * k, 40 * k, 26 * k, 56 * k], fill=wood, outline=outline, width=2 * k)
    elif name == "w_axe":
        d.rectangle([29 * k, 10 * k, 35 * k, 58 * k], fill=wood, outline=outline, width=2 * k)
        poly([(35, 12), (56, 20), (56, 36), (35, 32)], metal)
    elif name == "w_hammer":
        d.rectangle([29 * k, 18 * k, 35 * k, 58 * k], fill=wood, outline=outline, width=2 * k)
        d.rectangle([12 * k, 8 * k, 52 * k, 26 * k], fill=metal, outline=outline, width=2 * k)
    elif name == "w_club":
        poly([(26, 8), (40, 8), (38, 40), (34, 58), (30, 58), (28, 40)], wood)
    elif name == "w_shield":
        poly([(10, 10), (54, 10), (54, 34), (32, 58), (10, 34)], (60, 110, 200)); circ(32, 30, 8, (240, 210, 90))
    elif name == "w_bomb":
        circ(30, 38, 18, (50, 50, 60)); d.line([(40, 24), (48, 12)], fill=wood, width=3 * k); circ(50, 10, 5, (255, 170, 40))
    elif name in ("chili",):
        poly([(14, 40), (40, 14), (50, 22), (24, 50)], (220, 40, 40)); d.rectangle([40 * k, 8 * k, 52 * k, 16 * k], fill=(60, 150, 60), outline=outline)
    elif name == "banana":
        d.arc([6 * k, 6 * k, 58 * k, 58 * k], 20, 150, fill=(250, 220, 60), width=11 * k); d.arc([6 * k, 6 * k, 58 * k, 58 * k], 20, 150, fill=outline, width=2 * k)
    elif name == "bread":
        d.ellipse([8 * k, 20 * k, 56 * k, 50 * k], fill=(215, 160, 90), outline=outline, width=2 * k)
        for x in (22, 32, 42): d.line([(x * k, 26 * k), ((x - 4) * k, 40 * k)], fill=(170, 110, 60), width=2 * k)
    elif name == "cherries":
        circ(22, 42, 10, (200, 30, 60)); circ(42, 44, 10, (200, 30, 60)); d.line([(22, 32), (34, 10), (42, 34)], fill=(60, 140, 60), width=2 * k)
    elif name == "strawberry":
        poly([(32, 56), (12, 22), (52, 22)], (220, 50, 70)); poly([(20, 16), (32, 8), (44, 16), (32, 24)], (60, 160, 70))
    elif name == "drumstick":
        circ(40, 24, 15, (190, 110, 50)); d.rectangle([12 * k, 36 * k, 36 * k, 44 * k], fill=(240, 230, 210), outline=outline, width=2 * k)
    elif name == "honey":
        d.rectangle([16 * k, 20 * k, 48 * k, 56 * k], fill=(240, 170, 30), outline=outline, width=2 * k); d.rectangle([14 * k, 12 * k, 50 * k, 22 * k], fill=wood, outline=outline, width=2 * k)
    elif name == "milk":
        poly([(18, 20), (46, 20), (46, 56), (18, 56)], (245, 245, 250)); poly([(18, 20), (32, 8), (46, 20)], (120, 170, 230))
    elif name == "mushroom":
        d.rectangle([26 * k, 32 * k, 38 * k, 54 * k], fill=(240, 230, 200), outline=outline, width=2 * k); d.pieslice([8 * k, 10 * k, 56 * k, 50 * k], 180, 360, fill=(210, 60, 60), outline=outline, width=2 * k)
    elif name == "pumpkin":
        circ(32, 38, 20, (240, 140, 30)); d.rectangle([29 * k, 10 * k, 35 * k, 20 * k], fill=(60, 140, 60), outline=outline)
    elif name == "chocolate":
        d.rectangle([12 * k, 16 * k, 52 * k, 52 * k], fill=(100, 60, 40), outline=outline, width=2 * k)
        for x in (25, 38): d.line([(x * k, 16 * k), (x * k, 52 * k)], fill=(70, 40, 26), width=2 * k)
        for y in (28, 40): d.line([(12 * k, y * k), (52 * k, y * k)], fill=(70, 40, 26), width=2 * k)
    else:
        circ(32, 32, 20, hsv(s % 360, 0.6, 0.85))
    return finish(img, (64, 64))


# ----------------------------------------------------------------- cenários
def hills(img, rng, base_y, amp, color, step=8):
    d = ImageDraw.Draw(img)
    w, h = img.size
    ph = rng.uniform(0, 6.28); fr = rng.uniform(0.004, 0.009)
    pts = [(0, h)]
    for x in range(0, w + step, step):
        pts.append((x, base_y + math.sin(x * fr + ph) * amp + math.sin(x * fr * 2.3 + ph * 1.7) * amp * 0.4))
    pts.append((w, h))
    d.polygon(pts, fill=color)


def make_scene(name, spec, w=1280, h=720):
    top, bottom, accent, motif = spec
    rng = random.Random(seed_of(name))
    img = vgrad(w, h, top, bottom).convert("RGB")
    d = ImageDraw.Draw(img)
    if motif in ("sun", "moon"):
        cx, cy, r = rng.randint(250, 1030), rng.randint(130, 260), 70 if motif == "sun" else 54
        glow = Image.new("RGB", (w, h), (0, 0, 0)); gd = ImageDraw.Draw(glow)
        gd.ellipse([cx - r * 3, cy - r * 3, cx + r * 3, cy + r * 3], fill=mix((0, 0, 0), accent, 0.35))
        img = ImageChops.add(img, glow.filter(ImageFilter.GaussianBlur(40))); d = ImageDraw.Draw(img)
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=accent)
    if motif == "glow":
        glow = Image.new("RGB", (w, h), (0, 0, 0)); gd = ImageDraw.Draw(glow)
        gd.ellipse([w // 2 - 420, h - 260, w // 2 + 420, h + 260], fill=mix((0, 0, 0), accent, 0.7))
        img = ImageChops.add(img, glow.filter(ImageFilter.GaussianBlur(70))); d = ImageDraw.Draw(img)
    if motif in ("moon", "neon", "city", "stalactites"):
        for _ in range(70):
            x, y = rng.randint(0, w), rng.randint(0, h // 2)
            d.ellipse([x, y, x + 2, y + 2], fill=mix(bottom, (255, 255, 255), 0.7))
    for i, shade in enumerate((0.30, 0.5, 0.72)):
        hills(img, rng, int(h * (0.52 + i * 0.13)), 28 + i * 14, mix(bottom, (0, 0, 0), shade))
    d = ImageDraw.Draw(img)
    if motif == "city":
        x = 0
        while x < w:
            bw, bh = rng.randint(50, 110), rng.randint(140, 330)
            d.rectangle([x, h - bh, x + bw, h], fill=mix(top, (0, 0, 0), 0.5))
            for wy in range(h - bh + 14, h - 10, 26):
                for wx in range(x + 8, x + bw - 10, 18):
                    if rng.random() < 0.5: d.rectangle([wx, wy, wx + 7, wy + 11], fill=accent)
            x += bw + rng.randint(2, 12)
    elif motif == "neon":
        for x in range(60, w, 150):
            c = hsv(rng.randint(0, 360), 0.8, 1.0)
            d.rectangle([x, 120, x + 12, h - 80], fill=c); d.rectangle([x + 4, 120, x + 8, h - 80], fill=(255, 255, 255))
    elif motif == "spikes":
        for _ in range(26):
            x, bh = rng.randint(0, w), rng.randint(60, 220)
            d.polygon([(x, h), (x + 40, h), (x + 20, h - bh)], fill=mix(accent, bottom, 0.4))
    elif motif == "stalactites":
        for _ in range(30):
            x, bh = rng.randint(0, w), rng.randint(40, 200)
            d.polygon([(x, 0), (x + 44, 0), (x + 22, bh)], fill=mix(top, bottom, 0.5))
    elif motif == "waves":
        for y in range(int(h * 0.55), h, 22):
            for x in range(0, w, 60):
                d.arc([x, y, x + 60, y + 18], 200, 340, fill=mix(bottom, (255, 255, 255), 0.4), width=2)
    return img


def make_stage13(name, spec, w=1280, h=720):
    sky_top, sky_bot, sun, sea_top, sea_bot = spec
    img = vgrad(w, h, sky_top, sky_bot).convert("RGB")
    d = ImageDraw.Draw(img)
    horizon = int(h * 0.55)
    d.ellipse([w * 0.7 - 60, horizon - 150, w * 0.7 + 60, horizon - 30], fill=sun)
    sea = vgrad(w, h - horizon, sea_top, sea_bot)
    img.paste(sea, (0, horizon))
    rng = random.Random(seed_of(name)); d = ImageDraw.Draw(img)
    for y in range(horizon + 14, h, 18):
        for x in range(-30, w, rng.randint(70, 110)):
            d.arc([x, y, x + 70, y + 16], 200, 340, fill=mix(sea_bot, (255, 255, 255), 0.35), width=2)
    d.rectangle([0, 600, w, h], fill=mix(sea_bot, (0, 0, 0), 0.45))  # chão onde os lutadores pisam
    return img


# --------------------------------------------------------------------- logos
def make_logo():
    w, h = 640, 641
    img = canvas(w, h)
    d = ImageDraw.Draw(img)
    k = SS
    gold, dark, light = (250, 200, 60), (150, 100, 20), (255, 240, 170)
    shield = [(60, 80), (320, 30), (580, 80), (580, 330), (320, 610), (60, 330)]
    d.polygon([(x * k, y * k) for x, y in shield], fill=gold, outline=dark, width=10 * k)
    inner = [(x * 0.84 + 51, y * 0.84 + 55) for x, y in shield]
    d.polygon([(x * k, y * k) for x, y in inner], fill=(60, 30, 90), outline=light, width=6 * k)
    bolt = [(350, 120), (230, 330), (310, 330), (270, 520), (420, 280), (340, 280)]
    d.polygon([(x * k, y * k) for x, y in bolt], fill=gold, outline=light, width=4 * k)
    return finish(img, (w, h))


def make_glow(size=604):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = img.load(); c = size / 2
    for y in range(size):
        for x in range(size):
            t = max(0.0, 1 - math.hypot(x - c, y - c) / c)
            px[x, y] = (255, 220, 120, int(255 * t * t * 0.8))
    return img


# ------------------------------------------------------------------- ícones
def make_icon(name):
    """Ícone 16x16 desenhado por formas simples, ampliado 4x sem suavização (64x64)."""
    s = seed_of(name)
    col = hsv(s % 360, 0.7, 0.9)
    shade = mix(col, (0, 0, 0), 0.45)
    ink = (34, 24, 44)
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    gold, silver = (250, 205, 70), (200, 210, 225)
    if name.startswith("hat_"):
        d.pieslice([3, 4, 13, 14], 180, 360, fill=col, outline=ink); d.rectangle([2, 9, 13, 10], fill=shade, outline=ink)
    elif name.startswith("cape_"):
        d.polygon([(4, 3), (12, 3), (14, 14), (2, 14)], fill=col, outline=ink); d.rectangle([6, 3, 9, 4], fill=gold)
    elif name.startswith("ring_"):
        d.ellipse([3, 5, 12, 14], outline=gold, width=2); d.rectangle([6, 2, 9, 5], fill=col, outline=ink)
    elif name.startswith("amulet_"):
        d.line([(3, 1), (8, 8), (13, 1)], fill=silver); d.ellipse([4, 7, 11, 14], fill=col, outline=ink)
    elif name == "gem":
        d.polygon([(3, 6), (8, 2), (13, 6), (8, 14)], fill=(90, 210, 240), outline=ink)
    elif name == "fire":
        d.polygon([(8, 1), (12, 7), (11, 13), (5, 13), (4, 8), (7, 6)], fill=(250, 120, 30), outline=ink)
    elif name == "snow":
        for a in range(0, 180, 60):
            x, y = 7.5 + 6 * math.cos(math.radians(a)), 7.5 + 6 * math.sin(math.radians(a))
            d.line([(15 - x, 15 - y), (x, y)], fill=(170, 225, 250))
    elif name == "poison":
        d.polygon([(8, 1), (13, 9), (8, 14), (3, 9)], fill=(110, 200, 70), outline=ink)
    elif name in ("star", "shadowstar"):
        pts = [(8 + (7 if i % 2 == 0 else 3) * math.sin(math.radians(i * 36)), 8 - (7 if i % 2 == 0 else 3) * math.cos(math.radians(i * 36))) for i in range(10)]
        d.polygon(pts, fill=gold if name == "star" else (90, 50, 140), outline=ink)
    elif name == "skull":
        d.ellipse([3, 2, 12, 11], fill=(235, 235, 225), outline=ink); d.rectangle([5, 10, 10, 14], fill=(235, 235, 225), outline=ink)
        d.rectangle([5, 6, 6, 7], fill=ink); d.rectangle([9, 6, 10, 7], fill=ink)
    elif name == "dice":
        d.rectangle([2, 2, 13, 13], fill=(245, 245, 245), outline=ink)
        for x, y in ((5, 5), (10, 5), (5, 10), (10, 10), (7, 7)): d.point((x, y), fill=ink)
    elif name == "card":
        d.rectangle([4, 1, 12, 14], fill=(250, 250, 245), outline=ink); d.rectangle([6, 4, 10, 8], fill=(210, 50, 60))
    elif name == "roulette":
        d.ellipse([1, 1, 14, 14], fill=(30, 100, 60), outline=ink)
        for a in range(0, 360, 45): d.line([(7.5, 7.5), (7.5 + 6 * math.cos(math.radians(a)), 7.5 + 6 * math.sin(math.radians(a)))], fill=(230, 230, 230))
    elif name == "coin":
        d.ellipse([2, 2, 13, 13], fill=gold, outline=ink); d.rectangle([7, 5, 8, 10], fill=(200, 150, 30))
    elif name == "lock":
        d.arc([4, 1, 11, 9], 180, 360, fill=silver, width=2); d.rectangle([3, 7, 12, 14], fill=gold, outline=ink)
    elif name == "tower":
        d.rectangle([4, 4, 11, 14], fill=(150, 150, 165), outline=ink)
        for x in (3, 6, 9): d.rectangle([x, 2, x + 2, 4], fill=(150, 150, 165), outline=ink)
    elif name == "arrow":
        d.polygon([(2, 6), (9, 6), (9, 3), (14, 8), (9, 13), (9, 10), (2, 10)], fill=col, outline=ink)
    elif name == "crate":
        d.rectangle([2, 2, 13, 13], fill=(170, 120, 60), outline=ink); d.line([(2, 2), (13, 13)], fill=ink); d.line([(13, 2), (2, 13)], fill=ink)
    elif name == "orb":
        d.ellipse([2, 2, 13, 13], fill=(120, 150, 250), outline=ink); d.ellipse([4, 4, 6, 6], fill=(230, 240, 255))
    elif name == "slime":
        d.pieslice([2, 4, 13, 18], 180, 360, fill=(110, 220, 100), outline=ink); d.point((6, 9), fill=ink); d.point((10, 9), fill=ink)
    elif name == "ingot":
        d.polygon([(3, 5), (12, 5), (14, 12), (1, 12)], fill=gold, outline=ink)
    else:
        d.ellipse([3, 3, 12, 12], fill=col, outline=ink)
    return img.resize((64, 64), Image.NEAREST)


def run(only):
    out = lambda *p: os.path.join(ROOT, *p)
    if not only or "avatars" in only:
        for n in AVATARS: save_png(make_avatar(n), out("assets", "avatars", n + ".png"))
    if not only or "items" in only:
        for n in ITEMS: save_png(make_item(n), out("assets", "items", n + ".png"))
    if not only or "scenes" in only:
        for n, spec in SCENES.items():
            os.makedirs(out("assets", "scenes"), exist_ok=True)
            make_scene(n, spec).save(out("assets", "scenes", n + ".webp"), quality=82)
    if not only or "stage13" in only:
        for n, spec in STAGE13.items(): make_stage13(n, spec).save(out("assets", "stages", n + ".webp"), quality=82)
    if not only or "icons" in only:
        for n in ICONS: save_png(make_icon(n), out("assets", "icons", n + ".png"))
    if not only or "logo" in only:
        save_png(make_logo(), out("assets", "images", "game-logo-gold.png"))
        save_png(make_glow(), out("assets", "images", "logo-glow.png"))
    print("PLACEHOLDERS_OK")


if __name__ == "__main__":
    args = sys.argv[1:]
    run(set(args[1:]) if args and args[0] == "--only" else set())
