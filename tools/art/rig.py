"""Boneco de recortes: separa o idle original em partes e gira cada uma inteira.

Nada é esticado nem redesenhado; só o que ficava escondido atrás de um braço
recebe a cor vizinha do tronco e um contorno.
"""
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import binary_dilation, distance_transform_edt, label

PAD_SIDE = 40
PAD_TOP = 40
# Folga temporária embaixo: os pés saem da imagem antes de o quadro ser reassentado no chão.
SLACK = 40
OUTLINE = (14, 9, 6, 255)


def strip_shadow(img, cfg):
    """Tira do sprite a sombra desenhada no chão e devolve uma sombra inteira à parte.

    Serve para as sombras grandes (Ninja, Mystic), que não podem subir no pulo nem
    andar junto com os pés. cfg: top (linha onde a sombra começa), hard (daqui para
    baixo é só sombra) e colors (as cores do miolo dela).
    """
    rgb = img[..., :3].astype(int)
    solid = img[..., 3] > 0
    match = np.zeros(solid.shape, bool)
    for color in cfg["colors"]:
        match |= np.abs(rgb - color).max(2) <= 4
    rows = np.arange(img.shape[0])[:, None]
    groups, _ = label(match & solid & (rows >= cfg["top"]))
    reaching = np.unique(groups[(groups > 0) & (rows >= cfg["hard"])])
    shadow = np.isin(groups, reaching[reaching > 0])
    figure = img.copy()
    figure[shadow | (rows >= cfg["hard"])] = 0
    # O contorno da própria sombra fica sem nada claro por perto: some junto.
    dark = (figure[..., 3] > 0) & (figure[..., :3].astype(int).sum(2) < 40) & (rows >= cfg["top"])
    near = binary_dilation((figure[..., 3] > 0) & (figure[..., :3].astype(int).sum(2) >= 40), iterations=3)
    figure[dark & ~near] = 0
    groups, count = label(figure[..., 3] > 0, structure=np.ones((3, 3)))
    if count:
        sizes = np.bincount(groups.ravel())
        figure[(sizes[groups] < 40) & (groups > 0) & (rows >= cfg["top"] - 6)] = 0
    xs = np.nonzero(shadow)[1]
    ground = Image.new("RGBA", (img.shape[1], img.shape[0]))
    values, counts = np.unique(img[shadow][:, :3], axis=0, return_counts=True)
    fill = tuple(int(v) for v in values[counts.argmax()]) + (255,)
    offset = cfg.get("offset", 0)
    box = [int(xs.min()) - 3, cfg["oval"][0] + offset, int(xs.max()) + 3, cfg["oval"][1] + offset]
    ImageDraw.Draw(ground).ellipse(box, fill=fill, outline=(6, 4, 9, 255), width=cfg.get("line", 2))
    return figure, np.array(ground)


def _mask(shape, polygon):
    image = Image.new("1", (shape[1], shape[0]))
    ImageDraw.Draw(image).polygon([(x + PAD_SIDE, y + PAD_TOP) for x, y in polygon], fill=1)
    return np.array(image)


def _cut(img, mask):
    out = np.zeros_like(img)
    out[mask] = img[mask]
    return out


def _despeckle(layer, smallest=220):
    """Remove lascas soltas que sobram do recorte."""
    groups, count = label(layer[..., 3] > 0, structure=np.ones((3, 3)))
    if count:
        sizes = np.bincount(groups.ravel())
        layer[(sizes[groups] < smallest) & (groups > 0)] = 0


def _close_silhouette(img):
    """Borda clara exposta é corte: ganha contorno."""
    solid = img[..., 3] > 100
    edge = solid & binary_dilation(~solid, iterations=2)
    img[edge & (img[..., :3].astype(int).sum(2) > 400)] = OUTLINE


