import os, math, random, wave, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEX = os.path.join(ROOT, "textures")
AUD = os.path.join(ROOT, "audio")
os.makedirs(TEX, exist_ok=True)
os.makedirs(AUD, exist_ok=True)
random.seed(7)
np.random.seed(7)

def save(img, name):
    img.save(os.path.join(TEX, name))
    print("tex", name)

def noise_img(w, h, lo, hi, blur=6):
    a = np.random.randint(lo, hi + 1, (h, w)).astype(np.float32)
    im = Image.fromarray(a.astype(np.uint8), "L").resize((w, h), Image.BILINEAR)
    if blur:
        im = im.filter(ImageFilter.GaussianBlur(blur))
    return im

def macro(base_img, amount=0.075, scale=48):
    w, h = base_img.size
    n = np.random.normal(0, 1, (max(2, h // scale), max(2, w // scale)))
    n = np.clip(n, -2.2, 2.2) / 2.2 * 0.5
    im = Image.fromarray(((n * 0.5 + 0.5) * 255).astype(np.uint8), "L").resize((w, h), Image.BICUBIC)
    arr = np.asarray(base_img).astype(np.float32)
    mod = 1.0 + (np.asarray(im).astype(np.float32) / 255.0 - 0.5) * 2.0 * amount
    if arr.ndim == 3:
        arr[..., :3] *= mod[..., None]
    else:
        arr *= mod
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), base_img.mode)

def stamp(draw, pts, fill, S, shadow=None):
    xs = [p[0] for p in pts]; ys = [p[1] for p in pts]
    ox = 0 if (min(xs) >= 0 and max(xs) < S) else None
    offsets = [(0, 0)]
    if min(xs) < 0: offsets.append((S, 0))
    if max(xs) > S: offsets.append((-S, 0))
    if min(ys) < 0: offsets += [(0, S), (-S, S), (S, S)]
    if max(ys) > S: offsets += [(0, -S), (-S, -S), (S, -S)]
    for dx, dy in offsets:
        p = [(x + dx, y + dy) for x, y in pts]
        if shadow:
            draw.polygon([(x + dx + 1, y + dy + 2) for x, y in pts], fill=shadow)
        draw.polygon(p, fill=fill)

# ---------------- grass ----------------
# Smooth painted turf with a faint stipple. Detail comes from flowers, props
# and lighting; keeping the base quiet avoids a boiling, high-contrast carpet.
S = 512
grass = Image.new("RGBA", (S, S), (108, 157, 74, 255))
grass = macro(grass, 0.05, 96)
gd = ImageDraw.Draw(grass, "RGBA")
for i in range(900):
    x = random.uniform(0, S); y = random.uniform(0, S)
    rx = random.uniform(1.4, 3.2); ry = rx * random.uniform(0.6, 1.0)
    col = random.choice([(118, 167, 80), (97, 145, 66), (129, 175, 88)])
    gd.ellipse([x - rx, y - ry, x + rx, y + ry], fill=col + (random.randint(10, 22),))
# a scattering of tiny three-leaf clovers, all close in value
leaf_cols = [(112, 170, 78), (120, 178, 84), (128, 184, 90)]
for i in range(130):
    cx = random.uniform(0, S); cy = random.uniform(0, S)
    cr = random.uniform(3.2, 6.2)
    for k in range(3):
        a = -math.pi / 2 + k * math.tau / 3 + random.uniform(-0.12, 0.12)
        lx = cx + math.cos(a) * cr * 0.5; ly = cy + math.sin(a) * cr * 0.44
        lr = random.uniform(cr * 0.4, cr * 0.55)
        gd.ellipse([lx - lr, ly - lr * 0.82, lx + lr, ly + lr * 0.82], fill=random.choice(leaf_cols) + (random.randint(24, 42),))
    gd.ellipse([cx - 1.4, cy - 1.1, cx + 1.4, cy + 1.1], fill=(140, 192, 96, 30))
# tiny flowers
for i in range(22):
    x = random.uniform(0, S); y = random.uniform(0, S)
    r = random.uniform(1.5, 2.6)
    petal = random.choice([(246, 242, 226, 120), (248, 190, 204, 110), (250, 214, 130, 105)])
    for k in range(5):
        a = k * math.tau / 5
        gd.ellipse([x + math.cos(a) * r - r * 0.7, y + math.sin(a) * r - r * 0.7, x + math.cos(a) * r + r * 0.7, y + math.sin(a) * r + r * 0.7], fill=petal)
    gd.ellipse([x - 1.0, y - 1.0, x + 1.0, y + 1.0], fill=(232, 190, 82, 150))
grass = grass.filter(ImageFilter.GaussianBlur(0.45))
save(grass, "grass.png")


# ---------------- dirt ----------------
dirt = Image.new("RGBA", (S, S), (180, 137, 84, 255))
dirt = macro(dirt, 0.10, 48)
dd = ImageDraw.Draw(dirt, "RGBA")
for i in range(700):
    x = random.uniform(0, S); y = random.uniform(0, S)
    rx = random.uniform(8, 30); ry = rx * random.uniform(0.4, 0.9)
    dd.ellipse([x - rx, y - ry, x + rx, y + ry], fill=random.choice([(163, 118, 69, 28), (198, 157, 104, 26), (145, 101, 58, 24)]))
for i in range(1500):
    x = random.uniform(0, S); y = random.uniform(0, S)
    rx = random.uniform(2, 7); ry = rx * random.uniform(0.4, 1.0)
    col = random.choice([(156, 110, 65), (199, 158, 108), (132, 90, 52), (180, 137, 84)])
    a = random.randint(40, 96)
    dd.ellipse([x - rx, y - ry, x + rx, y + ry], fill=col + (a,))
for i in range(420):
    x = random.uniform(0, S); y = random.uniform(0, S)
    r = random.uniform(2, 5)
    ang = random.uniform(0, math.tau)
    pts = [(x + math.cos(ang + k * 2.1) * r, y + math.sin(ang + k * 2.1) * r * 0.5) for k in range(5)]
    dd.polygon(pts, fill=(128, 86, 50, 70))
save(dirt, "dirt.png")

# dirt patch with a gently ruffled, soft alpha edge
patch = dirt.copy()
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
cx, cy = S / 2, S / 2
rad = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
ang = np.arctan2(yy - cy, xx - cx)
edge = 200 + 12 * np.sin(ang * 5 + 0.4) + 7 * np.sin(ang * 9 + 1.1) + 4 * np.sin(ang * 14 + 2.0)
alpha = np.clip((edge - rad) / 24.0, 0, 1)
# shallow leaf-shaped pulls, never deep enough to cut star points
for i in range(28):
    a = random.uniform(0, math.tau); r = random.uniform(160, 205)
    px, py = cx + math.cos(a) * r, cy + math.sin(a) * r
    lr = random.uniform(10, 18)
    dist = np.sqrt((xx - px) ** 2 + (yy - py) ** 2)
    alpha *= 1.0 - 0.12 * np.clip(1.0 - dist / lr, 0, 1)
patch.putalpha(Image.fromarray((alpha * 255).astype(np.uint8)))
patch = patch.filter(ImageFilter.GaussianBlur(1.0))
save(patch, "dirt_patch.png")

# ---------------- sand ----------------
sand = Image.new("RGBA", (S, S), (232, 207, 152, 255))
sand = macro(sand, 0.09, 40)
sd = ImageDraw.Draw(sand, "RGBA")
for i in range(2400):
    x = random.uniform(0, S); y = random.uniform(0, S)
    r = random.uniform(1.2, 3.6)
    sd.ellipse([x - r, y - r, x + r, y + r], fill=random.choice([(240, 221, 176, 130), (216, 184, 118, 120), (201, 166, 100, 90)]))
save(sand, "sand.png")

# ---------------- cliff stripes ----------------
cliff = Image.new("RGBA", (S, S), (194, 158, 134, 255))
cd = ImageDraw.Draw(cliff, "RGBA")
cols = [(194, 163, 142), (178, 146, 130), (205, 178, 154), (166, 132, 124), (187, 154, 138), (173, 139, 128)]
y = 0; i = 0
while y < S:
    h = random.choice([20, 26, 32, 38, 46, 56])
    cd.rectangle([0, y, S, y + h], fill=cols[i % len(cols)] + (255,))
    # soft wavy sediment seams
    for k in range(random.randint(1, 3)):
        gy = y + random.uniform(0, h)
        pts = []
        for x in range(0, S + 12, 12):
            pts.append((x, gy + math.sin(x * 0.018 + i) * 3.0 + random.uniform(-1.5, 1.5)))
        cd.line(pts, fill=(105, 78, 74, random.randint(18, 42)), width=random.choice([1, 2]))
    # sparse vertical cracks, not planks
    for k in range(random.randint(1, 3)):
        gx = random.uniform(0, S)
        cd.line([(gx, y), (gx + random.uniform(-8, 8), y + h)], fill=(112, 84, 80, random.randint(20, 45)), width=1)
    y += h; i += 1
cliff = macro(cliff, 0.06, 24)
cd = ImageDraw.Draw(cliff, "RGBA")
for k in range(260):
    x = random.uniform(0, S); y = random.uniform(0, S)
    r = random.uniform(0.8, 2.2)
    cd.ellipse([x - r, y - r, x + r, y + r], fill=random.choice([(120, 92, 84, 30), (236, 214, 188, 28)]))
# long, wandering fractures break up the sediment bands
for k in range(12):
    gx = random.uniform(0, S)
    phase = random.uniform(0, math.tau)
    pts = []
    for yy in range(-8, S + 24, 14):
        pts.append((gx + math.sin(yy * 0.045 + phase) * 4.5 + random.uniform(-1.2, 1.2), yy))
    cd.line(pts, fill=(104, 78, 72, random.randint(28, 58)), width=random.choice([1, 2]))
save(cliff, "cliff.png")

# ---------------- roof shingles (blue, plus hue variants) ----------------
def shingles(base, light, dark, seam):
    im = Image.new("RGBA", (S, S), base + (255,))
    d = ImageDraw.Draw(im, "RGBA")
    row_h = 40; shw = 64
    for row in range(-1, S // row_h + 2):
        y = row * row_h
        off = (row % 2) * (shw // 2)
        for cx in range(-shw, S + shw, shw):
            x0 = cx + off; y0 = y
            d.rounded_rectangle([x0 + 2, y0 + 2, x0 + shw - 4, y0 + row_h + 6], radius=10, fill=base + (255,), outline=seam + (255,), width=3)
            d.arc([x0 + 6, y0 + 2, x0 + shw - 8, y0 + row_h - 8], 200, 340, fill=light + (220,), width=4)
            d.line([x0 + 6, y0 + row_h - 4, x0 + shw - 8, y0 + row_h - 4], fill=dark + (230,), width=4)
    # grain
    for k in range(520):
        x = random.uniform(0, S); y = random.uniform(0, S)
        d.point((x, y), fill=random.choice([light + (16,), dark + (18,), (255, 255, 255, 10)]))
    return im
save(shingles((43, 95, 200), (111, 160, 240), (27, 63, 148), (20, 48, 120)), "roof_blue.png")
save(shingles((216, 50, 58), (245, 140, 120), (150, 30, 40), (110, 24, 30)), "roof_red.png")

# ---------------- striped awning ----------------
awning = Image.new("RGBA", (512, 256), (250, 240, 218, 255))
ad = ImageDraw.Draw(awning, "RGBA")
for x in range(0, 512, 64):
    ad.rectangle([x + 4, 0, x + 36, 256], fill=(222, 98, 78, 235))
for y in range(0, 256, 8):
    ad.rectangle([0, y, 512, y + 3], fill=(255, 255, 255, 18))
awning = awning.filter(ImageFilter.GaussianBlur(0.4))
save(awning, "awning_stripes.png")
save(shingles((232, 138, 42), (250, 190, 110), (170, 90, 30), (130, 70, 20)), "roof_orange.png")
save(shingles((124, 191, 58), (180, 225, 100), (80, 140, 40), (60, 110, 30)), "roof_green.png")

# ---------------- plaster ----------------
plaster = Image.new("RGBA", (S, S), (233, 228, 218, 255))
plaster = macro(plaster, 0.07, 28)
pd = ImageDraw.Draw(plaster, "RGBA")
for k in range(2000):
    x = random.uniform(0, S); y = random.uniform(0, S)
    r = random.uniform(0.6, 2.2)
    pd.ellipse([x - r, y - r, x + r, y + r], fill=random.choice([(210, 204, 192, 60), (250, 246, 238, 70)]))
save(plaster, "plaster.png")

# ---------------- door wood swirl ----------------
door = Image.new("RGBA", (S, S), (168, 72, 42, 255))
door = macro(door, 0.07, 20)
ddr = ImageDraw.Draw(door, "RGBA")
# plank grain
for k in range(90):
    x0 = random.uniform(0, S)
    pts = [(x0 + math.sin(y * 0.02 + k) * 4, y) for y in range(0, S, 8)]
    ddr.line(pts, fill=(122, 48, 28, random.randint(30, 80)), width=random.randint(1, 3))
# swirling grain from near the bottom centre
for r in range(12, 420, 10):
    pts = []
    for t in range(0, 360, 8):
        a = math.radians(t)
        rr = r + 12 * math.sin(a * 3 + r * 0.05)
        pts.append((256 + math.cos(a) * rr * 0.9, 470 + math.sin(a) * rr * 0.85))
    ddr.line(pts + [pts[0]], fill=random.choice([(122, 48, 28, 110), (196, 96, 58, 90)]), width=random.choice([2, 3]))
save(door, "door_wood.png")

# ---------------- bark ----------------
bark = Image.new("RGBA", (S, S), (138, 90, 43, 255))
bark = macro(bark, 0.1, 16)
bd = ImageDraw.Draw(bark, "RGBA")
for k in range(170):
    x = random.uniform(0, S)
    w = random.uniform(6, 26)
    y0 = random.uniform(-40, S); y1 = y0 + random.uniform(120, 420)
    bd.rounded_rectangle([x, y0, x + w, y1], radius=w // 2, fill=random.choice([(184, 122, 60, 120), (94, 58, 27, 120), (160, 100, 48, 100)]))
for k in range(500):
    x = random.uniform(0, S); y = random.uniform(0, S)
    bd.line([x, y, x + random.uniform(-4, 4), y + random.uniform(10, 40)], fill=(60, 36, 16, 80), width=2)
save(bark, "bark.png")

# ---------------- canopy leaf pattern ----------------
leaf = Image.new("RGBA", (S, S), (31, 122, 82, 255))
layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
ld = ImageDraw.Draw(layer, "RGBA")
step = 42
for row in range(-1, S // step + 2):
    for col in range(-1, S // step + 2):
        cx = col * step + (row % 2) * step / 2
        cy = row * step * 0.82
        r = random.uniform(13, 20)
        pts = [(cx, cy - r), (cx + r * 0.9, cy), (cx, cy + r * 0.8), (cx - r * 0.9, cy)]
        colr = random.choice([(46, 158, 107, 210), (22, 100, 68, 220), (140, 207, 79, 140), (31, 122, 82, 200)])
        ld.polygon(pts, fill=colr)
        ld.line([(cx, cy - r * 0.7), (cx, cy + r * 0.6)], fill=(18, 86, 58, 130), width=2)
leaf = Image.alpha_composite(leaf, layer)
leaf = macro(leaf, 0.07, 32)
save(leaf, "leaf.png")


# ---------------- palm frond ----------------
pw, ph = 512, 200
palm = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
pd = ImageDraw.Draw(palm, "RGBA")
top, bot = [], []
for i in range(41):
    t = i / 40.0
    x = 16 + t * 480
    half = 64 * (math.sin(math.pi * min(1.0, t * 1.08)) ** 0.58)
    half *= 1.0 - 0.035 * math.sin(t * 30.0)
    top.append((x, 100 - half))
    bot.append((x, 100 + half))
shape = top + list(reversed(bot))
pd.polygon(shape, fill=(72, 148, 66, 255))
pd.line(top, fill=(96, 176, 86, 255), width=3)
pd.line(bot, fill=(52, 120, 54, 255), width=3)
# central rib
pd.line([(16, 100), (496, 100)], fill=(45, 102, 48, 255), width=6)
# shallow serrations keep the silhouette feathery without eating the leaf
for i in range(1, 24):
    x = 20 + i * 20.0
    half = 62 * (math.sin(math.pi * min(1.0, i / 24.0 * 1.08)) ** 0.58)
    pd.polygon([(x - 8, 100 - half), (x + 3, 100 - half * 0.86), (x + 9, 100 - half * 1.02)], fill=(0, 0, 0, 0))
    pd.polygon([(x - 8, 100 + half), (x + 3, 100 + half * 0.86), (x + 9, 100 + half * 1.02)], fill=(0, 0, 0, 0))
# painted pinnae veins give the frond its feather pattern up close
for i in range(6, 38):
    x = 16 + i * 13.0
    half = 58 * (math.sin(math.pi * min(1.0, i / 40.0 * 1.08)) ** 0.58)
    pd.line([(x, 100), (x + 30, 100 - half * 0.88)], fill=(47, 110, 52, 150), width=2)
    pd.line([(x, 100), (x + 30, 100 + half * 0.88)], fill=(47, 110, 52, 150), width=2)
palm = palm.filter(ImageFilter.GaussianBlur(0.5))
save(palm, "palm_frond.png")
# ---------------- plaza diamond tiles ----------------
s = 128
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32)
u = xx + yy; v = xx - yy
parity = (np.floor(u / s) + np.floor(v / s)).astype(np.int64) % 2
c1 = np.array([203, 197, 184], np.float32)
c2 = np.array([186, 180, 167], np.float32)
arr = np.where(parity[..., None] == 0, c1, c2)
# bevel and AO seams
e1 = np.minimum(np.mod(u, s), s - np.mod(u, s))
e2 = np.minimum(np.mod(v, s), s - np.mod(v, s))
edge = np.minimum(e1, e2)
ao = np.clip(edge / 8.0, 0, 1)
arr *= (0.70 + 0.30 * ao)[..., None]
hi = (edge > 8) & (edge < 13)
arr = np.where(hi[..., None], arr * 1.07 + 5, arr)
# fine grain
arr += np.random.normal(0, 4.0, (S, S, 3))
arr = np.clip(arr, 0, 255).astype(np.uint8)
plaza = Image.fromarray(arr, "RGB").convert("RGBA")
save(plaza, "plaza.png")

# ---------------- water caustics ----------------
w = 256
yy, xx = np.mgrid[0:w, 0:w].astype(np.float32)
pat = (np.sin(xx * 0.19 + np.sin(yy * 0.07) * 3.0) + np.sin(yy * 0.23 + np.cos(xx * 0.09) * 2.0) + np.sin((xx + yy) * 0.11))
pat = (pat + 3) / 6
pat = np.clip((pat - 0.55) / 0.28, 0, 1) ** 2
a = (pat * 210).astype(np.uint8)
caustic = np.zeros((w, w, 4), np.uint8)
caustic[..., 0:3] = 220; caustic[..., 3] = a
save(Image.fromarray(caustic, "RGBA"), "caustic.png")

# ---------------- blob shadow ----------------
bs = 128
yy, xx = np.mgrid[0:bs, 0:bs].astype(np.float32)
d = np.sqrt((xx - bs / 2) ** 2 + (yy - bs / 2) ** 2) / (bs / 2)
alpha = np.clip((1.0 - d) ** 2.4, 0, 1) * 0.55
alpha = np.array(Image.fromarray((alpha * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7)), np.float32) / 255.0
bsim = np.zeros((bs, bs, 4), np.uint8)
bsim[..., 0] = 40; bsim[..., 1] = 54; bsim[..., 2] = 68
bsim[..., 3] = (np.clip(alpha, 0, 1) * 255).astype(np.uint8)
save(Image.fromarray(bsim, "RGBA"), "blob_shadow.png")

# ---------------- faces ----------------
def face(path, kind="neutral"):
    im = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im, "RGBA")
    blush = (247, 165, 154, 92)
    d.ellipse([52, 300, 158, 366], fill=blush)
    d.ellipse([354, 300, 460, 366], fill=blush)
    if kind in ("neutral", "happy", "surprised"):
        for x in (146, 366):
            d.ellipse([x - 54, 190, x + 54, 318], fill=(28, 22, 20, 255))
            d.ellipse([x - 40, 206, x - 12, 240], fill=(255, 255, 255, 240))
            d.ellipse([x + 20, 270, x + 34, 284], fill=(255, 255, 255, 170))
        if kind == "surprised":
            for x in (146, 366):
                d.ellipse([x - 62, 182, x + 62, 326], outline=(28, 22, 20, 255), width=14)
    else:
        for x in (146, 366):
            d.arc([x - 52, 210, x + 52, 300], 200, 340, fill=(28, 22, 20, 255), width=16)
    # nose
    d.ellipse([232, 296, 280, 338], fill=(232, 112, 74, 255))
    d.ellipse([242, 306, 262, 320], fill=(255, 160, 120, 160))
    # mouth
    if kind == "happy":
        d.ellipse([222, 344, 290, 392], fill=(90, 40, 34, 255))
        d.ellipse([236, 356, 276, 382], fill=(220, 110, 100, 255))
    elif kind == "surprised":
        d.ellipse([236, 350, 276, 392], fill=(90, 40, 34, 255))
    else:
        d.arc([224, 338, 288, 380], 20, 160, fill=(90, 40, 34, 255), width=9)
    save(im, path)
face("face_neutral.png", "neutral")
face("face_blink.png", "blink")
face("face_happy.png", "happy")
face("face_surprised.png", "surprised")

# villager face (dot eyes, wide muzzle area left transparent)
def vface(name, eyecol=(30, 22, 18), muzzle=False, muzzle_col=(240, 222, 205)):
    im = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im, "RGBA")
    if muzzle:
        d.ellipse([128, 250, 384, 430], fill=muzzle_col + (255,))
        d.ellipse([196, 300, 236, 344], fill=(90, 60, 50, 200))
        d.ellipse([276, 300, 316, 344], fill=(90, 60, 50, 200))
        d.arc([220, 350, 292, 392], 20, 160, fill=(90, 60, 50, 230), width=7)
    d.ellipse([142, 170, 206, 250], fill=eyecol + (255,))
    d.ellipse([306, 170, 370, 250], fill=eyecol + (255,))
    d.ellipse([160, 184, 180, 208], fill=(255, 255, 255, 230))
    d.ellipse([324, 184, 344, 208], fill=(255, 255, 255, 230))
    d.ellipse([76, 268, 142, 312], fill=(247, 165, 154, 80))
    d.ellipse([370, 268, 436, 312], fill=(247, 165, 154, 80))
    save(im, name)
vface("face_boar.png", (36, 26, 20), True)
vface("face_pig.png", (42, 28, 26), True, (246, 170, 168))

# ---------------- glove cursor ----------------
g = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
d = ImageDraw.Draw(g, "RGBA")
black = (20, 18, 18, 255); white = (255, 255, 255, 255)
def glove(d, col, off=0, grow=0):
    # palm
    d.ellipse([36 - off, 62 - off, 104 + off, 114 + off], fill=col, outline=col, width=0)
    # pointing index finger
    d.rounded_rectangle([50 - off, 10 - off, 68 + off, 88 + off], radius=11 + off, fill=col)
    # thumb
    d.ellipse([24 - off, 62 - off, 58 + off, 92 + off], fill=col)
    # cuff
    d.rounded_rectangle([36 - off, 92 - off, 102 + off, 118 + off], radius=8 + off, fill=col)
glove(d, black, off=5)
glove(d, white)
d.rounded_rectangle([45, 97, 94, 112], radius=5, fill=(232, 232, 236, 255))
d.line([57, 100, 57, 109], fill=(200, 200, 208, 255), width=3)
save(g, "cursor_glove.png")

# ---------------- flowers ----------------
def flower(name, petal, center):
    im = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(im, "RGBA")
    d.line([64, 66, 64, 124], fill=(40, 110, 55, 255), width=7)
    d.ellipse([28, 88, 54, 106], fill=(52, 140, 70, 255))
    d.ellipse([74, 94, 100, 110], fill=(52, 140, 70, 255))
    for k in range(5):
        a = -math.pi / 2 + k * math.tau / 5
        px = 64 + math.cos(a) * 22; py = 46 + math.sin(a) * 22
        d.ellipse([px - 19, py - 19, px + 19, py + 19], fill=petal + (255,))
    d.ellipse([50, 32, 78, 60], fill=center + (255,))
    save(im, name)
flower("flower_red.png", (216, 70, 76), (245, 200, 90))
flower("flower_yellow.png", (248, 208, 72), (232, 152, 58))
flower("flower_pink.png", (240, 140, 180), (248, 214, 120))
flower("flower_white.png", (250, 248, 240), (240, 190, 80))

# ---------------- hats / umbrella / shirts ----------------
hat = Image.new("RGBA", (256, 256), (246, 238, 214, 255))
hd = ImageDraw.Draw(hat, "RGBA")
for k in range(34):
    x = random.uniform(0, 256); y = random.uniform(0, 256)
    r = random.uniform(10, 19)
    pts = []
    for j in range(10):
        a = -math.pi / 2 + j * math.tau / 10
        rr = r if j % 2 == 0 else r * 0.45
        pts.append((x + math.cos(a) * rr, y + math.sin(a) * rr))
    hd.polygon(pts, fill=(234, 180, 58, 235))
for k in range(26):
    x = random.uniform(0, 256); y = random.uniform(0, 256)
    r = random.uniform(1.6, 3.0)
    hd.ellipse([x - r, y - r, x + r, y + r], fill=(84, 170, 148, 150))
save(hat, "hat_stars.png")

def parasol(name, green, cream, seam):
    # Eight alternating gores; when wrapped round the dome they read as
    # stitched fabric panels rather than a woven basket.
    im = Image.new("RGBA", (512, 128), cream + (255,))
    d = ImageDraw.Draw(im, "RGBA")
    for i in range(8):
        x = i * 64
        if i % 2 == 0:
            d.rectangle([x, 0, x + 64, 128], fill=green + (255,))
        d.line([x, 0, x, 128], fill=seam + (255,), width=3)
    for i in range(0, 8, 2):
        for k in range(5):
            cx = i * 64 + random.uniform(12, 52)
            cy = random.uniform(18, 110)
            r = random.uniform(3.0, 5.5)
            d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=cream + (230,))
    im = im.filter(ImageFilter.GaussianBlur(0.6))
    save(im, name)
parasol("umbrella_green.png", (62, 132, 76), (244, 238, 216), (40, 86, 50))
parasol("umbrella_lilac.png", (154, 126, 188), (248, 232, 246), (104, 78, 138))

shirt = Image.new("RGBA", (256, 256), (248, 246, 238, 255))
shd = ImageDraw.Draw(shirt, "RGBA")
for k in range(12):
    x = random.uniform(24, 232); y = random.uniform(24, 232)
    r = random.uniform(6, 12)
    for j in range(5):
        a = j * math.tau / 5
        shd.ellipse([x + math.cos(a) * r - 3, y + math.sin(a) * r - 3, x + math.cos(a) * r + 3, y + math.sin(a) * r + 3], fill=(224, 132, 140, 90))
    shd.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(230, 184, 80, 140))
save(shirt, "shirt_white.png")

overalls = Image.new("RGBA", (256, 256), (70, 110, 180, 255))
od = ImageDraw.Draw(overalls, "RGBA")
for k in range(1400):
    x = random.uniform(0, 256); y = random.uniform(0, 256)
    od.point((x, y), fill=random.choice([(52, 88, 150, 90), (96, 138, 205, 80), (40, 70, 130, 70)]))
od.line([0, 64, 256, 64], fill=(200, 170, 90, 200), width=4)
save(overalls, "overalls.png")

# ---------------- rain streak ----------------
rain = Image.new("RGBA", (32, 64), (0, 0, 0, 0))
rd = ImageDraw.Draw(rain, "RGBA")
for y in range(4, 60):
    a = int(150 * (1 - abs(y - 32) / 34))
    rd.line([16, y, 16, y + 3], fill=(200, 225, 255, a), width=2)
save(rain, "rain_streak.png")

# ---------------- audio ----------------
SR = 44100
def write_wav(name, data):
    data = np.clip(data, -1, 1)
    pcm = (data * 32767).astype("<i2")
    with wave.open(os.path.join(AUD, name), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR)
        f.writeframes(pcm.tobytes())
    print("audio", name)

def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)

