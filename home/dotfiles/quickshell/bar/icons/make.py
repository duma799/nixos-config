#!/usr/bin/env python3
import math, os
OUT = os.path.dirname(os.path.abspath(__file__))
W, DIM = 1.7, 0.45

def poly(pts):
    area = sum(a[0]*b[1] - b[0]*a[1] for a, b in zip(pts, pts[1:] + pts[:1]))
    pts = pts if area > 0 else pts[::-1]
    return "M" + "L".join(f"{x:.3f} {y:.3f}" for x, y in pts) + "Z"

def line(*p, w=W):
    h, out, n = w/2, [], []
    for (x1, y1), (x2, y2) in zip(p, p[1:]):
        l = math.hypot(x2-x1, y2-y1); nx, ny = -(y2-y1)/l*h, (x2-x1)/l*h; n.append((nx, ny))
        out.append(poly([(x1+nx, y1+ny), (x2+nx, y2+ny), (x2-nx, y2-ny), (x1-nx, y1-ny)]))
    for (x, y), a, b in zip(p[1:-1], n, n[1:]):
        s = -1 if a[0]*b[1] - a[1]*b[0] > 0 else 1
        k = s * h*h / (h*h + a[0]*b[0] + a[1]*b[1])
        out.append(poly([(x, y), (x+s*a[0], y+s*a[1]), (x+k*(a[0]+b[0]), y+k*(a[1]+b[1])), (x+s*b[0], y+s*b[1])]))
    return "".join(out)

def save(name, w, parts, h=14):
    body = "".join(f'<path d="{d}" opacity="{1 if on else DIM}"/>' for d, on in parts)
    with open(f"{OUT}/{name}-symbolic.svg", "w") as fh:
        fh.write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{body}</svg>\n')

wifi = [poly([(6.7, 9.4), (9.3, 9.4), (9.3, 12), (6.7, 12)]),
        line((3.45, 7.8), (5.85, 5.4), (10.15, 5.4), (12.55, 7.8)),
        line((0.7, 4.5), (4.35, 0.85), (11.65, 0.85), (15.3, 4.5))]
for n in range(4):
    save(f"wifi-{n}", 16, [(d, i < n) for i, d in enumerate(wifi)], h=12)

spk = poly([(0, 4.4), (2.7, 4.4), (6.1, 1.6), (6.1, 12.4), (2.7, 9.6), (0, 9.6)])
wave = [line((7.9, 4.0), (9.0, 5.1), (9.0, 8.9), (7.9, 10.0)),
        line((10.2, 0.85), (12.6, 3.25), (12.6, 10.75), (10.2, 13.15))]
for n in range(3):
    save(f"volume-{n}", 14, [(spk, 1)] + [(d, i < n) for i, d in enumerate(wave)])
save("volume-muted", 14, [(spk, 1), (line((8.4, 4.6), (13.2, 9.4)) + line((8.4, 9.4), (13.2, 4.6)), 0)])

# The NixOS snowflake: one arm, turned around the middle in steps of 60 degrees.
steps = [(0, 0), (122.197, 211.675), (-56.157, 0.527), (-32.624, -56.869), (-32.856, 56.565), (-27.902, -0.011),
         (-14.291, -24.690), (46.810, -80.490), (-33.229, -57.826)]
arm, x, y = [], 309.549 - 407.339, -710.388 + 716.084
for dx, dy in steps:
    x, y = x + dx, y + dy
    arm.append((x, y))
def turned(a, s=16/502):
    return [(8 + (x*math.cos(a) - y*math.sin(a))*s, 8 + (x*math.sin(a) + y*math.cos(a))*s) for x, y in arm]
save("nixos", 16, [(poly(turned(math.radians(60*n))), 1) for n in range(6)], h=16)

save("bluetooth", 9, [(line((0.6, 2.7), (7.9, 8.8), (4.3, 11.0), (4.3, 1.0), (7.9, 3.2), (0.6, 9.3), w=1.4), 1)], h=12)

save("ethernet", 13, [(line((6.5, 0.85), (12.15, 0.85), (12.15, 13.15), (0.85, 13.15), (0.85, 0.85), (6.5, 0.85))
                       + poly([(4.1, 0.5), (8.9, 0.5), (8.9, 5), (4.1, 5)]), 1)])