def _outline_cuts(part, source_alpha, pivot, radius, width):
    """Fecha com contorno as bordas criadas pelo recorte, menos junto da articulação."""
    own = part[..., 3] > 100
    outside = (~own) & (source_alpha > 100)
    edge = own & binary_dilation(outside, iterations=width)
    ys, xs = np.mgrid[0:part.shape[0], 0:part.shape[1]]
    edge &= (xs - pivot[0] - PAD_SIDE) ** 2 + (ys - pivot[1] - PAD_TOP) ** 2 > radius ** 2
    part[edge] = OUTLINE


def _underpaint(torso, polygon_mask):
    """Completa o tronco atrás dos braços com a cor dele mesmo e contorna a borda."""
    own = torso[..., 3] > 100
    light = own & (torso[..., :3].astype(int).sum(2) > 260)
    hole = polygon_mask & ~own
    if not hole.any():
        return
    _, (iy, ix) = distance_transform_edt(~light, return_indices=True)
    torso[hole] = torso[iy[hole], ix[hole]]
    torso[hole, 3] = 255
    filled = own | hole
    torso[hole & binary_dilation(~filled, iterations=3)] = OUTLINE


def _graft(shape, other, polygon, dx, dy):
    """Recorta uma peça de outra pose e a leva para o lugar (dx, dy) no boneco."""
    other = np.pad(other, ((PAD_TOP, SLACK), (PAD_SIDE, PAD_SIDE), (0, 0)))
    piece = _cut(other, _mask(other.shape, polygon) & (other[..., 3] > 0))
    # Folga à direita: a peça de um quadro largo não pode ser cortada antes de girar.
    canvas = Image.new("RGBA", (shape[1] + 200, shape[0]))
    canvas.paste(Image.fromarray(piece, "RGBA"), (dx, dy))
    return np.array(canvas)


