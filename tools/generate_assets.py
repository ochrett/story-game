import os, math, random, wave, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

ROOT = r"C:\Users\Jia\Documents\story-game"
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