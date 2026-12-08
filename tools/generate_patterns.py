"""生成可平铺的透明背景图案 PNG（纯标准库）。"""
import math
import os
import struct
import zlib

SIZE = 64
ALPHA = 26  # 低透明度线条，铺在浅色背景上淡雅不抢眼
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTS = [
    os.path.join(ROOT, "preview", "images", "patterns"),
    os.path.join(ROOT, "entry", "src", "main", "resources", "base", "media"),
]


def chunk(tag, body):
    return (struct.pack(">I", len(body)) + tag + body +
            struct.pack(">I", zlib.crc32(tag + body) & 0xFFFFFFFF))


def new_canvas():
    return [[(0, 0, 0, 0) for _ in range(SIZE)] for _ in range(SIZE)]


def put(px, x, y, alpha=ALPHA):
    if 0 <= x < SIZE and 0 <= y < SIZE:
        px[y][x] = (26, 29, 46, alpha)


def hline(px, x0, x1, y, w=1):
    for x in range(x0, x1 + 1):
        for dy in range(w):
            put(px, x, y + dy)


def vline(px, x, y0, y1, w=1):
    for y in range(y0, y1 + 1):
        for dx in range(w):
            put(px, x + dx, y)


def save(name, px):
    rows = bytearray()
    for y in range(SIZE):
        rows.append(0)
        for x in range(SIZE):
            rows.extend(bytes(px[y][x]))
    png = (b"\x89PNG\r\n\x1a\n" +
           chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)) +
           chunk(b"IDAT", zlib.compress(bytes(rows), 9)) +
           chunk(b"IEND", b""))
    for d in OUTS:
        os.makedirs(d, exist_ok=True)
        with open(os.path.join(d, name), "wb") as f:
            f.write(png)
    print(name, len(png), "bytes")


# 无图案（全透明）
save("pattern_none.png", new_canvas())

# 网格
px = new_canvas()
for i in range(0, SIZE, 32):
    vline(px, i, 0, SIZE - 1)
    hline(px, 0, SIZE - 1, i)
save("pattern_grid.png", px)

# 波浪
px = new_canvas()
for base in (16, 48):
    for x in range(SIZE):
        y = int(base + 7 * math.sin(x * 2 * math.pi / 32))
        put(px, x, y)
        put(px, x, y + 1, ALPHA // 2)
save("pattern_wave.png", px)

# 方块
px = new_canvas()
for ox in (8, 40):
    for oy in (8, 40):
        for i in range(12):
            put(px, ox + i, oy)
            put(px, ox + i, oy + 11)
            put(px, ox, oy + i)
            put(px, ox + 11, oy + i)
save("pattern_square.png", px)

# 菱形
px = new_canvas()
for cx, cy in ((16, 16), (48, 48)):
    for dx in range(-14, 15):
        for dy in range(-14, 15):
            if abs(dx) + abs(dy) == 13:
                put(px, cx + dx, cy + dy)
save("pattern_diamond.png", px)

# 圆点
px = new_canvas()
for cx, cy in ((16, 16), (48, 48)):
    for dx in range(-4, 5):
        for dy in range(-4, 5):
            if dx * dx + dy * dy <= 12:
                put(px, cx + dx, cy + dy)
save("pattern_dot.png", px)

# 斜线
px = new_canvas()
for offset in range(-64, 128, 22):
    for x in range(SIZE):
        y = x + offset
        if 0 <= y < SIZE:
            put(px, x, y)
            put(px, x, y - 1, ALPHA // 2)
save("pattern_slash.png", px)
