#!/usr/bin/env python3
"""Genera el fondo original de Nova SDDM (assets/background.svg + .png).

Sin dependencias de Python: escribe un SVG a mano y usa rsvg-convert para el PNG.
Uso: python3 tools/gen-background.py
"""

from __future__ import annotations

import math
import random
import shutil
import subprocess
import sys
from pathlib import Path

W, H = 1920, 1080
ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"

random.seed(20261202)


def stars() -> str:
    out = []
    for _ in range(150):
        x = random.uniform(0, W)
        y = random.uniform(0, H)
        r = random.choice([0.6, 0.8, 1.0, 1.2, 1.6])
        o = random.uniform(0.15, 0.85)
        out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="#ffffff" opacity="{o:.2f}"/>')
    return "\n".join(out)


def orbit(cx: float, cy: float, rx: float, ry: float, rot: float, color: str, width: float, opacity: float) -> str:
    """Elipse inclinada que simula la órbita de un anillo alrededor de un lucero."""
    return (
        f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="none" stroke="{color}" '
        f'stroke-width="{width}" opacity="{opacity}" '
        f'transform="rotate({rot} {cx} {cy})"/>'
    )


svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
  <defs>
    <linearGradient id="sky" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#0a0618"/>
      <stop offset="45%" stop-color="#150a2e"/>
      <stop offset="100%" stop-color="#05030f"/>
    </linearGradient>
    <radialGradient id="glowPink" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#ff5fa2" stop-opacity="0.55"/>
      <stop offset="45%" stop-color="#ff5fa2" stop-opacity="0.18"/>
      <stop offset="100%" stop-color="#ff5fa2" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="glowViolet" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#7c5cff" stop-opacity="0.50"/>
      <stop offset="50%" stop-color="#7c5cff" stop-opacity="0.15"/>
      <stop offset="100%" stop-color="#7c5cff" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="glowCyan" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#4ee1ff" stop-opacity="0.35"/>
      <stop offset="100%" stop-color="#4ee1ff" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="streak" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#ff5fa2" stop-opacity="0"/>
      <stop offset="50%" stop-color="#ffd1e8" stop-opacity="0.18"/>
      <stop offset="100%" stop-color="#7c5cff" stop-opacity="0"/>
    </linearGradient>
    <radialGradient id="vignette" cx="50%" cy="45%" r="75%">
      <stop offset="55%" stop-color="#000000" stop-opacity="0"/>
      <stop offset="100%" stop-color="#000000" stop-opacity="0.65"/>
    </radialGradient>
    <filter id="soft" x="-50%" y="-50%" width="200%" height="200%">
      <feGaussianBlur stdDeviation="28"/>
    </filter>
    <filter id="softSmall" x="-50%" y="-50%" width="200%" height="200%">
      <feGaussianBlur stdDeviation="10"/>
    </filter>
  </defs>

  <rect width="{W}" height="{H}" fill="url(#sky)"/>

  <!-- nebulosas -->
  <ellipse cx="380" cy="760" rx="620" ry="520" fill="url(#glowViolet)" filter="url(#soft)"/>
  <ellipse cx="1520" cy="300" rx="560" ry="480" fill="url(#glowPink)" filter="url(#soft)"/>
  <ellipse cx="1180" cy="960" rx="420" ry="300" fill="url(#glowCyan)" filter="url(#soft)"/>

  <!-- rayo diagonal -->
  <g transform="rotate(-24 960 540)">
    <rect x="300" y="470" width="1500" height="3" fill="url(#streak)" filter="url(#softSmall)"/>
    <rect x="420" y="500" width="1200" height="1.4" fill="url(#streak)" opacity="0.7"/>
    <rect x="560" y="440" width="900" height="1" fill="url(#streak)" opacity="0.5"/>
  </g>

  <!-- campo de estrellas -->
  {stars()}

  <!-- lucero principal con órbita -->
  <circle cx="1330" cy="332" r="120" fill="url(#glowPink)" filter="url(#soft)"/>
  <circle cx="1330" cy="332" r="34" fill="#ffe6f2" opacity="0.95"/>
  <circle cx="1330" cy="332" r="34" fill="url(#glowPink)"/>
  {orbit(1330, 332, 130, 42, -18, "#ffc2df", 1.4, 0.55)}
  {orbit(1330, 332, 168, 54, -18, "#ff9fcd", 0.9, 0.30)}

  <!-- segundo lucero -->
  <circle cx="470" cy="300" r="90" fill="url(#glowCyan)" filter="url(#soft)"/>
  <circle cx="470" cy="300" r="12" fill="#d9fbff" opacity="0.9"/>
  {orbit(470, 300, 96, 30, 22, "#a9f2ff", 1, 0.35)}

  <rect width="{W}" height="{H}" fill="url(#vignette)"/>
</svg>
'''

ASSETS.mkdir(exist_ok=True)
svg_path = ASSETS / "background.svg"
png_path = ASSETS / "background.png"
svg_path.write_text(svg, encoding="utf-8")
print(f"escrito {svg_path}")

rsvg = shutil.which("rsvg-convert")
if not rsvg:
    print("rsvg-convert no está instalado; dejo solo el SVG. (pacman -S librsvg)", file=sys.stderr)
    sys.exit(0)

subprocess.run([rsvg, "-w", str(W), "-h", str(H), "-o", str(png_path), str(svg_path)], check=True)
print(f"escrito {png_path} ({png_path.stat().st_size // 1024} KB)")
