#!/usr/bin/env python3
"""Draws the BoostBox app icon (1024x1024 PNG, no alpha) using only the standard library."""

import os
import struct
import zlib

SIZE = 1024
OUT = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "..",
    "BoostBox",
    "Assets.xcassets",
    "AppIcon.appiconset",
    "AppIcon.png",
)

# Deep blue to teal, diagonal.
START = (30, 64, 175)
END = (13, 148, 136)

CENTER = 0.5
RING_RADIUS = 0.36
RING_WIDTH = 0.024

# Classic lightning bolt, fractional coordinates.
BOLT = [
    (0.56, 0.20),
    (0.36, 0.545),
    (0.505, 0.545),
    (0.44, 0.80),
    (0.66, 0.445),
    (0.515, 0.445),
]


def in_polygon(x, y, points):
    inside = False
    count = len(points)
    j = count - 1
    for i in range(count):
        xi, yi = points[i]
        xj, yj = points[j]
        if ((yi > y) != (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi):
            inside = not inside
        j = i
    return inside


def is_white(x, y):
    """True if the fractional point (x, y) is on the globe ring or the bolt."""
    dx = x - CENTER
    dy = y - CENTER
    distance = (dx * dx + dy * dy) ** 0.5
    if abs(distance - RING_RADIUS) <= RING_WIDTH / 2:
        return True
    return in_polygon(x, y, BOLT)


def background(x, y):
    t = (x + y) / 2
    return (
        int(START[0] + (END[0] - START[0]) * t),
        int(START[1] + (END[1] - START[1]) * t),
        int(START[2] + (END[2] - START[2]) * t),
    )


def chunk(tag, data):
    return (
        struct.pack(">I", len(data))
        + tag
        + data
        + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    )


def main():
    rows = []
    for py in range(SIZE):
        row = bytearray()
        for px in range(SIZE):
            red = green = blue = 0
            # 2x2 supersampling for smooth edges.
            for sy in (0.25, 0.75):
                for sx in (0.25, 0.75):
                    x = (px + sx) / SIZE
                    y = (py + sy) / SIZE
                    if is_white(x, y):
                        red += 255
                        green += 255
                        blue += 255
                    else:
                        r, g, b = background(x, y)
                        red += r
                        green += g
                        blue += b
            row += bytes((red // 4, green // 4, blue // 4))
        rows.append(b"\x00" + bytes(row))

    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(b"".join(rows), 9))
        + chunk(b"IEND", b"")
    )

    with open(OUT, "wb") as handle:
        handle.write(png)
    print("Wrote", os.path.normpath(OUT), len(png), "bytes")


if __name__ == "__main__":
    main()
