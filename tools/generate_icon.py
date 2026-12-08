"""生成应用图标 app_icon.png（纯标准库实现，无需第三方依赖）。"""
import math
import os
import struct
import zlib

SIZE = 1024
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                   "AppScope", "resources", "base", "media", "app_icon.png")


def chunk(tag: bytes, data: bytes) -> bytes:
    return (struct.pack(">I", len(data)) + tag + data +
            struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))


def clamp(v: int) -> int:
    return max(0, min(255, v))


rows = []
cx = cy = SIZE / 2
for y in range(SIZE):
    row = bytearray()
    for x in range(SIZE):
        # 蓝紫对角渐变背景
        t = (x + y) / (2 * SIZE)
        r = int(0x4F + (0x7C - 0x4F) * t)
        g = int(0x6B + (0x5C - 0x6B) * t)
        b = 0xFF
        # 圆角高光
        d = math.hypot(x - cx, y - cy)
        if d < 430:
            glow = int(28 * (1 - d / 430))
            r, g, b = clamp(r + glow), clamp(g + glow), clamp(b + glow)
        # 白色时钟外环
        if 300 < d < 336:
            r = g = b = 255
        # 时针与分针
        if abs(x - cx) < 14 and cy - 175 < y < cy:
            r = g = b = 255
        if abs(y - cy) < 14 and cx < x < cx + 130:
            r = g = b = 255
        # 中心圆点
        if d < 24:
            r = g = b = 255
        row += bytes((r, g, b, 255))
    rows.append(bytes(row))

png = (b"\x89PNG\r\n\x1a\n" +
       chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0)) +
       chunk(b"IDAT", zlib.compress(b"".join(rows), 9)) +
       chunk(b"IEND", b""))

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with open(OUT, "wb") as f:
    f.write(png)
print("图标已生成:", OUT, len(png), "bytes")
