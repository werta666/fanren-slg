"""Bake the generated wall elevations into isometric Godot sprites.

Run python tools/bake_wall_atlases.py with Pillow, numpy and perfect-pixel
(tested with 0.1.4). This replaces the older procedural atlas workflow.
The five elevations and jobs.jsonl in output/imagegen/walls are the inputs.
Reimport the sprites in Godot and run tests/world_walls.gd after baking.
The game loads only the final PNGs.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter, ImageColor

try:
    from perfect_pixel.perfect_pixel import refine_grids, sample_median
except ImportError:
    from perfect_pixel.perfect_pixel_noCV2 import refine_grids, sample_median

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "output/imagegen/walls"
SPRITES = ROOT / "assets/sprites"
TILES = SPRITES / "generated_wall_masks"
SIZE = 128
STEP = 48  # 96 x 48 diamond
HALF = STEP // 2
ANCHOR = (64, 104)
DIRECTIONS = {1: (STEP, HALF), 2: (-STEP, -HALF), 4: (-STEP, HALF), 8: (STEP, -HALF)}
INK = (27, 24, 36)

# Crop one complete repeat, excluding the termination at either end.
# (source rectangle, face height, half thickness, matching palette donors)
STYLES = {
    "village": ((171, 258, 756, 764), 48, 4, ["village_palisade", "village_watchtower"]),
    "town": ((229, 366, 778, 691), 43, 8, ["town_wall_tower"]),
    "city": ((256, 335, 766, 710), 53, 9, ["city_wall_gate"]),
    "cave": ((49, 316, 512, 699), 47, 8, ["cave_spirit_tower"]),
    "sect": ((42, 361, 512, 652), 48, 8, ["sect_thunder_tower", "sect_stargaze_tower"]),
}


def snap(lines, length, count):
    # Perfect Pixel finds local edges. Lock the span and stop cumulative drift
    # from dropping/duplicating columns between two adjacent game tiles.
    lines = np.asarray(lines)
    grid = np.linspace(0, length, count + 1)
    nearest = lines[abs(grid[:, None] - lines).argmin(axis=1)]
    grid = np.where(abs(nearest - grid) < length * .23 / count, nearest, grid)
    grid[0], grid[-1] = 0, length
    return grid.round().astype(int)


def pixel_face(name):
    rect, h, _, _ = STYLES[name]
    src = np.array(Image.open(SOURCE / (name + ".png")).convert("RGB").crop(rect))
    xs, ys = refine_grids(src[:, :, ::-1].copy(), STEP, h, .10)
    # Key before filtering. Do not let the magenta matte tint the stake tips.
    r, g, b = src.astype(int).transpose(2, 0, 1)
    matte = np.minimum(r, b) - g > 75
    src[matte] = INK
    rgba = np.dstack((src, np.uint8(~matte) * 255))
    face = sample_median(rgba, snap(xs, src.shape[1], STEP), snap(ys, src.shape[0], h))
    return face[::-1].copy()  # index the material upwards from its foundation


def palette(name):
    # Retain each adjacent defense building's core palette. Add intermediate
    # values for 1px sunlit bevels, shadow planes and small inlaid motifs.
    extra = {
        "village": "72412a 45271e 995634 b77143 e9b472 f8d392",
        "town": "1d3142 355b77 537d98 748da0 736782 95b9cf",
        "city": "5e595b 948e7d b7ab8c e4d3ae 9b97a6",
        "cave": "28665a 39876a 4fc398 95e6bb ccfad9 729886 abc7a7 cfd6b7",
        "sect": "844424 9f512b c78533 eab651 ffe9a6 e8e2d6 5eceb8 25878b",
    }
    colors = {INK} | {ImageColor.getrgb("#" + x) for x in extra[name].split()}
    for donor in STYLES[name][3]:
        tile = Image.open(SPRITES / ("bldg_" + donor + ".png")).convert("RGBA")
        colors.update(c[:3] for n, c in tile.getcolors(tile.width * tile.height) if c[3] == 255 and n >= 12)
    colors = sorted(colors)
    pal = Image.new("P", (1, 1))
    pal.putpalette(np.array(colors, dtype=np.uint8).tobytes())
    return pal


class Wall:
    def __init__(self, name):
        self.name = name
        _, self.h, self.radius, _ = STYLES[name]
        self.pal = palette(name)
        self.face = pixel_face(name)
        self.profile = (self.face[:, :, 3] > 127).sum(axis=0)
        self.face = self.face[:, :, :3].astype(float)
        self.face = (self.face - 110) * 1.12 + 110
        self.light = np.array([1, 1, 1])
        self.shade = np.array([.73, .76, .84])
        if name == "city":
            self.light = np.array([.91, .94, .98])
            self.shade = np.array([.56, .58, .84])
        if name == "village":
            self.light = np.array([.85, .94, 1])
        if name == "sect":
            self.light = np.array([.94, .97, 1])

    def crown(self, a, b):
        """Height and top material in local coordinates along/across a run."""
        k = (a + HALF) % STEP
        rim = self.radius - 1 - min(abs(b), abs(b + 1))
        if self.name == "village":
            # Raise the six individual stake tips from the keyed silhouette.
            rise = min(int(self.profile[k]) - 40, 2 * rim + 1)
            h = 40 + 2 * rise - int(rise > 1)
            tint = (1.1, 1.08, 1.0, .98, .82, .68, .60, .45)[a % 8]
            return h, self.face[42 + min(3, rise), 19] * tint
        if self.name == "city":
            h = 53 if self.profile[k] > 48 else 44
            # Terminate the butt of each battlement with a thin cut-stone edge.
            edge = k % 24 in (5, 18) or rim == 0
            return h, self.face[41, k] * (1.19 if edge else 1.03)
        if self.name in ("town", "cave"):
            # Mirror the barrel tiles on the other slope of the roof.
            delta = int(round(rim * .62))
            rgb = self.face[self.h - 7 + delta, k]
            if rim == self.radius - 1:
                rgb = self.face[self.h - 2, k] * (1.2 if b == 0 else .72)
            return self.h - 5 + delta, rgb * (.90 if b > 0 else 1.06)
        # Gilt stone coping with a raised spine.
        rgb = self.face[45 if rim < 2 or rim > 5 else 44, k]
        return self.h + (rim > 5), rgb * (1.12 if rim in (1, 6) else .87)

    def section(self, mask, length):
        """Union the arms on the ground *before* projecting, including turns."""
        r = self.radius
        sx, sy = bool(mask & 3), bool(mask & 12)
        turns = sx and sy
        if not turns:
            mask = 12 if sy else 3
        shift = HALF if length == STEP and self.name in ("cave", "sect") else 0
        cells = {}
        for bit, dx, dy in ((1, 1, 0), (2, -1, 0), (4, 0, 1), (8, 0, -1)):
            if not mask & bit:
                continue
            for n in range(length):
                for b in range(-r, r):
                    a = n if dx + dy > 0 else -n - 1
                    u, v = (a, b) if dx else (b, a)
                    cells[u, v] = self.crown(a + shift, b)
        if turns:
            # A dressed post at the central intersection closes inside corners
            # even on a T or +; never leave two overlapping cut ends.
            for u in range(-r, r):
                for v in range(-r, r):
                    cells[u, v] = self.corner_top(u, v)
        return cells

    def corner_top(self, u, v):
        r = self.radius
        d = min(r - 1 - u, r - 1 - v, u + r, v + r)
        heights = {"town": 44, "cave": 48, "village": 49, "sect": 50, "city": 55}
        colors = {"village": "b07e4e", "town": "6092ae", "city": "cec29e",
                  "cave": "5eceb8", "sect": "fcd07c"}
        color = np.array(ImageColor.getrgb("#" + colors[self.name]))
        rise = int(d >= 2) * 2 if self.name != "city" else 0
        if self.name in ("sect", "cave") and d >= r - 3:
            return heights[self.name] + 5, np.array([172, 241, 223]) * (1 if d > r-3 else .66)
        return heights[self.name] + rise, color * (1.1 if d in (0, 2) else .83)

    def material(self, a, b, height, turn, length, mask, axis):
        """Visible run, return or pier. Only an actually free end gets trim."""
        k = (a + HALF) % STEP
        if length == STEP and self.name in ("cave", "sect"):
            k = a % STEP
        r = self.radius
        end_face = b >= r
        pier = turn and -r <= a < r
        col = self.face[:, k].copy()
        if self.name in ("sect", "cave") and (turn or end_face):
            # Frame the ends with the corner filigree from the source field.
            # The central seal fits on the broad face without any stretching.
            x = (a + r) % (2 * r)
            edge = min(x, 2 * r - 1 - x)
            bottom, top = (8, 31) if self.name == "cave" else (8, 35)
            col[bottom:top] = self.face[bottom:top, edge]
            if pier or end_face:
                col[bottom:top] *= 1 if edge > 1 else .65
                if self.name == "cave":
                    col[16:24] = self.face[16:24, x + 16]
                else:
                    col[18:26] = self.face[18:26, x + 17]
        if self.name == "city" and (pier or end_face):
            col[44:] = self.face[44:, 12]
        if self.name == "village" and (pier or end_face):
            col[41:] = self.face[37, 11]
        if height > self.h:
            col = np.pad(col, ((0, height - self.h), (0, 0)), mode="edge")
        if pier:
            col[-2:] *= .7
        cap = (a == -length and not mask & (2 << axis)) or (a == length - 1 and not mask & (1 << axis))
        if cap or (pier and a in (-r, r - 1)) or (end_face and a == r - 1):
            col *= .62
        return col[:height]

    def project(self, mask, icon=False):
        """Rasterise each visible vertical face on an exact two-to-one grid."""
        length = STEP if icon else HALF
        cx, cy = (64, 94) if icon else ANCHOR
        turn = bool(mask & 3 and mask & 12)
        cells = self.section(mask, length)
        buf = np.zeros((SIZE, SIZE, 4), dtype=float)
        # Samples on the front two faces are half a pixel apart in depth.
        # Projecting common integer world coordinates avoids subpixel cracks.
        for u, v in sorted(cells, key=sum):
            h, top = cells[u, v]
            x, y = cx + u - v, cy + (u + v) // 2 + 1
            for axis, a, b, px, neighbour in (
                (0, u, v, x-1, (u, v+1)), (2, v, u, x, (u+1, v))
            ):
                other = cells.get(neighbour, (0,))[0]
                if other >= h:
                    continue
                if other:
                    # A vertical step in the crown (merlon, ridge or stake).
                    col = np.array(top) * (.84 if axis == 0 else .61)
                else:
                    col = self.material(a, b, h, turn, length, mask, axis)[::-1]
                    col *= self.light if axis == 0 else self.shade
                buf[y-h:y-other, px, :3] = col
                buf[y-h:y-other, px, 3] = 255
            if (u + v) % 2 == 0:
                buf[y-h-1, x-1:x+1, :3] = top
                buf[y-h-1, x-1:x+1, 3] = 255
        return Image.fromarray(np.clip(buf, 0, 255).astype(np.uint8))

    def finish(self, tile, mask, runs):
        # Ink the exposed silhouette only. Include the neighbour in the
        # edge test, so a run never gets a dark outline across each joint.
        alpha = tile.getchannel("A")
        solid = alpha.copy()
        for bit, offset in DIRECTIONS.items():
            if mask & bit:
                n = runs[0 if bit < 4 else 1]
                solid.paste(255, (offset[0], offset[1], SIZE+offset[0], SIZE+offset[1]), n)
        rim = np.array(solid.filter(ImageFilter.MinFilter(3))) == 0
        rgb = np.array(tile.convert("RGB"))
        rgb[rim] = INK
        out = Image.fromarray(rgb).quantize(palette=self.pal, dither=Image.Dither.NONE).convert("RGB")
        out.putalpha(alpha)
        return out

    def bake(self):
        tiles = [self.project(mask) for mask in range(16)]
        runs = [tiles[i].getchannel("A") for i in (3, 12)]
        atlas = Image.new("RGBA", (SIZE * 4, SIZE * 4))
        for mask, tile in enumerate(tiles):
            atlas.paste(self.finish(tile, mask, runs), (mask % 4 * SIZE, mask // 4 * SIZE))
        icon = self.finish(self.project(0, True), 0, runs)
        return atlas, icon


def check_joins(art):
    """Each projected wall column must be solid between its top and base."""
    tiles = {}
    for name, (atlas, _) in art.items():
        frames = set()
        for mask in range(16):
            x, y = mask % 4 * SIZE, mask // 4 * SIZE
            tile = atlas.crop((x, y, x + SIZE, y + SIZE))
            frames.add(tile.tobytes())
            alpha = tile.getchannel("A")
            if len(frames) != mask + 1 or not alpha.getpixel(ANCHOR):
                raise ValueError(f"Duplicate or unanchored tile {name} {mask}")
            tiles[name, mask] = alpha
    for bit, opposite in ((1, 2), (4, 8)):
        dx, dy = DIRECTIONS[bit]
        for first, a in tiles.items():
            if not first[1] & bit:
                continue
            for second, b in tiles.items():
                if not second[1] & opposite:
                    continue
                pair = Image.new("L", (SIZE + abs(dx), SIZE + dy))
                pair.paste(a, (max(0, -dx), 0))
                pair.paste(b, (max(0, dx), dy), b)
                mask = np.asarray(pair.crop(pair.getbbox())) > 0
                # A missing column or second opaque interval is a crack.
                rises = np.diff(mask, axis=0, prepend=0)
                if not np.all((rises > 0).sum(axis=0) == 1):
                    raise ValueError(f"Gap between {first} and {second} along bit {bit}")


def main():
    art = {name: Wall(name).bake() for name in STYLES}
    check_joins(art)
    TILES.mkdir(exist_ok=True)
    for name, (atlas, icon) in art.items():
        atlas.save(TILES / f"bldg_{name}_wall_atlas.png")
        icon.save(SPRITES / f"bldg_{name}_wall.png")
        print(name, "atlas and standalone sprite")


if __name__ == "__main__":
    main()
