"""对生成的插画做智能抠图：从图片边缘泛洪填充，将连通的浅色背景与水印转为透明。
只使用 Python 标准库，保留小猫内部的浅色细节（眼睛、星星等）。"""
import glob
import os
import struct
import zlib
from collections import deque

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMAGES = os.path.join(ROOT, "preview", "images")
DEST = os.path.join(ROOT, "entry", "src", "main", "resources", "base", "media")


def read_png(path):
    data = open(path, "rb").read()
    pos = 8
    idat = b""
    w = h = None
    while pos < len(data):
        ln = struct.unpack(">I", data[pos:pos + 4])[0]
        tag = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + ln]
        pos += 12 + ln
        if tag == b"IHDR":
            w, h, depth, ctype = struct.unpack(">IIBB", body[:10])
            assert depth == 8 and ctype == 2, "仅支持 8bit RGB PNG"
        elif tag == b"IDAT":
            idat += body
        elif tag == b"IEND":
            break
    raw = zlib.decompress(idat)
    stride = w * 3
    pixels = bytearray(w * h * 3)
    prev = bytearray(stride)
    off = 0
    for y in range(h):
        ft = raw[off]
        off += 1
        line = bytearray(raw[off:off + stride])
        off += stride
        for i in range(stride):
            a = line[i - 3] if i >= 3 else 0
            b = prev[i]
            c = prev[i - 3] if i >= 3 else 0
            if ft == 1:
                line[i] = (line[i] + a) & 255
            elif ft == 2:
                line[i] = (line[i] + b) & 255
            elif ft == 3:
                line[i] = (line[i] + ((a + b) >> 1)) & 255
            elif ft == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[i] = (line[i] + pr) & 255
        pixels[y * stride:(y + 1) * stride] = line
        prev = line
    return w, h, pixels


def is_bg(r, g, b):
    light = (r * 299 + g * 587 + b * 114) // 1000
    return light > 212 and (max(r, g, b) - min(r, g, b)) < 42


def write_png(path, w, h, rgba):
    def chunk(tag, body):
        return (struct.pack(">I", len(body)) + tag + body +
                struct.pack(">I", zlib.crc32(tag + body) & 0xFFFFFFFF))
    rows = bytearray()
    stride = w * 4
    for y in range(h):
        rows.append(0)
        rows.extend(rgba[y * stride:(y + 1) * stride])
    png = (b"\x89PNG\r\n\x1a\n" +
           chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)) +
           chunk(b"IDAT", zlib.compress(bytes(rows), 9)) +
           chunk(b"IEND", b""))
    open(path, "wb").write(png)
    return len(png)


for src in sorted(glob.glob(os.path.join(IMAGES, "lxh_*.png"))):
    w, h, rgb = read_png(src)
    rgba = bytearray(w * h * 4)
    for i in range(w * h):
        rgba[i * 4:i * 4 + 3] = rgb[i * 3:i * 3 + 3]
        rgba[i * 4 + 3] = 255
    visited = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.append(x)
        q.append((h - 1) * w + x)
    for y in range(h):
        q.append(y * w)
        q.append(y * w + w - 1)
    removed = 0
    while q:
        idx = q.popleft()
        if visited[idx]:
            continue
        visited[idx] = 1
        p = idx * 4
        if not is_bg(rgba[p], rgba[p + 1], rgba[p + 2]):
            continue
        rgba[p + 3] = 0
        removed += 1
        x, y = idx % w, idx // w
        if x > 0:
            q.append(idx - 1)
        if x < w - 1:
            q.append(idx + 1)
        if y > 0:
            q.append(idx - w)
        if y < h - 1:
            q.append(idx + w)
    size = write_png(src, w, h, rgba)
    dst = os.path.join(DEST, os.path.basename(src))
    write_png(dst, w, h, rgba)
    print(os.path.basename(src), "透明像素", removed, "文件", round(size / 1024), "KB")