def marimba(freq, dur, amp=0.5, sr=SR):
    n = int(dur * sr)
    t = np.arange(n) / sr
    env = np.exp(-2.6 * t) * (1 - np.exp(-90 * t))
    s = (np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(4 * np.pi * freq * t) * np.exp(-3 * t)
         + 0.15 * np.sin(6 * np.pi * freq * t) * np.exp(-4 * t))
    return s * env * amp

def add(buf, sig, at):
    i = int(at * SR)
    if i >= len(buf): return
    j = min(len(buf), i + len(sig))
    buf[i:j] += sig[:j - i]

def day_loop():
    dur = 24.0
    buf = np.zeros(int(dur * SR))
    bpm = 96; beat = 60.0 / bpm
    chords = [[60, 64, 67, 71], [57, 60, 64, 67], [53, 57, 60, 64], [55, 59, 62, 65]]
    scale = [60, 62, 64, 67, 69, 72, 74, 76]
    for bar in range(4):
        root = chords[bar]
        t0 = bar * 4 * beat
        for j, note in enumerate(root):
            add(buf, marimba(midi(note), 2.6, 0.12), t0 + j * 0.02)
        for k in range(8):
            note = random.choice(scale) + (-12 if random.random() < 0.2 else 0)
            add(buf, marimba(midi(note), 1.2, 0.20), t0 + k * beat * 0.5)
            if k % 2 == 1:
                add(buf, marimba(midi(root[1] + 12), 0.7, 0.08), t0 + k * beat * 0.5)
    # soft pad
    t = np.arange(int(dur * SR)) / SR
    pad = (np.sin(2 * np.pi * midi(48) * t) + np.sin(2 * np.pi * midi(55) * t)) * 0.02
    pad *= (0.7 + 0.3 * np.sin(2 * np.pi * 0.08 * t))
    buf += pad
    # fade edges
    n = int(0.06 * SR)
    buf[:n] *= np.linspace(0, 1, n); buf[-n:] *= np.linspace(1, 0, n)
    write_wav("music_day.wav", buf / max(1e-6, np.max(np.abs(buf))) * 0.5)