class Rig:
    def __init__(self, source, spec, grafts=None):
        img = np.pad(source, ((PAD_TOP, SLACK), (PAD_SIDE, PAD_SIDE), (0, 0)))
        self.spec = spec
        self.shadow = np.zeros_like(img)
        if "ground_shadow" in spec:
            cfg = spec["ground_shadow"]
            shifted = dict(cfg, top=cfg["top"] + PAD_TOP, hard=cfg["hard"] + PAD_TOP, offset=PAD_TOP)
            img, self.shadow = strip_shadow(img, shifted)
        elif "shadow_from" in spec:
            r, b = img[..., 0].astype(int), img[..., 2].astype(int)
            found = (b > r + 3) & (img[..., 3] > 0)
            found[: spec["shadow_from"] + PAD_TOP] = False
            self.shadow = _cut(img, found)
            img = img.copy()
            img[found] = 0
        self.parts = {}
        taken = np.zeros(img.shape[:2], bool)
        for name, part in spec["parts"].items():
            if "graft" in part:
                pose, dx, dy = part["graft"]
                self.parts[name] = _graft(img.shape, grafts[pose], part["poly"], dx, dy)
                continue
            mask = _mask(img.shape, part["poly"]) & (img[..., 3] > 0)
            layer = _cut(img, mask)
            if part.get("cut_outline", True):
                _outline_cuts(layer, img[..., 3], part["pivot"], part.get("joint", 14), part.get("edge", 2))
            _despeckle(layer)
            self.parts[name] = layer
            if part.get("exclusive", True):
                taken |= mask
        body = (~taken) & (img[..., 3] > 0)
        # Abaixo do quadril o tronco só fica com a virilha; o resto pertence às pernas.
        below = np.zeros(img.shape[:2], bool)
        below[spec["legs_below"] + PAD_TOP:] = True
        if "crotch" in spec:
            below &= ~_mask(img.shape, spec["crotch"])
        for polygon in spec.get("erase", []):
            below |= _mask(img.shape, polygon)
        torso = _cut(img, body & ~below)
        for polygon in spec.get("fill", []):
            _underpaint(torso, _mask(img.shape, polygon))
        _despeckle(torso)
        self.parts["torso"] = torso
        # Moldura mais larga dos dois lados, para um braço esticado não ser cortado.
        self.widen = spec.get("widen", 0)
        self.shadow = np.pad(self.shadow, ((0, 0), (self.widen, self.widen), (0, 0)))
        self.size = (img.shape[1] + 2 * self.widen, img.shape[0])
        self.floor = np.nonzero((img[..., 3] > 100).any(1))[0][-1]

    def _local(self, pivot, angle, dx, dy):
        px, py = pivot[0] + PAD_SIDE, pivot[1] + PAD_TOP
        a = np.radians(angle)
        c, s = np.cos(a), np.sin(a)
        move = np.array([[1, 0, px + dx], [0, 1, py + dy], [0, 0, 1.0]])
        turn = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1.0]])
        back = np.array([[1, 0, -px], [0, 1, -py], [0, 0, 1.0]])
        return move @ turn @ back

    def pose(self, frame):
        """frame: {parte: (graus, dx, dy)}, mais "root" (dx, dy), "squash" (sx, sy) e "order"."""
        spec = self.spec
        root_dx, root_dy = frame.get("root", (0, 0))
        sx, sy = frame.get("squash", (1.0, 1.0))
        base_x, base_y = spec["base"][0] + PAD_SIDE, spec["base"][1] + PAD_TOP
        root = np.array([[sx, 0, base_x * (1 - sx) + root_dx], [0, sy, base_y * (1 - sy) + root_dy], [0, 0, 1.0]])
        root = np.array([[1, 0, self.widen], [0, 1, 0], [0, 0, 1.0]]) @ root
        torso = frame.get("torso", (0, 0, 0))
        matrices = {"torso": root @ self._local(spec["hip"], *torso)}
        hips = root @ self._local(spec["hip"], 0, torso[1], torso[2])

        def matrix(name):
            if name not in matrices:
                part = spec["parts"][name]
                parent = part["parent"]
                above = hips if parent == "hips" else matrix(parent)
                matrices[name] = above @ self._local(part["pivot"], *frame.get(name, (0, 0, 0)))
            return matrices[name]

        layers = []
        for name in frame.get("order", spec["order"]):
            inverse = np.linalg.inv(matrix(name))
            part = self.parts[name]
            if name == "torso" and "warp" in frame:
                part = self._warped(part, frame["warp"])
            layer = Image.fromarray(part, "RGBA").transform(
                self.size, Image.Transform.AFFINE, tuple(inverse[:2].ravel()), Image.Resampling.NEAREST)
            layers.append(layer)

        canvas = Image.new("RGBA", self.size)
        for layer in layers:
            canvas.alpha_composite(layer)
        figure = np.array(canvas)
        _close_silhouette(figure)
        if not frame.get("airborne"):
            figure = self._stand(figure)
        return figure[: self.size[1] - SLACK]

    def _warped(self, part, moves):
        """Balanço de capa ou pano solto, sem recortar: pontos de "still" não saem do lugar."""
        from extra_frames import warp

        moved = [(x + PAD_SIDE, y + PAD_TOP, dx, dy) for x, y, dx, dy in moves]
        return warp(part, moved, [(x + PAD_SIDE, y + PAD_TOP) for x, y in self.spec["still"]])

    def _stand(self, figure):
        """No chão, o pé mais baixo encosta na linha do original; a sombra fica onde estava."""
        rows = np.nonzero((figure[..., 3] > 100).any(1))[0]
        drop = self.floor - rows[-1]
        figure = np.roll(figure, drop, axis=0)
        if drop > 0:
            figure[:drop] = 0
        elif drop < 0:
            figure[drop:] = 0
        if not self.shadow.any():
            return figure
        ground = Image.fromarray(self.shadow, "RGBA")
        ground.alpha_composite(Image.fromarray(figure, "RGBA"))
        return np.array(ground)
