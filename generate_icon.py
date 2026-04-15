#!/usr/bin/env python3
"""
GrimoireScanner app icon generator.
1024x1024: near-black background, blood-red magical circle/pentagram, eye of providence.
"""

import math
import os
import struct
import zlib

def create_png(width, height, pixels):
    """Create PNG bytes from RGBA pixel array."""
    def pack_chunk(chunk_type, data):
        c = chunk_type + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)

    # IHDR
    ihdr_data = struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0)
    # Wait — use RGB not RGBA for simplicity
    ihdr_data = struct.pack('>II', width, height) + bytes([8, 2, 0, 0, 0])

    raw_rows = []
    for y in range(height):
        row = bytearray([0])  # filter type none
        for x in range(width):
            r, g, b = pixels[y][x]
            row += bytearray([r, g, b])
        raw_rows.append(bytes(row))

    raw_data = b''.join(raw_rows)
    compressed = zlib.compress(raw_data, 9)

    png = b'\x89PNG\r\n\x1a\n'
    png += pack_chunk(b'IHDR', ihdr_data)
    png += pack_chunk(b'IDAT', compressed)
    png += pack_chunk(b'IEND', b'')
    return png


def lerp_color(c1, c2, t):
    return tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))


def draw_icon():
    SIZE = 1024
    pixels = [[(0, 0, 0)] * SIZE for _ in range(SIZE)]

    cx, cy = SIZE // 2, SIZE // 2

    # --- Background: near-black with dark red radial glow ---
    bg_dark = (10, 3, 5)
    bg_mid  = (22, 6, 8)
    for y in range(SIZE):
        for x in range(SIZE):
            dist = math.sqrt((x - cx) ** 2 + (y - cy) ** 2)
            t = min(dist / (SIZE * 0.62), 1.0)
            pixels[y][x] = lerp_color(bg_mid, bg_dark, t)

    def set_pixel(x, y, color, alpha=1.0):
        if 0 <= x < SIZE and 0 <= y < SIZE:
            bg = pixels[y][x]
            blended = tuple(int(bg[i] * (1 - alpha) + color[i] * alpha) for i in range(3))
            pixels[y][x] = blended

    def draw_circle_outline(cx, cy, r, color, thickness=3, alpha=1.0):
        """Bresenham-style thick circle."""
        for t in range(thickness):
            rr = r - t
            if rr <= 0:
                break
            steps = max(int(2 * math.pi * rr * 2), 360)
            for i in range(steps):
                angle = 2 * math.pi * i / steps
                x = int(cx + math.cos(angle) * rr)
                y = int(cy + math.sin(angle) * rr)
                set_pixel(x, y, color, alpha)

    def draw_line(x0, y0, x1, y1, color, thickness=3, alpha=1.0):
        """Draw thick antialiased-ish line."""
        dx = x1 - x0
        dy = y1 - y0
        length = math.sqrt(dx * dx + dy * dy)
        if length == 0:
            return
        steps = int(length * 2) + 1
        for i in range(steps):
            t = i / steps
            x = x0 + dx * t
            y = y0 + dy * t
            for tx in range(-thickness // 2, thickness // 2 + 1):
                for ty in range(-thickness // 2, thickness // 2 + 1):
                    if tx * tx + ty * ty <= (thickness / 2) ** 2:
                        set_pixel(int(x) + tx, int(y) + ty, color, alpha)

    def draw_filled_circle(cx, cy, r, color, alpha=1.0):
        for y in range(max(0, cy - r), min(SIZE, cy + r + 1)):
            for x in range(max(0, cx - r), min(SIZE, cx + r + 1)):
                if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                    set_pixel(x, y, color, alpha)

    # Colors
    blood_red    = (178, 20, 20)
    dark_red     = (120, 12, 12)
    deep_red     = (80, 8, 8)
    antique_gold = (200, 160, 45)
    dim_gold     = (140, 110, 30)
    bone_white   = (230, 218, 195)
    shadow       = (5, 1, 2)

    # === Outer glow ring ===
    outer_r = 460
    for t in range(30, 0, -1):
        a = (30 - t) / 30 * 0.35
        draw_circle_outline(cx, cy, outer_r + t, blood_red, thickness=1, alpha=a)

    # === Outer double circle ===
    draw_circle_outline(cx, cy, outer_r,       blood_red,  thickness=5, alpha=0.9)
    draw_circle_outline(cx, cy, outer_r - 18,  dark_red,   thickness=2, alpha=0.6)

    # === 24 tick marks on outer ring ===
    for i in range(24):
        angle = 2 * math.pi * i / 24
        r_inner = outer_r - 30
        r_outer = outer_r - 10
        x0 = int(cx + math.cos(angle) * r_inner)
        y0 = int(cy + math.sin(angle) * r_inner)
        x1 = int(cx + math.cos(angle) * r_outer)
        y1 = int(cy + math.sin(angle) * r_outer)
        tick_color = antique_gold if i % 3 == 0 else dim_gold
        draw_line(x0, y0, x1, y1, tick_color, thickness=2, alpha=0.8)

    # === Small dots between ticks ===
    for i in range(48):
        angle = 2 * math.pi * i / 48
        r_dot = outer_r - 40
        x = int(cx + math.cos(angle) * r_dot)
        y = int(cy + math.sin(angle) * r_dot)
        draw_filled_circle(x, y, 3, dim_gold, alpha=0.5)

    # === Mid circle ===
    mid_r = 360
    draw_circle_outline(cx, cy, mid_r, blood_red, thickness=3, alpha=0.7)

    # === PENTAGRAM ===
    penta_r = 410
    penta_indices = [0, 2, 4, 1, 3, 0]
    penta_points = []
    for i in range(5):
        angle = 2 * math.pi * i / 5 - math.pi / 2
        px = int(cx + math.cos(angle) * penta_r)
        py = int(cy + math.sin(angle) * penta_r)
        penta_points.append((px, py))

    # Draw pentagram lines with glow
    for k in range(len(penta_indices) - 1):
        p1 = penta_points[penta_indices[k]]
        p2 = penta_points[penta_indices[k + 1]]
        # Glow pass
        draw_line(p1[0], p1[1], p2[0], p2[1], deep_red, thickness=9, alpha=0.3)
        # Main line
        draw_line(p1[0], p1[1], p2[0], p2[1], blood_red, thickness=4, alpha=0.9)

    # === Inner circle ===
    inner_r = 230
    draw_circle_outline(cx, cy, inner_r,      dark_red,   thickness=3, alpha=0.8)
    draw_circle_outline(cx, cy, inner_r - 15, deep_red,   thickness=1, alpha=0.5)

    # === EYE OF PROVIDENCE ===
    # Outer eye shape (almond/vesica)
    eye_h = 90
    eye_w = 160
    eye_steps = 300
    for i in range(eye_steps):
        angle = 2 * math.pi * i / eye_steps
        # Vesica piscis-like shape
        ex = int(cx + math.cos(angle) * eye_w)
        ey = int(cy - eye_h * math.sin(angle))
        set_pixel(ex, ey, antique_gold, alpha=0.9)
        set_pixel(ex, ey + 1, antique_gold, alpha=0.6)

    # Iris (filled dark circle)
    draw_filled_circle(cx, cy, 68, (8, 2, 4), alpha=1.0)
    draw_circle_outline(cx, cy, 68, dim_gold, thickness=2, alpha=0.7)

    # Pupil (red-black)
    draw_filled_circle(cx, cy, 42, (30, 4, 6), alpha=1.0)

    # Pupil glow
    for t in range(15, 0, -1):
        a = (15 - t) / 15 * 0.6
        draw_circle_outline(cx, cy, 42 + t, blood_red, thickness=1, alpha=a)

    # Pupil inner dot
    draw_filled_circle(cx, cy, 18, (178, 15, 15), alpha=1.0)
    draw_filled_circle(cx, cy, 8,  (220, 40, 40), alpha=0.8)

    # === Eyelid lines (top and bottom) ===
    draw_line(cx - eye_w, cy, cx, cy - eye_h, antique_gold, thickness=3, alpha=0.85)
    draw_line(cx, cy - eye_h, cx + eye_w, cy, antique_gold, thickness=3, alpha=0.85)
    draw_line(cx - eye_w, cy, cx, cy + eye_h, antique_gold, thickness=3, alpha=0.85)
    draw_line(cx, cy + eye_h, cx + eye_w, cy, antique_gold, thickness=3, alpha=0.85)

    # === Radiating lines from eye (divine rays) ===
    for i in range(8):
        angle = 2 * math.pi * i / 8
        r_start = 100
        r_end   = 220
        x0 = int(cx + math.cos(angle) * r_start)
        y0 = int(cy + math.sin(angle) * r_start)
        x1 = int(cx + math.cos(angle) * r_end)
        y1 = int(cy + math.sin(angle) * r_end)
        draw_line(x0, y0, x1, y1, dim_gold, thickness=1, alpha=0.35)

    # === Corner rune dots ===
    rune_positions = [
        (120, 120), (SIZE - 120, 120),
        (120, SIZE - 120), (SIZE - 120, SIZE - 120)
    ]
    for rx, ry in rune_positions:
        draw_filled_circle(rx, ry, 12, dark_red, alpha=0.6)
        draw_circle_outline(rx, ry, 18, dim_gold, thickness=1, alpha=0.4)

    return pixels


def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    out_path = os.path.join(
        script_dir,
        "GrimoireScanner",
        "Assets.xcassets",
        "AppIcon.appiconset",
        "icon_1024.png"
    )

    print("Generating GrimoireScanner icon (1024x1024)...")
    pixels = draw_icon()

    SIZE = 1024
    width, height = SIZE, SIZE

    def pack_chunk(chunk_type, data):
        c = chunk_type + data
        return struct.pack('>I', len(data)) + c + struct.pack('>I', zlib.crc32(c) & 0xffffffff)

    ihdr_data = struct.pack('>II', width, height) + bytes([8, 2, 0, 0, 0])

    raw_rows = []
    for y in range(height):
        row = bytearray([0])
        for x in range(width):
            r, g, b = pixels[y][x]
            row += bytearray([r, g, b])
        raw_rows.append(bytes(row))

    raw_data = b''.join(raw_rows)
    compressed = zlib.compress(raw_data, 6)

    png = b'\x89PNG\r\n\x1a\n'
    png += pack_chunk(b'IHDR', ihdr_data)
    png += pack_chunk(b'IDAT', compressed)
    png += pack_chunk(b'IEND', b'')

    with open(out_path, 'wb') as f:
        f.write(png)

    size_kb = len(png) // 1024
    print(f"Icon written to: {out_path}")
    print(f"File size: {size_kb} KB")
    print("Done.")


if __name__ == "__main__":
    main()