def waves_loop():
    dur = 12.0
    n = int(dur * SR)
    t = np.arange(n) / SR
    noise = np.random.normal(0, 1, n)
    k = 900
    env = np.convolve(noise, np.ones(k) / k, mode="same")
    swell = 0.35 + 0.3 * (np.sin(2 * np.pi * t / dur * 2 - 1.2) * 0.5 + 0.5)
    buf = env * swell * 0.9
    buf = np.tanh(buf * 1.8)
    write_wav("ambience_waves.wav", buf / max(1e-6, np.max(np.abs(buf))) * 0.35)

def rain_loop():
    dur = 10.0
    n = int(dur * SR)
    noise = np.random.normal(0, 1, n)
    k = 90
    hiss = np.convolve(noise, np.ones(k) / k, mode="same")
    pat = np.zeros(n)
    for _ in range(400):
        p = random.randrange(0, n - 600)
        s = marimba(random.uniform(900, 2200), 0.02, 0.05)
        m = min(s.size, n - p)
        pat[p:p + m] += s[:m]
    buf = hiss * 0.5 + pat * 0.6
    write_wav("ambience_rain.wav", buf / max(1e-6, np.max(np.abs(buf))) * 0.45)

def blip():
    dur = 0.075; n = int(dur * SR); t = np.arange(n) / SR
    f = 780 + 500 * t / dur
    s = np.sin(2 * np.pi * f * t) * np.exp(-30 * t) * 0.35
    write_wav("sfx_blip.wav", s)
    dur = 0.12; n = int(dur * SR); t = np.arange(n) / SR
    s = np.sin(2 * np.pi * (500 + 900 * t) * t) * np.exp(-22 * t) * 0.3
    write_wav("sfx_pop.wav", s)

def axe():
    dur = 0.25; n = int(dur * SR); t = np.arange(n) / SR
    s = (np.sin(2 * np.pi * 140 * t) + 0.5 * np.sin(2 * np.pi * 210 * t)) * np.exp(-18 * t)
    s += np.random.normal(0, 1, n) * np.exp(-40 * t) * 0.25
    write_wav("sfx_axe.wav", s * 0.45)

def splash():
    dur = 0.6; n = int(dur * SR); t = np.arange(n) / SR
    s = np.random.normal(0, 1, n) * np.exp(-7 * t)
    s = np.convolve(s, np.ones(25) / 25, mode="same")
    write_wav("sfx_splash.wav", s * 0.35)

day_loop()
waves_loop()
rain_loop()
blip()
axe()
splash()
print("DONE")


# =====================================================================
# ASSET PASS - Indonesian village textures, faces, icons and audio.
# Appended content only: nothing above this line is modified.
# =====================================================================

# ---------------------------------------------------------------- tools ----
# Small helpers used by the appended content. Everything stays inside the
# prototype palette rules: quiet values, soft edges, no hard black.

def vfield(w, h, scale, seed=0, lo=0.0, hi=1.0):
    """Smooth value noise in [lo, hi]; `scale` is the feature size in pixels."""
    rng = np.random.default_rng(seed)
    sw = max(2, int(w / scale) + 2)
    sh = max(2, int(h / scale) + 2)
    grid = (rng.random((sh, sw)) * 255).astype(np.uint8)
    im = Image.fromarray(grid, "L").resize((w + 2, h + 2), Image.BICUBIC)
    a = np.asarray(im, np.float32)[:h, :w] / 255.0
    return lo + a * (hi - lo)

def canvas(w, h, col):
    return np.zeros((h, w, 3), np.float32) + np.array(col, np.float32)

def mix(dst, col, m):
    m = np.clip(m, 0, 1)[..., None]
    return dst * (1.0 - m) + np.array(col, np.float32) * m

def to_rgb(arr):
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB")


def to_img(arr, alpha=None):
    rgb = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    if alpha is not None:
        a = (np.clip(alpha, 0, 1) * 255).astype(np.uint8)
        rgb.putalpha(Image.fromarray(a, "L"))
    return rgb

def speckle(d, w, h, n, cols, rmin=0.6, rmax=2.2, amax=90):
    for _ in range(n):
        x = random.uniform(0, w); y = random.uniform(0, h)
        r = random.uniform(rmin, rmax)
        d.ellipse([x - r, y - r, x + r, y + r], fill=random.choice(cols) + (random.randint(amax // 3, amax),))

def panel(name, w, h, base, mottles=0.06, grain=0.5, seed=1, speck=400):
    random.seed(seed); np.random.seed(seed)
    """A quiet painted surface: base colour, two octaves of mottle, faint speckle."""
    f1 = vfield(w, h, 96, seed)
    f2 = vfield(w, h, 22, seed + 11)
    arr = canvas(w, h, base)
    arr *= (1.0 + (f1 - 0.5) * mottles * 2.0 + (f2 - 0.5) * mottles)[..., None]
    im = to_rgb(arr).filter(ImageFilter.GaussianBlur(grain))
    d = ImageDraw.Draw(im, "RGBA")
    if speck:
        speckle(d, w, h, speck, [(255, 255, 255), (0, 0, 0)], 0.5, 1.6, 26)
    if name:
        save(im, name)
    return im

# ---------------------------------------------------------------- road ----
# Packed dirt carriageway. The ruts run along V so they follow the road
# length whatever width the ribbon has.
RW = 512
dust = canvas(RW, RW, (172, 138, 98))
dust = mix(dust, (198, 168, 128), vfield(RW, RW, 100, 3) * 0.50)
dust = mix(dust, (148, 112, 78), vfield(RW, RW, 38, 9) * 0.38)
dust *= (1.0 + (vfield(RW, RW, 12, 21) - 0.5) * 0.075)[..., None]
dust *= (1.0 + (vfield(RW, RW, 3, 41) - 0.5) * 0.045)[..., None]
xs = np.arange(RW, dtype=np.float32)[None, :]
rut = np.zeros((RW, RW), np.float32)
for cx in (110, 402):
    rut = np.maximum(rut, np.clip(1.0 - np.abs(xs - cx) / 34.0, 0, 1) ** 0.7)
rut *= 0.55 + 0.45 * vfield(RW, RW, 24, 31)
dust = mix(dust, (138, 104, 72), rut * 0.55)
road = to_rgb(dust).filter(ImageFilter.GaussianBlur(1.1))
rd = ImageDraw.Draw(road, "RGBA")
# small stones, all close in value
for _ in range(560):
    x = random.uniform(0, RW); y = random.uniform(0, RW)
    r = random.uniform(1.0, 2.6)
    c = random.choice([(212, 194, 164), (156, 128, 94), (222, 206, 178)])
    rd.ellipse([x - r, y - r * 0.8, x + r, y + r * 0.8], fill=c + (random.randint(30, 72),))
save(road.filter(ImageFilter.GaussianBlur(0.5)), "road_dirt.png")

# -------------------------------------------------------------- gravel ----
GW = 512
gravel = Image.new("RGB", (GW, GW), (150, 138, 120))
gdw = ImageDraw.Draw(gravel, "RGBA")
for _ in range(2600):
    x = random.uniform(0, GW); y = random.uniform(0, GW)
    r = random.uniform(2.0, 5.0)
    c = random.choice([(170, 158, 138), (154, 142, 124), (184, 172, 152), (142, 130, 114), (164, 150, 128)])
    gdw.ellipse([x - r, y - r * 0.85, x + r, y + r * 0.85], fill=c + (255,))
    gdw.arc([x - r, y - r * 0.85, x + r, y + r * 0.85], 190, 330, fill=(206, 196, 176, 110), width=2)
gravel = gravel.filter(ImageFilter.GaussianBlur(0.5))
gravel = macro(gravel, 0.05, 40)
save(gravel, "gravel.png")

# --------------------------------------------------------- cement floor ----
cf = panel(None, 512, 512, (198, 194, 184), 0.055, 0.6, 5, 900)
cfd = ImageDraw.Draw(cf, "RGBA")
for k in range(2):
    x0 = random.uniform(0, 512); y0 = random.uniform(0, 512)
    pts = [(x0, y0)]
    for step in range(9):
        x0 += random.uniform(24, 52); y0 += random.uniform(-26, 26)
        pts.append((x0, y0))
    cfd.line(pts, fill=(168, 164, 154, 90), width=2, joint="curve")
save(cf.filter(ImageFilter.GaussianBlur(0.4)), "cement_floor.png")

# ------------------------------------------------------ school plaster ----
panel("school_plaster.png", 512, 512, (242, 234, 216), 0.05, 0.7, 13, 500)

# --------------------------------------------------------------- roofs ----
save(shingles((186, 106, 74), (224, 156, 116), (140, 72, 50), (116, 58, 40)), "roof_terracotta.png")
save(shingles((118, 140, 168), (166, 186, 208), (88, 106, 132), (68, 84, 106)), "roof_weathered_blue.png")

# ---------------------------------------------------------- blackboard ----
bb = canvas(512, 512, (44, 60, 54))
bb = mix(bb, (62, 82, 72), vfield(512, 512, 120, 17) * 0.8)
bb = mix(bb, (34, 46, 42), vfield(512, 512, 40, 23) * 0.6)
bb *= (1.0 + (vfield(512, 512, 6, 29) - 0.5) * 0.08)[..., None]
bimg = to_rgb(bb).filter(ImageFilter.GaussianBlur(0.6))
bdw = ImageDraw.Draw(bimg, "RGBA")
# erased chalk haze: broad, very low contrast strokes
for _ in range(26):
    x0 = random.uniform(0, 512); y0 = random.uniform(0, 512)
    a = random.uniform(-0.5, 0.5)
    ln = random.uniform(60, 220)
    bdw.line([(x0, y0), (x0 + math.cos(a) * ln, y0 + math.sin(a) * ln)],
             fill=random.choice([(226, 232, 222), (206, 214, 204)]) + (random.randint(6, 13),), width=random.randint(6, 16))
speckle(bdw, 512, 512, 500, [(232, 236, 228)], 0.6, 1.5, 34)
save(bimg.filter(ImageFilter.GaussianBlur(2.4)), "blackboard.png")

# ------------------------------------------------------------ wood desk ----
def wood(name, base, light, dark, planks=0, seed=1, size=512):
    random.seed(seed); np.random.seed(seed)
    arr = canvas(size, size, base)
    arr *= (1.0 + (vfield(size, size, 60, seed) - 0.5) * 0.10)[..., None]
    im = to_rgb(arr)
    d = ImageDraw.Draw(im, "RGBA")
    if planks:
        for i in range(planks + 1):
            y = i * size / planks
            d.line([(0, y), (size, y)], fill=dark + (150,), width=3)
            d.line([(0, y + 3), (size, y + 3)], fill=light + (60,), width=2)
    for _ in range(64 if not planks else 88):
        y = random.uniform(0, size)
        amp = random.uniform(0.4, 1.6)
        pts = [(x, y + math.sin(x * random.uniform(0.006, 0.02) + random.uniform(0, 6)) * amp) for x in range(0, size + 1, 24)]
        d.line(pts, fill=random.choice([dark, light]) + (random.randint(16, 34),), width=1)
    for _ in range(6 if not planks else 9):
        kx = random.uniform(0, size); ky = random.uniform(0, size); kr = random.uniform(3, 8)
        d.ellipse([kx - kr, ky - kr * 0.6, kx + kr, ky + kr * 0.6], outline=dark + (70,), width=2)
        d.ellipse([kx - kr * 0.4, ky - kr * 0.28, kx + kr * 0.4, ky + kr * 0.28], fill=dark + (60,))
    im = im.filter(ImageFilter.GaussianBlur(0.5))
    im = macro(im, 0.04, 90)
    save(im, name)
    return im

wood("wood_desk.png", (198, 158, 108), (226, 192, 146), (150, 112, 70), 0, 41)
wood("wood_floor.png", (160, 118, 76), (192, 150, 104), (112, 78, 48), 6, 43)

# --------------------------------------------------------------- batik ----
def batik(name, base, ink, accent, seed):
    random.seed(seed); np.random.seed(seed)
    w = h = 256
    im = Image.new("RGB", (w, h), base)
    im = macro(im, 0.03, 64)
    d = ImageDraw.Draw(im, "RGBA")
    step = 32
    for j in range(-9, 18):
        for i in range(-9, 18):
            cx = i * step + (j % 2) * (step // 2)
            cy = j * step
            d.arc([cx - 12, cy - 12, cx + 12, cy + 12], 25, 305, fill=ink + (74,), width=3)
            d.ellipse([cx + 6, cy + 6, cx + 11, cy + 11], fill=accent + (88,))
            if (i + j) % 3 == 0:
                d.line([(cx - 4, cy - 15), (cx - 4, cy + 15)], fill=ink + (34,), width=2)
    for gy in range(0, h, 16):
        for gx in range(0, w, 16):
            d.point((gx + 8, gy + 8), fill=accent + (46,))
    for _ in range(300):
        x = random.uniform(0, w); y = random.uniform(0, h)
        d.line([(x, y), (x + random.uniform(-6, 6), y + random.uniform(-6, 6))], fill=ink + (18,), width=1)
    save(im.filter(ImageFilter.GaussianBlur(0.35)), name)
    return im

batik("batik_teal.png", (46, 104, 104), (16, 48, 48), (232, 218, 176), 1)
batik("batik_terracotta.png", (168, 92, 64), (92, 44, 32), (238, 206, 160), 2)
batik("batik_lilac.png", (150, 124, 168), (78, 56, 96), (238, 228, 240), 3)

# ------------------------------------------------------------- fabrics ----
def weave(name, base, line, cross, seed, size=256, sheen=0.0):
    random.seed(seed); np.random.seed(seed)
    im = Image.new("RGB", (size, size), base)
    im = macro(im, 0.02, 48)
    d = ImageDraw.Draw(im, "RGBA")
    for y in range(0, size, 4):
        d.line([(0, y), (size, y)], fill=line + (16,), width=1)
    for x in range(0, size, 4):
        d.line([(x, 0), (x, size)], fill=cross + (11,), width=1)
    if sheen:
        for k in range(4):
            y = random.uniform(0, size)
            d.line([(0, y), (size, y + random.uniform(-10, 10))], fill=(255, 255, 255, int(6 * sheen)), width=random.randint(60, 110))
    im = im.filter(ImageFilter.GaussianBlur(0.45))
    save(im, name)
    return im

weave("uniform_white.png", (246, 244, 238), (214, 210, 200), (226, 222, 212), 7, 256, 0.6)
weave("fabric_navy.png", (42, 56, 92), (24, 34, 62), (56, 72, 112), 8, 256, 0.5)
weave("hijab_fabric.png", (226, 214, 226), (196, 182, 200), (206, 190, 208), 9, 256, 1.0)

# ------------------------------------------------------------ circuit ----
def pcb(name, w, seed, traces_only=False):
    random.seed(seed); np.random.seed(seed)
    rng = np.random.default_rng(seed)
    board = canvas(w, w, (26, 86, 62))
    board = mix(board, (36, 104, 74), vfield(w, w, 64, seed) * 0.7)
    board *= (1.0 + (vfield(w, w, 5, seed + 1) - 0.5) * 0.07)[..., None]
    im = to_rgb(board)
    d = ImageDraw.Draw(im, "RGBA")
    step = w // 16
    for _ in range(90):
        gx = int(rng.integers(0, 16)) * step + 4
        gy = int(rng.integers(0, 16)) * step + 4
        pts = [(gx, gy)]
        for _s in range(int(rng.integers(2, 5))):
            if rng.random() < 0.5:
                gx += int(rng.choice([-1, 1])) * step * int(rng.integers(1, 3))
            else:
                gy += int(rng.choice([-1, 1])) * step * int(rng.integers(1, 3))
            pts.append((gx, gy))
        d.line(pts, fill=(196, 156, 96, 150), width=3, joint="curve")
        d.ellipse([pts[-1][0] - 4, pts[-1][1] - 4, pts[-1][0] + 4, pts[-1][1] + 4], fill=(226, 190, 128, 190))
    if not traces_only:
        for _ in range(14):
            x = random.uniform(0, w); y = random.uniform(0, w)
            bw = random.uniform(18, 60); bh = random.uniform(14, 44)
            d.rounded_rectangle([x, y, x + bw, y + bh], radius=3, fill=(22, 26, 30, 235), outline=(58, 62, 66, 255), width=2)
        # white silkscreen, no text
        for _ in range(16):
            x = random.uniform(0, w); y = random.uniform(0, w)
            d.rectangle([x, y, x + random.uniform(10, 40), y + 2], fill=(226, 230, 224, 120))
    im = im.filter(ImageFilter.GaussianBlur(0.4))
    return im

save(pcb("pcb_green.png", 256, 5), "pcb_green.png")

tr = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
trd = ImageDraw.Draw(tr, "RGBA")
trng = np.random.default_rng(31)
for _ in range(120):
    gx = int(trng.integers(0, 16)) * 16 + 8
    gy = int(trng.integers(0, 16)) * 16 + 8
    pts = [(gx, gy)]
    for _s in range(int(trng.integers(1, 4))):
        if trng.random() < 0.5:
            gx += int(trng.choice([-1, 1])) * 16 * int(trng.integers(1, 3))
        else:
            gy += int(trng.choice([-1, 1])) * 16 * int(trng.integers(1, 3))
        pts.append((gx, gy))
    trd.line(pts, fill=(212, 172, 108, 210), width=3, joint="curve")
    trd.ellipse([pts[-1][0] - 4, pts[-1][1] - 4, pts[-1][0] + 4, pts[-1][1] + 4], fill=(238, 206, 142, 235))
save(tr.filter(ImageFilter.GaussianBlur(0.4)), "circuit_traces.png")

# --------------------------------------------------------------- metal ----
def metal(name, base, light, dark, seed):
    random.seed(seed); np.random.seed(seed)
    arr = canvas(256, 256, base)
    arr *= (1.0 + (vfield(256, 256, 90, seed) - 0.5) * 0.05)[..., None]
    for _ in range(700):
        y = random.uniform(0, 256)
        arr[max(0, int(y)):int(y) + 1, :] *= random.uniform(0.985, 1.015)
    im = to_rgb(arr)
    d = ImageDraw.Draw(im, "RGBA")
    for _ in range(110):
        y = random.uniform(0, 256)
        d.line([(0, y), (256, y + random.uniform(-0.6, 0.6))], fill=random.choice([light, dark]) + (random.randint(10, 22),), width=1)
    save(im.filter(ImageFilter.GaussianBlur(0.35)), name)

metal("metal_brushed.png", (184, 188, 192), (222, 226, 230), (140, 146, 152), 11)

# HDD platter: concentric sheen for the exploded drive
pl = canvas(256, 256, (196, 202, 210))
yy, xx = np.mgrid[0:256, 0:256].astype(np.float32)
cx = cy = 128.0
rad = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / 128.0
ang = np.arctan2(yy - cy, xx - cx)
sheen = 0.5 + 0.5 * np.sin(ang * 1.0 + 0.6)
rings = 0.5 + 0.5 * np.sin(rad * 46.0)
pl = mix(pl, (228, 232, 238), sheen * 0.45)
pl = mix(pl, (168, 176, 188), rings * 0.10)
pl = mix(pl, (150, 158, 170), np.clip((rad - 0.94) / 0.06, 0, 1) * 0.7)
pl = mix(pl, (118, 126, 140), np.clip((0.06 - rad) / 0.06, 0, 1) * 0.9)
plalpha = np.clip((0.99 - rad) / 0.02, 0, 1)
save(to_img(pl, plalpha).filter(ImageFilter.GaussianBlur(0.4)), "platter_sheen.png")

# Chip body: near-black rectangle with a soft bevel and a blank label zone
ch = canvas(256, 256, (34, 36, 40))
edge = np.minimum.reduce([xx, yy, 255 - xx, 255 - yy])
ch = mix(ch, (92, 96, 104), np.clip((edge - 2) / 6.0, 0, 1) * 0.55)
ch = mix(ch, (24, 26, 30), np.clip((10 - edge) / 10.0, 0, 1) * 0.8)
ch *= (1.0 + (vfield(256, 256, 30, 13) - 0.5) * 0.05)[..., None]
chimg = to_rgb(ch)
chd = ImageDraw.Draw(chimg, "RGBA")
chd.rounded_rectangle([70, 84, 186, 172], radius=4, fill=(46, 48, 54, 235), outline=(74, 78, 86, 200), width=2)
for i in range(8):
    x = 24 + i * 26
    chd.rectangle([x, 12, x + 14, 24], fill=(150, 152, 158, 235))
    chd.rectangle([x, 232, x + 14, 244], fill=(150, 152, 158, 235))
save(chimg.filter(ImageFilter.GaussianBlur(0.4)), "chip_black.png")

# --------------------------------------------------- mold and patina ----
def mold(name, col, seed, n=34):
    random.seed(seed); np.random.seed(seed)
    im = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im, "RGBA")
    rng = np.random.default_rng(seed)
    for _ in range(n):
        x = random.uniform(0, 256); y = random.uniform(0, 256)
        r = random.uniform(9, 30)
        a = random.randint(40, 96)
        for _s in range(9):
            ox = x + random.gauss(0, r * 0.4); oy = y + random.gauss(0, r * 0.4)
            rr = random.uniform(r * 0.12, r * 0.34)
            d.ellipse([ox - rr, oy - rr, ox + rr, oy + rr], fill=col + (a,))
    for _ in range(240):
        x = random.uniform(0, 256); y = random.uniform(0, 256)
        rr = random.uniform(0.6, 1.8)
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=col + (120,))
    save(im.filter(ImageFilter.GaussianBlur(2.6)), name)

mold("mold_gray.png", (186, 186, 178), 17)
mold("mold_green.png", (150, 168, 140), 19, 40)

pat = canvas(256, 256, (172, 158, 140))
pat = mix(pat, (176, 168, 150), vfield(256, 256, 50, 23) * 0.6)
pat = mix(pat, (150, 168, 156), vfield(256, 256, 18, 27) * 0.55)
pat = mix(pat, (196, 182, 160), vfield(256, 256, 7, 29) * 0.35)
save(to_rgb(pat).filter(ImageFilter.GaussianBlur(0.6)), "rust_patina.png")

# ----------------------------------------------------- paper and print ----
# Newspaper front page: masthead bar, three columns of grey lines, one photo.
np_img = Image.new("RGB", (512, 512), (238, 232, 216))
np_img = macro(np_img, 0.03, 70)
nd = ImageDraw.Draw(np_img, "RGBA")
nd.rectangle([26, 18, 486, 54], fill=(58, 54, 50, 235))
nd.rectangle([26, 66, 486, 72], fill=(92, 88, 82, 200))
nd.rectangle([26, 78, 300, 84], fill=(120, 116, 110, 160))
nd.rounded_rectangle([26, 96, 232, 246], radius=4, fill=(186, 178, 160, 255), outline=(140, 134, 120, 220), width=2)
nd.polygon([(40, 232), (108, 150), (150, 200), (182, 162), (222, 232)], fill=(150, 168, 148, 235))
nd.ellipse([176, 112, 200, 136], fill=(238, 224, 176, 235))
col_x = [26, 186, 346]
for ci, cx0 in enumerate(col_x):
    y = 262 if ci == 0 else 96
    while y < 470:
        wdt = 150 if ci == 0 else 136
        if random.random() < 0.18:
            y += 12
            continue
        nd.rectangle([cx0, y, cx0 + wdt * random.uniform(0.7, 1.0), y + 4], fill=(96, 92, 88, random.randint(110, 190)))
        y += 10
    if ci == 0:
        for k in range(7):
            nd.rectangle([26, 250 + k * 0, 176, 254], fill=(96, 92, 88, 150))
nd.line([(178, 250), (178, 470)], fill=(150, 144, 132, 120), width=2)
save(np_img.filter(ImageFilter.GaussianBlur(0.4)), "newspaper_layout.png")

# Book cover: cloth field, spine band, blank title plate.
bk = Image.new("RGB", (256, 256), (176, 74, 62))
bk = macro(bk, 0.04, 40)
bkd = ImageDraw.Draw(bk, "RGBA")
bkd.rectangle([0, 0, 26, 256], fill=(132, 50, 42, 255))
bkd.rectangle([28, 0, 30, 256], fill=(210, 176, 138, 255))
bkd.rectangle([30, 0, 34, 256], fill=(166, 74, 62, 255))
bkd.rounded_rectangle([70, 74, 210, 132], radius=6, fill=(240, 230, 208, 200))
for _ in range(300):
    x = random.uniform(0, 256); y = random.uniform(0, 256)
    bkd.point((x, y), fill=(255, 255, 255, random.randint(8, 22)))
save(bk.filter(ImageFilter.GaussianBlur(0.4)), "book_cover.png")

# Notebook page: ruled, with a soft margin line and a punched edge.
pg = Image.new("RGB", (512, 512), (248, 246, 238))
pg = macro(pg, 0.02, 80)
pgd = ImageDraw.Draw(pg, "RGBA")
for y in range(64, 512, 26):
    pgd.line([(0, y), (512, y)], fill=(150, 180, 202, 200), width=2)
pgd.line([(58, 0), (58, 512)], fill=(222, 150, 142, 200), width=3)
for y in range(30, 512, 128):
    pgd.ellipse([22, y, 40, y + 18], fill=(232, 228, 218, 255), outline=(206, 202, 192, 200))
save(pg.filter(ImageFilter.GaussianBlur(0.3)), "notebook_page.png")

# Wall map: stepped paddy on the left, a city grid on the right, one road
# and one railway between them. No text, no readable labels.
wm = Image.new("RGB", (512, 512), (232, 238, 230))
wm = macro(wm, 0.02, 90)
wd = ImageDraw.Draw(wm, "RGBA")
wd.polygon([(36, 292), (148, 198), (300, 184), (430, 244), (476, 366), (382, 446), (196, 474), (62, 402)], fill=(198, 216, 182, 255))
for k in range(7):
    y0 = 296 + k * 23
    tone = (178, 206, 150, 255) if k % 2 == 0 else (202, 224, 174, 255)
    wd.polygon([(46 + k * 5, y0), (248 - k * 4, y0 - 16), (266 - k * 4, y0 + 8), (50 + k * 5, y0 + 26)], fill=tone)
    wd.line([(46 + k * 5, y0), (248 - k * 4, y0 - 16)], fill=(132, 166, 110, 210), width=2)
for k in range(6):
    x0 = 72 + k * 32
    wd.line([(x0, 300 - (x0 - 60) * 0.10), (x0 + 8, 432)], fill=(140, 172, 118, 150), width=2)
for i in range(6):
    x0 = 298 + i * 31
    wd.line([(x0, 42), (x0, 214)], fill=(212, 206, 192, 200), width=3)
for j in range(6):
    y0 = 44 + j * 31
    wd.line([(296, y0), (480, y0)], fill=(212, 206, 192, 200), width=3)
for i in range(5):
    for j in range(5):
        if (i * 7 + j * 3) % 4 == 0:
            wd.rectangle([301 + i * 31, 47 + j * 31, 301 + i * 31 + 25, 47 + j * 31 + 25], fill=(226, 220, 204, 255))
        if (i * 5 + j * 11) % 9 == 0:
            wd.rectangle([303 + i * 31, 49 + j * 31, 303 + i * 31 + 9, 49 + j * 31 + 9], fill=(196, 172, 150, 240))
wd.line([(26, 384), (198, 332), (330, 300), (500, 262)], fill=(246, 234, 206, 255), width=14)
wd.line([(26, 384), (198, 332), (330, 300), (500, 262)], fill=(176, 142, 100, 240), width=2)
for k in range(0, 512, 24):
    wd.line([(28 + k, 383 - k * 0.25 - 7), (50 + k, 378 - k * 0.25 - 7)], fill=(186, 156, 116, 190), width=4)
wd.line([(58, 250), (238, 240), (398, 210), (472, 158)], fill=(120, 132, 142, 240), width=5)
for k in range(0, 420, 26):
    wd.line([(58 + k, 250 - k * 0.1), (58 + k, 259 - k * 0.1)], fill=(120, 132, 142, 240), width=3)
for _ in range(24):
    x = random.uniform(110, 440); y = random.uniform(240, 420)
    r = random.uniform(3, 6)
    wd.ellipse([x - r, y - r, x + r, y + r], fill=(216, 138, 106, 210))
wd.line([(60, 60), (452, 60)], fill=(196, 190, 178, 150), width=2)
wd.line([(60, 452), (452, 452)], fill=(196, 190, 178, 150), width=2)
save(wm.filter(ImageFilter.GaussianBlur(0.35)), "wall_map.png")

# Poster: heading bar and five blank rule lines.
ps = Image.new("RGB", (512, 512), (246, 240, 226))
ps = macro(ps, 0.02, 80)
psd = ImageDraw.Draw(ps, "RGBA")
psd.rounded_rectangle([18, 18, 494, 494], radius=14, outline=(222, 196, 152, 255), width=6)
psd.rounded_rectangle([48, 58, 464, 128], radius=10, fill=(96, 148, 150, 255))
for i in range(5):
    y = 186 + i * 52
    psd.rounded_rectangle([64, y, 448, y + 12], radius=6, fill=(176, 168, 154, 255))
psd.ellipse([214, 400, 298, 484], fill=(226, 176, 96, 160))
save(ps.filter(ImageFilter.GaussianBlur(0.4)), "poster_rules.png")

# ---------------------------------------------------------- bin icons ----
def icon_flat(name, w, draw_fn):
    im = Image.new("RGBA", (w, w), (0, 0, 0, 0))
    d = ImageDraw.Draw(im, "RGBA")
    draw_fn(d, w)
    save(im, name)

def draw_hazard(d, w):
    c = w / 2.0
    d.polygon([(c, 12), (w - 8, w - 20), (8, w - 20)], fill=(250, 250, 246, 255))
    d.polygon([(c, 30), (w - 22, w - 32), (22, w - 32)], fill=(0, 0, 0, 0))
    d.rounded_rectangle([c - 6, 52, c + 6, w - 56], radius=6, fill=(250, 250, 246, 255))
    d.ellipse([c - 7, w - 48, c + 7, w - 34], fill=(250, 250, 246, 255))

def draw_recycle(d, w):
    c = w / 2.0
    for k in range(3):
        a0 = 90 + k * 120
        d.arc([14, 14, w - 14, w - 14], a0, a0 + 78, fill=(250, 250, 246, 255), width=16)
        ax = c + math.cos(math.radians(a0 + 78)) * (c - 14)
        ay = c + math.sin(math.radians(a0 + 78)) * (c - 14)
        d.polygon([(ax - 12, ay - 4), (ax + 12, ay - 4), (ax, ay + 18)], fill=(250, 250, 246, 255))

icon_flat("safety_icon_hazard.png", 128, draw_hazard)
icon_flat("safety_icon_recycle.png", 128, draw_recycle)

# -------------------------------------------------------- workshop bits ----
cv = Image.new("RGB", (256, 256), (44, 44, 46))
cv = macro(cv, 0.03, 30)
cvd = ImageDraw.Draw(cv, "RGBA")
for x in range(0, 256, 32):
    cvd.line([(x, 0), (x, 256)], fill=(66, 66, 68, 150), width=3)
for y in range(0, 256, 24):
    for x in range(0, 256, 32):
        cvd.line([(x, y), (x + 32, y)], fill=(34, 34, 36, 190), width=2)
        cvd.line([(x, y + 11), (x + 32, y + 11)], fill=(58, 58, 60, 120), width=1)
save(cv.filter(ImageFilter.GaussianBlur(0.3)), "conveyor_belt.png")

card = Image.new("RGB", (256, 256), (196, 160, 112))
card = macro(card, 0.05, 40)
cd = ImageDraw.Draw(card, "RGBA")
cd.rectangle([0, 0, 256, 26], fill=(190, 154, 108, 255))
cd.rectangle([0, 230, 256, 256], fill=(190, 154, 108, 255))
for y in range(3, 26, 6):
    cd.line([(0, y), (256, y)], fill=(154, 120, 80, 160), width=2)
    cd.line([(0, y + 2), (256, y + 2)], fill=(212, 182, 140, 150), width=1)
for y in range(233, 256, 6):
    cd.line([(0, y), (256, y)], fill=(154, 120, 80, 160), width=2)
    cd.line([(0, y + 2), (256, y + 2)], fill=(212, 182, 140, 150), width=1)
cd.rectangle([0, 26, 256, 30], fill=(168, 132, 92, 90))
cd.rectangle([0, 226, 256, 230], fill=(168, 132, 92, 90))
save(card.filter(ImageFilter.GaussianBlur(0.35)), "cardboard.png")

print("DONE textures")

# --------------------------------------------------------------- faces ----
# Same card as the prototype faces: 512 px, dark oval eyes, soft blush, small
# mouth, so the blink swap and the 1.08 m face card keep working. Only the
# expression changes.

FACE_EYE = (28, 22, 20, 255)
FACE_BLUSH = (247, 165, 154)

def face_eyes(d, eye_h=1.0, look=0.0, blink=0.0):
    for x in (146, 366):
        top = 190 + (1.0 - eye_h) * 54
        bot = 318 - (1.0 - eye_h) * 54 - blink * 96
        if bot <= top + 6:
            d.line([(x - 54, (top + bot) * 0.5), (x + 54, (top + bot) * 0.5)], fill=FACE_EYE, width=14)
            continue
        d.ellipse([x - 54, top, x + 54, bot], fill=FACE_EYE)
        hy = top + 16 + look * 10
        d.ellipse([x - 40, hy, x - 12, hy + 34], fill=(255, 255, 255, 240))
        d.ellipse([x + 20, bot - 48 + look * 10, x + 34, bot - 34 + look * 10], fill=(255, 255, 255, 170))

def face_brows(d, inner_y, outer_y, lift=0.0, thick=13):
    for side, x0 in ((-1, 92), (1, 310)):
        y0 = inner_y + lift
        d.line([(x0, outer_y), (x0 + 108, y0)], fill=(60, 40, 32, 210), width=thick)

def face_mouth(d, style):
    ink = (90, 40, 34, 255)
    if style == "big_smile":
        d.ellipse([222, 344, 290, 392], fill=ink)
        d.ellipse([236, 356, 276, 382], fill=(220, 110, 100, 255))
    elif style == "warm_smile":
        d.arc([218, 336, 294, 386], 25, 155, fill=ink, width=11)
        d.arc([232, 344, 280, 380], 30, 150, fill=(200, 96, 88, 220), width=6)
    elif style == "small_smile":
        d.arc([226, 340, 286, 378], 22, 158, fill=ink, width=9)
    elif style == "flat":
        d.line([(234, 362), (278, 362)], fill=ink, width=9)
    elif style == "frown":
        d.arc([228, 348, 284, 392], 200, 340, fill=ink, width=9)
    elif style == "wavy":
        pts = [(228, 366), (243, 358), (258, 366), (273, 358), (284, 364)]
        d.line(pts, fill=ink, width=8, joint="curve")
    elif style == "crooked":
        d.line([(230, 366), (256, 372), (284, 356)], fill=ink, width=9, joint="curve")
    elif style == "small_o":
        d.ellipse([242, 350, 272, 384], fill=ink)

def face_card(name, eyes=1.0, look=0.0, blush=92, brows=None, mouth="small_smile"):
    im = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(im, "RGBA")
    d.ellipse([52, 300, 158, 366], fill=FACE_BLUSH + (blush,))
    d.ellipse([354, 300, 460, 366], fill=FACE_BLUSH + (blush,))
    if brows:
        face_brows(d, *brows)
    face_eyes(d, eyes, look)
    d.ellipse([232, 296, 280, 338], fill=(232, 112, 74, 255))
    d.ellipse([242, 306, 262, 320], fill=(255, 160, 120, 160))
    face_mouth(d, mouth)
    save(im, name)

face_card("face_indah_neutral.png")
face_card("face_indah_happy.png", eyes=0.94, blush=118, mouth="big_smile")
face_card("face_indah_worried.png", eyes=0.86, blush=84,
          brows=(208, 236, -6), mouth="wavy")
face_card("face_indah_sad.png", eyes=0.90, look=0.35, blush=78,
          brows=(206, 238, -10), mouth="frown")
face_card("face_indah_determined.png", eyes=0.64, blush=58,
          brows=(232, 250, 6, 15), mouth="flat")
face_card("face_adult_kind.png", eyes=0.78, blush=104,
          brows=(240, 252, 0, 10), mouth="warm_smile")
face_card("face_adult_strict.png", eyes=0.58, blush=44,
          brows=(246, 258, 10, 14), mouth="flat")
face_card("face_teen_smug.png", eyes=0.66, blush=88,
          brows=(236, 250, 0, 12), mouth="crooked")
face_card("face_teen_sorry.png", eyes=0.96, look=0.15, blush=124,
          brows=(204, 234, -8), mouth="small_o")
face_card("face_student_neutral.png", eyes=1.0, blush=96, mouth="small_smile")

# --------------------------------------------------------------- icons ----
# 128 px UI tokens: line pictogram over a cream field with a soft outline.

ICON_INK = (68, 56, 46)
ICON_SOFT = (196, 184, 166)
ICON_ACCENT = (222, 156, 92)
ICON_TEAL = (98, 148, 148)

def icon(name, fn):
    w = 128
    im = Image.new("RGBA", (w, w), (0, 0, 0, 0))
    field = Image.new("RGBA", (w, w), (247, 239, 223, 255))
    fd = ImageDraw.Draw(field, "RGBA")
    yy2, xx2 = np.mgrid[0:w, 0:w].astype(np.float32)
    rr = np.sqrt((xx2 - w / 2) ** 2 + (yy2 - w / 2) ** 2) / (w * 0.62)
    shade = np.clip(1.0 - rr, 0, 1) * 0.06
    arr = np.asarray(field).astype(np.float32)
    arr[..., :3] *= (1.0 + shade)[..., None]
    field = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
    fd = ImageDraw.Draw(field, "RGBA")
    fd.rounded_rectangle([6, 6, w - 6, w - 6], radius=22, outline=ICON_SOFT + (255,), width=4)
    mask = Image.new("L", (w, w), 0)
    ImageDraw.Draw(mask).rounded_rectangle([5, 5, w - 5, w - 5], radius=23, fill=255)
    body = Image.new("RGBA", (w, w), (0, 0, 0, 0))
    fn(ImageDraw.Draw(body, "RGBA"), w)
    field.alpha_composite(body)
    out = Image.new("RGBA", (w, w), (0, 0, 0, 0))
    out.paste(field, (0, 0), mask)
    save(out.filter(ImageFilter.GaussianBlur(0.35)), name)

def i_book(d, w):
    d.rounded_rectangle([26, 26, 102, 102], radius=6, fill=(150, 92, 74, 255), outline=ICON_INK + (255,), width=3)
    d.line([(44, 26), (44, 102)], fill=(238, 224, 200, 255), width=4)
    d.rounded_rectangle([52, 46, 92, 54], radius=3, fill=(238, 224, 200, 255))
    d.rounded_rectangle([52, 64, 84, 70], radius=3, fill=(220, 204, 180, 230))

def i_pencil_case(d, w):
    d.line([(46, 18), (52, 46)], fill=ICON_ACCENT + (255,), width=9)
    d.line([(72, 14), (74, 46)], fill=(150, 92, 74, 255), width=9)
    d.rounded_rectangle([20, 44, 108, 106], radius=14, fill=(196, 168, 200, 255), outline=ICON_INK + (255,), width=3)
    d.line([(24, 62), (104, 62)], fill=ICON_INK + (200,), width=3)
    d.ellipse([56, 54, 72, 70], fill=(238, 224, 200, 255), outline=ICON_INK + (200,), width=2)

def i_bottle(d, w):
    d.rounded_rectangle([46, 26, 82, 106], radius=16, fill=(126, 176, 196, 255), outline=ICON_INK + (255,), width=3)
    d.rounded_rectangle([54, 14, 74, 32], radius=5, fill=(232, 226, 210, 255), outline=ICON_INK + (255,), width=3)
    d.rectangle([46, 58, 82, 76], fill=(238, 236, 228, 230))

def i_bag(d, w):
    d.rounded_rectangle([30, 38, 98, 108], radius=14, fill=(108, 138, 168, 255), outline=ICON_INK + (255,), width=3)
    d.rounded_rectangle([44, 58, 84, 92], radius=8, fill=(146, 178, 204, 255), outline=ICON_INK + (200,), width=2)
    d.arc([46, 16, 82, 54], 200, 340, fill=ICON_INK + (255,), width=6)

def i_laptop_old(d, w):
    d.rounded_rectangle([26, 32, 102, 88], radius=6, fill=(150, 148, 144, 255), outline=ICON_INK + (255,), width=3)
    d.rounded_rectangle([34, 40, 94, 80], radius=3, fill=(96, 110, 112, 255))
    d.rounded_rectangle([16, 88, 112, 104], radius=5, fill=(178, 176, 170, 255), outline=ICON_INK + (255,), width=3)

def i_laptop_good(d, w):
    d.rounded_rectangle([28, 30, 100, 84], radius=4, fill=(226, 222, 212, 255), outline=ICON_INK + (255,), width=3)
    d.rounded_rectangle([36, 38, 92, 76], radius=2, fill=(156, 198, 196, 255))
    d.line([(40, 68), (56, 54), (70, 62), (88, 44)], fill=(240, 248, 240, 235), width=4)
    d.rounded_rectangle([18, 86, 110, 98], radius=4, fill=(214, 210, 202, 255), outline=ICON_INK + (255,), width=3)

def i_evidence(d, w):
    d.rounded_rectangle([26, 22, 88, 104], radius=5, fill=(246, 242, 232, 255), outline=ICON_INK + (255,), width=3)
    for k in range(4):
        d.line([(36, 40 + k * 14), (78, 40 + k * 14)], fill=(178, 170, 156, 255), width=3)
    d.ellipse([66, 62, 108, 104], fill=(196, 224, 222, 200), outline=ICON_TEAL + (255,), width=5)
    d.line([(98, 96), (112, 110)], fill=ICON_TEAL + (255,), width=8)

def i_wire(d, w):
    for k in range(3):
        d.arc([22 + k * 6, 34 + k * 8, 106 - k * 6, 104 - k * 8], 20, 340, fill=(206, 140, 92, 255), width=8)
    d.line([(100, 46), (114, 34)], fill=(206, 140, 92, 255), width=8)
    d.line([(26, 96), (14, 108)], fill=(206, 140, 92, 255), width=8)

def i_fan(d, w):
    d.ellipse([18, 18, 110, 110], outline=ICON_INK + (255,), width=4)
    for k in range(3):
        a = -math.pi / 2 + k * math.tau / 3
        cx = 64 + math.cos(a) * 22; cy = 64 + math.sin(a) * 22
        d.ellipse([cx - 16, cy - 16, cx + 16, cy + 16], fill=(158, 190, 200, 235))
    d.ellipse([54, 54, 74, 74], fill=ICON_INK + (255,))

def i_chip(d, w):
    d.rounded_rectangle([36, 36, 92, 92], radius=6, fill=(58, 60, 64, 255), outline=ICON_INK + (255,), width=3)
    for k in range(4):
        y = 46 + k * 12
        d.line([(22, y), (36, y)], fill=(176, 172, 162, 255), width=5)
        d.line([(92, y), (106, y)], fill=(176, 172, 162, 255), width=5)
    d.rounded_rectangle([48, 50, 80, 66], radius=3, fill=(96, 98, 104, 255))

def i_battery(d, w):
    d.rounded_rectangle([36, 26, 92, 108], radius=10, fill=(120, 132, 96, 255), outline=ICON_INK + (255,), width=3)
    d.rounded_rectangle([56, 14, 72, 28], radius=4, fill=(176, 176, 168, 255), outline=ICON_INK + (255,), width=3)
    d.line([(64, 46), (64, 88)], fill=(238, 236, 224, 255), width=7)
    d.line([(46, 66), (82, 66)], fill=(238, 236, 224, 255), width=7)

def i_fungus(d, w):
    d.ellipse([40, 44, 88, 92], fill=(178, 190, 174, 200), outline=(112, 128, 108, 255), width=3)
    for k in range(7):
        a = k * math.tau / 7 + 0.3
        x = 64 + math.cos(a) * 34; y = 64 + math.sin(a) * 34
        d.ellipse([x - 5, y - 5, x + 5, y + 5], fill=(140, 156, 132, 235))
    d.line([(64, 96), (64, 112)], fill=(196, 186, 168, 255), width=6)

def i_board(d, w):
    d.rounded_rectangle([20, 30, 108, 98], radius=5, fill=(56, 118, 84, 255), outline=ICON_INK + (255,), width=3)
    d.line([(30, 84), (54, 84), (54, 62), (78, 62), (78, 46), (100, 46)], fill=(214, 178, 116, 255), width=4)
    d.rounded_rectangle([40, 42, 62, 56], radius=2, fill=(34, 38, 42, 255))
    d.rounded_rectangle([82, 70, 100, 88], radius=2, fill=(34, 38, 42, 255))

def i_casing(d, w):
    d.rounded_rectangle([22, 34, 106, 96], radius=8, outline=ICON_INK + (255,), width=4)
    d.rounded_rectangle([32, 44, 96, 86], radius=3, fill=(196, 206, 208, 120), outline=(150, 158, 158, 220), width=2)
    for x in (40, 52, 64, 76, 88):
        d.rectangle([x, 96, x + 6, 104], fill=(196, 186, 168, 255))

def i_newspaper(d, w):
    d.rounded_rectangle([16, 34, 112, 100], radius=4, fill=(244, 238, 224, 255), outline=ICON_INK + (255,), width=3)
    d.rectangle([26, 42, 92, 50], fill=(88, 84, 78, 255))
    for c in range(2):
        x0 = 26 + c * 40
        for k in range(4):
            d.line([(x0, 58 + k * 9), (x0 + 32, 58 + k * 9)], fill=(180, 172, 158, 255), width=3)

def i_booklet(d, w):
    d.rounded_rectangle([28, 20, 96, 108], radius=5, fill=(150, 92, 74, 255), outline=ICON_INK + (255,), width=3)
    d.rounded_rectangle([36, 28, 96, 100], radius=4, fill=(240, 232, 214, 255))
    d.line([(36, 28), (36, 100)], fill=(150, 92, 74, 255), width=6)
    for k in range(3):
        d.line([(48, 44 + k * 16), (84, 44 + k * 16)], fill=(180, 170, 154, 255), width=3)

def i_notebook(d, w):
    d.rounded_rectangle([30, 22, 100, 106], radius=5, fill=(126, 160, 196, 255), outline=ICON_INK + (255,), width=3)
    d.rounded_rectangle([42, 32, 100, 96], radius=3, fill=(246, 244, 238, 255))
    for k in range(4):
        d.ellipse([28, 36 + k * 16, 42, 48 + k * 16], outline=(176, 168, 152, 255), width=3)

def i_phone(d, w):
    d.rounded_rectangle([42, 14, 86, 114], radius=10, fill=(58, 62, 68, 255), outline=ICON_INK + (255,), width=3)
    d.rounded_rectangle([48, 24, 80, 96], radius=3, fill=(150, 190, 200, 255))
    d.ellipse([60, 100, 68, 108], fill=(200, 196, 186, 255))

def i_glove(d, w):
    pal = (240, 236, 226, 255)
    out = (86, 68, 54, 255)
    d.ellipse([34, 58, 100, 108], fill=pal, outline=out, width=3)
    d.rounded_rectangle([48, 8, 66, 84], radius=9, fill=pal, outline=out, width=3)
    d.ellipse([22, 58, 54, 88], fill=pal, outline=out, width=3)
    d.rounded_rectangle([34, 88, 98, 112], radius=7, fill=(216, 208, 194, 255), outline=out, width=3)

icon("icon_book.png", i_book)
icon("icon_pencil_case.png", i_pencil_case)
icon("icon_bottle.png", i_bottle)
icon("icon_bag.png", i_bag)
icon("icon_laptop_old.png", i_laptop_old)
icon("icon_laptop_good.png", i_laptop_good)
icon("icon_evidence.png", i_evidence)
icon("icon_copper_wire.png", i_wire)
icon("icon_fan.png", i_fan)
icon("icon_chip.png", i_chip)
icon("icon_battery.png", i_battery)
icon("icon_fungus.png", i_fungus)
icon("icon_board.png", i_board)
icon("icon_casing.png", i_casing)
icon("icon_newspaper.png", i_newspaper)
icon("icon_booklet.png", i_booklet)
icon("icon_notebook.png", i_notebook)
icon("icon_phone.png", i_phone)
icon("icon_glove.png", i_glove)

print("DONE faces and icons")

# --------------------------------------------------------------- audio ----
# Every cue below is synthesized; nothing is downloaded. Loops are built
# seamless and get loop_mode = LOOP_FORWARD at play time, exactly as
# world.gd already does.

def n_of(dur):
    return int(round(dur * SR))

def tt(dur):
    return np.arange(n_of(dur)) / SR

def band(dur, lo, hi, seed=0, order=2):
    """Band-limited noise: flat between lo and hi, silent outside."""
    n = n_of(dur)
    rng = np.random.default_rng(seed)
    x = rng.normal(0, 1, n)
    f = np.fft.rfftfreq(n, 1.0 / SR)
    lo = max(lo, 2.0); hi = max(hi, lo * 1.3)
    lp = 1.0 / (1.0 + (f / hi) ** (2 * order))
    hp = (f / lo) ** (2 * order) / (1.0 + (f / lo) ** (2 * order))
    y = np.fft.irfft(np.fft.rfft(x) * lp * hp, n)
    return y / (np.max(np.abs(y)) + 1e-9)

def fade(x, a=0.02, b=0.02):
    n = len(x); na = max(1, int(a * SR)); nb = max(1, int(b * SR))
    if na + nb < n:
        x[:na] *= np.linspace(0.0, 1.0, na)
        x[-nb:] *= np.linspace(1.0, 0.0, nb)
    return x

def seamless(x, ms=60.0):
    """Crossfade the tail over the head so LOOP_FORWARD has no audible seam."""
    k = int(ms / 1000.0 * SR)
    if k * 2 >= len(x):
        return x
    w = np.linspace(0.0, 1.0, k)
    head = x[:k] * w + x[-k:] * (1.0 - w)
    out = x[:-k].copy()
    out[:k] = head
    return out

def kalimba(freq, dur, amp=0.3):
    t = tt(dur)
    s = (np.sin(2 * np.pi * freq * t)
         + 0.32 * np.sin(2 * np.pi * freq * 3.0 * t) * np.exp(-6 * t)
         + 0.10 * np.sin(2 * np.pi * freq * 5.2 * t) * np.exp(-9 * t))
    return s * amp * np.exp(-3.4 * t) * (1 - np.exp(-500 * t))

def glockenspiel(freq, dur, amp=0.22):
    t = tt(dur)
    s = (np.sin(2 * np.pi * freq * t)
         + 0.38 * np.sin(2 * np.pi * freq * 2.76 * t) * np.exp(-9 * t)
         + 0.16 * np.sin(2 * np.pi * freq * 5.4 * t) * np.exp(-14 * t))
    return s * amp * np.exp(-7.0 * t) * (1 - np.exp(-900 * t))

def uke(freq, dur, amp=0.2):
    t = tt(dur)
    s = np.zeros(len(t))
    for k in range(1, 6):
        s += np.sin(2 * np.pi * freq * k * t) / (k ** 1.7) * np.exp(-5.0 * (1 + 0.4 * k) * t)
    return s * amp * (1 - np.exp(-600 * t))

def felt_piano(freq, dur, amp=0.24):
    t = tt(dur)
    s = (np.sin(2 * np.pi * freq * t)
         + 0.20 * np.sin(2 * np.pi * freq * 2 * t) + 0.07 * np.sin(2 * np.pi * freq * 3 * t))
    return s * amp * (1 - np.exp(-26 * t)) * np.exp(-1.15 * t)

def strings(freq, dur, amp=0.1, detune=0.005):
    t = tt(dur)
    s = np.zeros(len(t))
    for d in (-detune, 0.0, detune):
        s += np.sin(2 * np.pi * freq * (1.0 + d) * t)
    s += 0.28 * np.sin(2 * np.pi * freq * 2 * t) + 0.10 * np.sin(2 * np.pi * freq * 3 * t)
    env = (1 - np.exp(-1.4 * t)) * (1 - np.exp(-0.55 * (dur - t)))
    return s * amp * env / 3.2

def bell_partials(freq, dur, amp=0.3, tilt=1.0):
    t = tt(dur)
    parts = [(1.0, 1.0, 1.1), (2.0, 0.5, 1.8), (2.76, 0.34, 2.4), (4.07, 0.18, 3.2), (5.43, 0.10, 4.0)]
    s = np.zeros(len(t))
    for mul, w, dk in parts:
        s += w * np.sin(2 * np.pi * freq * mul * t) * np.exp(-dk * tilt * t)
    return s * amp * (1 - np.exp(-700 * t))

def tick(dur, freq, amp=0.4, decay=60.0):
    t = tt(dur)
    return np.sin(2 * np.pi * freq * t) * np.exp(-decay * t) * amp

def mixdown(specs):
    n = max(len(s[0]) for s in specs)
    buf = np.zeros(n)
    for sig, at in specs:
        add(buf, sig, at)
    return buf

def out_music(name, buf, gain=0.5):
    buf = seamless(buf) if gain > 0 else buf
    pk = np.max(np.abs(buf)) + 1e-9
    write_wav(name, fade(buf / pk * gain, 0.05, 0.05))

def out_loop(name, buf, gain=0.45, ms=80.0):
    buf = seamless(buf, ms)
    pk = np.max(np.abs(buf)) + 1e-9
    write_wav(name, buf / pk * gain)

def out_oneshot(name, buf, gain=0.6):
    pk = np.max(np.abs(buf)) + 1e-9
    write_wav(name, fade(buf / pk * gain, 0.004, 0.02))

# ---- music ---------------------------------------------------------------
def music_village():
    random.seed(201); np.random.seed(201)
    dur = 60.0; bpm = 88.0; beat = 60.0 / bpm
    buf = np.zeros(n_of(dur))
    prog = [[60, 64, 67], [55, 59, 62], [57, 60, 64], [53, 57, 60]]
    pent = [60, 62, 64, 67, 69, 72, 74]
    t0 = 0.0; bar = 0
    while t0 < dur - 0.01:
        chord = prog[bar % 4]
        for j, note in enumerate(chord):
            add(buf, strings(midi(note - 12), 4 * beat + 0.6, 0.075), t0 + j * 0.01)
            add(buf, kalimba(midi(note), 2.4, 0.15), t0 + j * 0.012)
        for k in range(8):
            if random.random() < 0.62:
                note = random.choice(pent)
                add(buf, kalimba(midi(note), 1.6, 0.17), t0 + k * beat * 0.5)
            if k % 4 == 3:
                add(buf, kalimba(midi(chord[0] + 12), 1.0, 0.09), t0 + k * beat * 0.5)
        t0 += 4 * beat; bar += 1
    out_music("music_village.wav", buf)

def music_school():
    random.seed(202); np.random.seed(202)
    dur = 55.0; bpm = 100.0; beat = 60.0 / bpm
    buf = np.zeros(n_of(dur))
    prog = [[62, 66, 69], [59, 62, 66], [55, 59, 62], [57, 61, 64]]
    mel = [74, 76, 78, 81, 83, 86]
    t0 = 0.0; bar = 0
    while t0 < dur - 0.01:
        chord = prog[bar % 4]
        for k in range(4):
            at = t0 + k * beat
            for j, note in enumerate(chord):
                add(buf, uke(midi(note + 12), 0.9, 0.075), at + j * 0.018)
        for k in range(8):
            if random.random() < 0.5:
                add(buf, glockenspiel(midi(random.choice(mel)), 1.1, 0.13), t0 + k * beat * 0.5)
        add(buf, uke(midi(chord[0] - 12), 1.8, 0.12), t0)
        t0 += 4 * beat; bar += 1
    out_music("music_school.wav", buf)

def music_worry():
    random.seed(203); np.random.seed(203)
    dur = 50.0; bpm = 72.0; beat = 60.0 / bpm
    buf = np.zeros(n_of(dur))
    prog = [[57, 60, 64], [50, 53, 57], [53, 57, 60], [52, 56, 59]]
    t0 = 0.0; bar = 0
    while t0 < dur - 0.01:
        chord = prog[bar % 4]
        add(buf, felt_piano(midi(chord[0] - 12), 3.4, 0.22), t0)
        for j, note in enumerate(chord):
            add(buf, felt_piano(midi(note), 2.8, 0.13), t0 + 0.8 + j * 0.55)
        if random.random() < 0.7:
            add(buf, felt_piano(midi(chord[2] + 12), 2.2, 0.10), t0 + 2 * beat)
        t0 += 4 * beat; bar += 1
    out_music("music_worry.wav", buf, 0.44)

def music_hope():
    random.seed(204); np.random.seed(204)
    dur = 55.0; bpm = 84.0; beat = 60.0 / bpm
    buf = np.zeros(n_of(dur))
    prog = [[60, 64, 67], [65, 69, 72], [57, 60, 64], [55, 59, 62]]
    t0 = 0.0; bar = 0
    while t0 < dur - 0.01:
        chord = prog[bar % 4]
        for j, note in enumerate(chord):
            add(buf, strings(midi(note - 12), 4 * beat + 1.2, 0.1), t0 + j * 0.02)
            add(buf, kalimba(midi(note + 12), 2.0, 0.1), t0 + j * 0.03)
        add(buf, glockenspiel(midi(chord[2] + 12), 1.4, 0.1), t0 + 2 * beat)
        t0 += 4 * beat; bar += 1
    out_music("music_hope.wav", buf)

def music_ending():
    random.seed(205); np.random.seed(205)
    dur = 65.0; bpm = 84.0; beat = 60.0 / bpm
    buf = np.zeros(n_of(dur))
    prog = [[60, 64, 67], [55, 59, 62], [57, 60, 64], [53, 57, 60]]
    pent = [60, 62, 64, 67, 69, 72, 74]
    t0 = 0.0; bar = 0
    while t0 < dur - 0.01:
        chord = prog[bar % 4]
        for j, note in enumerate(chord):
            add(buf, strings(midi(note - 12), 4 * beat + 0.9, 0.085), t0 + j * 0.01)
            add(buf, kalimba(midi(note), 2.2, 0.13), t0 + j * 0.014)
        for k in range(4):
            add(buf, uke(midi(chord[k % 3] + 12), 0.8, 0.05), t0 + k * beat)
        for k in range(8):
            if random.random() < 0.55:
                add(buf, glockenspiel(midi(random.choice(pent) + 12), 1.2, 0.09), t0 + k * beat * 0.5)
        t0 += 4 * beat; bar += 1
    out_music("music_ending.wav", buf)

music_village()
music_school()
music_worry()
music_hope()
music_ending()
print("DONE music")

# ---- ambience ------------------------------------------------------------
def amb_village_day():
    random.seed(301); np.random.seed(301)
    dur = 55.0; n = n_of(dur)
    buf = np.zeros(n)
    air = band(dur, 130, 900, seed=11) * 0.05
    env = 0.55 + 0.45 * np.sin(np.linspace(0, np.pi * 6, n) + 0.7) ** 2
    buf += air * env
    buf += band(dur, 40, 160, seed=12) * 0.03
    for _ in range(22):
        at = random.uniform(0, dur - 1.0)
        f0 = random.uniform(1500, 2600); f1 = f0 * random.uniform(1.15, 1.6)
        ln = random.uniform(0.06, 0.15)
        t = tt(ln); ph = 2 * np.pi * (f0 * t + (f1 - f0) / (2 * ln) * t ** 2)
        chirp = np.sin(ph) * np.exp(-9 * t) * (1 - np.exp(-180 * t)) * random.uniform(0.05, 0.1)
        add(buf, chirp, at)
        if random.random() < 0.45:
            add(buf, np.sin(ph * 1.32) * np.exp(-11 * t) * 0.05, at + ln * 0.8)
    for _ in range(2):
        at = random.uniform(4, dur - 8)
        ln = 6.0
        t = tt(ln)
        moto = band(ln, 80, 620, seed=random.randint(0, 99)) * np.sin(np.pi * t / ln) ** 2 * 0.06
        add(buf, moto, at)
    out_loop("amb_village_day.wav", buf, 0.5, 90.0)

def amb_school_yard():
    random.seed(302); np.random.seed(302)
    dur = 50.0; n = n_of(dur)
    buf = np.zeros(n)
    buf += band(dur, 110, 700, seed=21) * 0.045
    t = tt(dur)
    buf += band(dur, 380, 1500, seed=22) * (0.5 + 0.5 * np.sin(np.linspace(0, 40 * np.pi, n)) ** 2) * 0.035
    for _ in range(10):
        at = random.uniform(0, dur - 2)
        ln = random.uniform(0.7, 1.6)
        ch = band(ln, 500, 1600, seed=random.randint(0, 999))
        ch *= (0.5 + 0.5 * np.sin(2 * np.pi * random.uniform(3, 6) * tt(ln)))
        add(buf, ch * 0.05, at)
    for _ in range(5):
        at = random.uniform(1, dur - 2)
        add(buf, tick(0.3, random.uniform(110, 150), 0.10, 34.0), at)
    for _ in range(7):
        at = random.uniform(0, dur - 1)
        f0 = random.uniform(1700, 2900)
        ln = random.uniform(0.05, 0.12)
        tt2 = tt(ln)
        add(buf, np.sin(2 * np.pi * f0 * tt2 * (1 + tt2 * 8)) * np.exp(-10 * tt2) * 0.06, at)
    out_loop("amb_school_yard.wav", buf, 0.5, 90.0)

def amb_corridor():
    random.seed(303); np.random.seed(303)
    dur = 50.0; n = n_of(dur)
    buf = np.zeros(n)
    buf += band(dur, 60, 340, seed=31) * 0.05
    buf += band(dur, 240, 900, seed=32) * (0.55 + 0.45 * np.sin(np.linspace(0, 18 * np.pi, n)) ** 2) * 0.03
    for _ in range(9):
        at = random.uniform(0, dur - 3)
        ln = random.uniform(1.2, 3.0)
        talk = band(ln, 260, 780, seed=random.randint(0, 999))
        talk *= (0.5 + 0.5 * np.sin(2 * np.pi * random.uniform(2.0, 4.5) * tt(ln) + 1.0))
        add(buf, talk * 0.045, at)
    for _ in range(6):
        at = random.uniform(0, dur - 1)
        ln = 0.3
        s = band(ln, 300, 2200, seed=random.randint(0, 999)) * np.exp(-16 * tt(ln)) * 0.06
        add(buf, s, at)
        add(buf, tick(0.14, 120, 0.03, 40.0), at + 0.09)
    add(buf, tick(0.5, 320, 0.07, 12.0), dur * 0.52)
    out_loop("amb_corridor.wav", buf, 0.48, 90.0)

def amb_classroom():
    random.seed(304); np.random.seed(304)
    dur = 45.0; n = n_of(dur)
    buf = np.zeros(n)
    t = tt(dur)
    fan = (np.sin(2 * np.pi * 116 * t) * 0.03 + np.sin(2 * np.pi * 232 * t) * 0.018)
    fan *= 0.65 + 0.35 * np.sin(2 * np.pi * 19.0 * t)
    buf += fan
    buf += band(dur, 300, 1200, seed=41) * (0.5 + 0.5 * np.sin(2 * np.pi * 19.0 * t)) * 0.05
    buf += band(dur, 45, 260, seed=42) * 0.05
    for _ in range(5):
        at = random.uniform(0.5, dur - 1)
        add(buf, band(0.07, 1200, 4200, seed=random.randint(0, 999)) * np.exp(-40 * tt(0.07)) * 0.09, at)
    out_loop("amb_classroom.wav", buf, 0.44, 90.0)

def amb_shed():
    random.seed(305); np.random.seed(305)
    dur = 55.0; n = n_of(dur)
    t = tt(dur)
    buf = np.zeros(n)
    buf += band(dur, 45, 220, seed=51) * 0.055
    tn = band(6.5, 90, 520, seed=52) * np.sin(np.pi * tt(6.5) / 6.5) ** 2 * 0.05
    add(buf, tn, 26.0)
    for _ in range(70):
        at = random.uniform(0, dur - 0.4)
        f = random.uniform(3200, 6200)
        ln = 0.045
        s = np.sin(2 * np.pi * f * tt(ln)) * np.exp(-55 * tt(ln)) * 0.028
        s *= 0.5 + 0.5 * np.sin(2 * np.pi * 27 * tt(ln))
        add(buf, s, at)
    for at in (9.0, 34.0):
        ln = 0.9
        s = band(ln, 700, 3200, seed=random.randint(0, 999)) * np.exp(-5 * tt(ln)) * 0.07
        s += bell_partials(760, ln, 0.05, 2.2)
        add(buf, s, at)
    out_loop("amb_shed.wav", buf, 0.5, 90.0)

def amb_warehouse():
    random.seed(306); np.random.seed(306)
    dur = 45.0; n = n_of(dur)
    t = tt(dur)
    buf = np.zeros(n)
    buf += band(dur, 28, 190, seed=61) * 0.06
    buf += (np.sin(2 * np.pi * 98 * t) * 0.012 + np.sin(2 * np.pi * 196 * t) * 0.006)
    buf += band(dur, 180, 700, seed=62) * 0.022
    ln = 2.4
    clank = bell_partials(280, ln, 0.12, 1.5) + band(ln, 300, 2400, seed=63) * np.exp(-6 * tt(ln)) * 0.05
    add(buf, clank, 17.0)
    add(buf, tick(0.9, 140, 0.05, 5.0), 31.0)
    out_loop("amb_warehouse.wav", buf, 0.46, 90.0)

amb_village_day()
amb_school_yard()
amb_corridor()
amb_classroom()
amb_shed()
amb_warehouse()
print("DONE ambience")

# ---- sfx -----------------------------------------------------------------
def sfx_laptop_open():
    random.seed(401); np.random.seed(401)
    buf = np.zeros(n_of(0.62))
    ln = 0.22
    t = tt(ln)
    creak = band(ln, 420, 1400, seed=71) * np.sin(np.pi * t / ln) ** 2 * 0.5
    creak *= 0.6 + 0.4 * np.sin(2 * np.pi * 26 * t)
    add(buf, creak, 0.06)
    for at, f in ((0.02, 2600.0), (0.44, 1800.0)):
        s = band(0.05, 900, 5200, seed=72) * np.exp(-70 * tt(0.05))
        s += tick(0.05, f, 0.5, 55.0)
        add(buf, s * 0.55, at)
    out_oneshot("sfx_laptop_open.wav", buf, 0.6)

def sfx_typing_loop():
    random.seed(402); np.random.seed(402)
    dur = 2.0
    buf = np.zeros(n_of(dur))
    at = 0.03
    while at < dur - 0.08:
        ln = 0.045
        s = band(ln, 1200, 5200, seed=random.randint(0, 999)) * np.exp(-80 * tt(ln))
        s += tick(ln, random.uniform(900, 1500), 0.35, 90.0)
        add(buf, s * random.uniform(0.35, 0.6), at)
        if random.random() < 0.3:
            add(buf, s * 0.4, at + random.uniform(0.05, 0.09))
        at += random.uniform(0.085, 0.16)
    out_loop("sfx_typing_loop.wav", buf, 0.5, 40.0)

def sfx_fan_spinup():
    random.seed(403); np.random.seed(403)
    dur = 2.4
    t = tt(dur)
    f = 38 + 118 * (t / dur) ** 1.7
    ph = 2 * np.pi * np.cumsum(f) / SR
    buf = np.sin(ph) * 0.45
    buf += np.sin(ph * 2) * 0.16
    air = band(dur, 260, 1600, seed=73) * np.linspace(0.05, 0.35, n_of(dur))
    buf += air
    buf *= np.linspace(0.0, 1.0, n_of(dur)) ** 0.8
    out_oneshot("sfx_fan_spinup.wav", buf, 0.5)

def sfx_hdd_spin():
    random.seed(404); np.random.seed(404)
    dur = 2.0
    t = tt(dur)
    f = 58 + 330 * (t / dur) ** 1.4
    ph = 2 * np.pi * np.cumsum(f) / SR
    buf = (np.sin(ph) * 0.5 + np.sin(ph * 3) * 0.12)
    buf += band(dur, 240, 2200, seed=74) * np.linspace(0.04, 0.28, n_of(dur))
    buf *= np.linspace(0, 1, n_of(dur)) ** 1.2
    out_oneshot("sfx_hdd_spin.wav", buf, 0.45)

def sfx_hdd_click():
    random.seed(405); np.random.seed(405)
    buf = np.zeros(n_of(0.35))
    for at in (0.02, 0.14, 0.21):
        add(buf, band(0.02, 1500, 7000, seed=75) * np.exp(-200 * tt(0.02)) * 0.7, at)
        add(buf, tick(0.05, 820, 0.3, 130.0), at)
    add(buf, tick(0.14, 130, 0.35, 22.0), 0.215)
    out_oneshot("sfx_hdd_click.wav", buf, 0.55)

def sfx_ui_blip():
    random.seed(406); np.random.seed(406)
    ln = 0.14
    t = tt(ln)
    s = np.sin(2 * np.pi * 880 * t) + 0.25 * np.sin(2 * np.pi * 1760 * t)
    out_oneshot("sfx_ui_blip.wav", s * np.exp(-26 * t) * (1 - np.exp(-900 * t)), 0.5)

def sfx_ui_confirm():
    random.seed(407); np.random.seed(407)
    buf = np.zeros(n_of(0.38))
    for at, f in ((0.0, 660.0), (0.14, 990.0)):
        ln = 0.24
        t = tt(ln)
        s = np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * f * 2 * t)
        add(buf, s * np.exp(-14 * t) * (1 - np.exp(-700 * t)) * 0.5, at)
    out_oneshot("sfx_ui_confirm.wav", buf, 0.55)

def sfx_page():
    random.seed(408); np.random.seed(408)
    ln = 0.42
    t = tt(ln)
    s = band(ln, 900, 3400, seed=76) * np.exp(-7 * t) * (1 - np.exp(-60 * t))
    s *= 0.6 + 0.4 * np.sin(2 * np.pi * 17 * t)
    out_oneshot("sfx_page.wav", s, 0.5)

def sfx_notification():
    random.seed(409); np.random.seed(409)
    buf = np.zeros(n_of(0.7))
    add(buf, bell_partials(1046.0, 0.6, 0.5, 3.4), 0.0)
    add(buf, bell_partials(1318.0, 0.5, 0.35, 4.0), 0.16)
    out_oneshot("sfx_notification.wav", buf, 0.5)

def sfx_bell_school():
    random.seed(410); np.random.seed(410)
    dur = 3.0
    buf = np.zeros(n_of(dur))
    for at, f in ((0.0, 1180.0), (0.42, 1180.0), (0.86, 1580.0)):
        ln = dur - at - 0.05
        s = bell_partials(f, ln, 0.4, 1.25)
        s += bell_partials(f * 1.006, ln, 0.36, 1.22)
        s *= 0.75 + 0.25 * np.sin(2 * np.pi * 6.5 * tt(ln))
        add(buf, s, at)
    out_oneshot("sfx_bell_school.wav", buf, 0.5)

def sfx_footstep(seed, lo, hi, body, body_amp, name):
    ln = 0.2
    s = band(ln, lo, hi, seed=seed) * np.exp(-34 * tt(ln)) * (1 - np.exp(-1400 * tt(ln)))
    if body:
        s += tick(ln, body, body_amp, 26.0)
    out_oneshot(name, s, 0.45)

sfx_footstep(81, 140, 900, 96, 0.30, "sfx_footstep_dirt.wav")
sfx_footstep(82, 420, 2600, 210, 0.18, "sfx_footstep_cement.wav")
sfx_footstep(83, 260, 1600, 172, 0.35, "sfx_footstep_wood.wav")

def sfx_bike_bell():
    random.seed(411); np.random.seed(411)
    buf = np.zeros(n_of(0.45))
    for at, f in ((0.0, 2380.0), (0.11, 2620.0)):
        ln = 0.3
        s = (np.sin(2 * np.pi * f * tt(ln)) * np.exp(-13 * tt(ln))
             + 0.4 * np.sin(2 * np.pi * f * 2.02 * tt(ln)) * np.exp(-18 * tt(ln)))
        add(buf, s * 0.5, at)
    out_oneshot("sfx_bike_bell.wav", buf, 0.5)

def sfx_bike_freewheel():
    random.seed(412); np.random.seed(412)
    dur = 2.0
    buf = np.zeros(n_of(dur))
    at = 0.0
    while at < dur - 0.02:
        add(buf, band(0.012, 2200, 6800, seed=random.randint(0, 999)) * np.exp(-180 * tt(0.012)) * 0.5, at)
        add(buf, tick(0.02, 1400, 0.12, 150.0), at)
        at += random.uniform(0.028, 0.038)
    buf *= np.linspace(1.0, 0.55, n_of(dur))
    out_loop("sfx_bike_freewheel.wav", buf, 0.45, 40.0)

def sfx_conveyor_loop():
    random.seed(413); np.random.seed(413)
    dur = 5.0
    t = tt(dur)
    buf = np.sin(2 * np.pi * 92 * t) * 0.3 + np.sin(2 * np.pi * 184 * t) * 0.1
    buf += band(dur, 220, 1400, seed=84) * 0.12
    at = 0.0
    while at < dur - 0.05:
        add(buf, band(0.06, 700, 3200, seed=random.randint(0, 999)) * np.exp(-45 * tt(0.06)) * 0.22, at)
        at += 0.42
    out_loop("sfx_conveyor_loop.wav", buf, 0.45, 60.0)

def sfx_solder():
    random.seed(414); np.random.seed(414)
    dur = 1.1
    t = tt(dur)
    buf = band(dur, 2600, 9000, seed=85) * np.linspace(0.35, 0.12, n_of(dur))
    for _ in range(14):
        at = random.uniform(0.02, dur - 0.05)
        add(buf, band(0.012, 1500, 6000, seed=random.randint(0, 999)) * np.exp(-160 * tt(0.012)) * 0.5, at)
    out_oneshot("sfx_solder.wav", buf, 0.42)

def sfx_water_pour():
    random.seed(415); np.random.seed(415)
    dur = 1.6
    t = tt(dur)
    buf = band(dur, 400, 2600, seed=86) * (0.6 + 0.4 * np.sin(2 * np.pi * 7.5 * t) ** 2)
    buf *= np.concatenate([np.linspace(0.8, 0.5, n_of(1.1)), np.linspace(0.5, 0.05, n_of(0.5))])
    add(buf, band(0.35, 600, 4200, seed=87) * np.exp(-9 * tt(0.35)) * 0.6, 1.18)
    out_oneshot("sfx_water_pour.wav", buf, 0.45)

def sfx_plunger():
    random.seed(416); np.random.seed(416)
    ln = 0.55
    t = tt(ln)
    s = tick(ln, 92, 0.6, 18.0) + tick(ln, 140, 0.25, 26.0)
    s += band(ln, 300, 1800, seed=88) * np.exp(-30 * t) * 0.3
    out_oneshot("sfx_plunger.wav", s, 0.5)

def sfx_shutter():
    random.seed(417); np.random.seed(417)
    buf = np.zeros(n_of(0.55))
    for at, amp in ((0.0, 0.8), (0.13, 0.5)):
        ln = 0.09
        s = band(ln, 800, 6000, seed=89) * np.exp(-60 * tt(ln)) * amp
        s += tick(ln, 1500, amp * 0.4, 80.0)
        add(buf, s, at)
    add(buf, tick(0.12, 240, 0.2, 30.0), 0.05)
    out_oneshot("sfx_shutter.wav", buf, 0.5)

sfx_laptop_open()
sfx_typing_loop()
sfx_fan_spinup()
sfx_hdd_spin()
sfx_hdd_click()
sfx_ui_blip()
sfx_ui_confirm()
sfx_page()
sfx_notification()
sfx_bell_school()
sfx_bike_bell()
sfx_bike_freewheel()
sfx_conveyor_loop()
sfx_solder()
sfx_water_pour()
sfx_plunger()
sfx_shutter()
print("DONE sfx")