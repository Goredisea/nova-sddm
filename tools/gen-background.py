#!/usr/bin/env python3
"""Genera los fondos originales de Nova SDDM (assets/background*.svg + .png).

Sin dependencias de Python: escribe el SVG a mano y usa rsvg-convert para el PNG.
Uso:
    python3 tools/gen-background.py            # fondo oscuro
    python3 tools/gen-background.py --light    # fondo claro
    python3 tools/gen-background.py --width 2560 --height 1440
"""

from __future__ import annotations

import argparse
import random
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"

DARK = {
    "sky": [("#0a0618", 0), ("#150a2e", 45), ("#05030f", 100)],
    "nebula_violet": "#7c5cff",
    "nebula_violet_opacity": (0.50, 0.15),
    "nebula_pink": "#ff5fa2",
    "nebula_pink_opacity": (0.55, 0.18),
    "nebula_cyan": "#4ee1ff",
    "nebula_cyan_opacity": (0.35, 0.0),
    "streak": [("#ff5fa2", 0.0), ("#ffd1e8", 0.18), ("#7c5cff", 0.0)],
    "star": "#ffffff",
    "star_opacity": (0.15, 0.85),
    "orbit": ["#ffc2df", "#ff9fcd"],
    "orbit_opacity": (0.55, 0.30),
    "main_core": "#ffe6f2",
    "main_glow": "#ff5fa2",
    "secondary_core": "#d9fbff",
    "secondary_glow": "#4ee1ff",
    "secondary_orbit": "#a9f2ff",
    "vignette": [("#000000", 0.0, 55), ("#000000", 0.65, 100)],
}

LIGHT = {
    "sky": [("#faf6ff", 0), ("#ffe9f5", 48), ("#e9e4ff", 100)],
    "nebula_violet": "#b9a2ff",
    "nebula_violet_opacity": (0.55, 0.12),
    "nebula_pink": "#ff9fcd",
    "nebula_pink_opacity": (0.55, 0.14),
    "nebula_cyan": "#8fe9ff",
    "nebula_cyan_opacity": (0.45, 0.0),
    "streak": [("#ff9fcd", 0.0), ("#ffffff", 0.55), ("#b9a2ff", 0.0)],
    "star": "#a97dff",
    "star_opacity": (0.20, 0.55),
    "orbit": ["#d17ab5", "#b48cff"],
    "orbit_opacity": (0.55, 0.32),
    "main_core": "#ffffff",
    "main_glow": "#ff8fc6",
    "secondary_core": "#ffffff",
    "secondary_glow": "#8fe9ff",
    "secondary_orbit": "#7fd8ff",
    "vignette": [("#7c5cff", 0.0, 55), ("#7c5cff", 0.18, 100)],
}


def stars(palette: dict, width: int, height: int) -> str:
    out = []
    for _ in range(150):
        x = random.uniform(0, width)
        y = random.uniform(0, height)
        r = random.choice([0.6, 0.8, 1.0, 1.2, 1.6])
        o = random.uniform(*palette["star_opacity"])
        out.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{palette["star"]}" opacity="{o:.2f}"/>')
    return "\n".join(out)


def orbit(cx: float, cy: float, rx: float, ry: float, rot: float, color: str, width: float, opacity: float) -> str:
    """Elipse inclinada que simula la órbita de un anillo alrededor de un lucero."""
    return (
        f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="none" stroke="{color}" '
        f'stroke-width="{width}" opacity="{opacity}" '
        f'transform="rotate({rot} {cx} {cy})"/>'
    )


def build_svg(palette: dict, width: int, height: int) -> str:
    sky_stops = "\n".join(
        f'      <stop offset="{offset}%" stop-color="{color}"/>' for color, offset in palette["sky"]
    )
    violet_inner, violet_outer = palette["nebula_violet_opacity"]
    pink_inner, pink_outer = palette["nebula_pink_opacity"]
    cyan_inner, cyan_outer = palette["nebula_cyan_opacity"]
    streak_a, streak_b, streak_c = palette["streak"]
    orbit_inner, orbit_outer = palette["orbit_opacity"]
    v_start_color, v_start_alpha, v_start_offset = palette["vignette"][0]
    v_end_color, v_end_alpha, v_end_offset = palette["vignette"][1]

    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">
  <defs>
    <linearGradient id="sky" x1="0" y1="0" x2="1" y2="1">
{sky_stops}
    </linearGradient>
    <radialGradient id="glowPink" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="{palette["nebula_pink"]}" stop-opacity="{pink_inner}"/>
      <stop offset="45%" stop-color="{palette["nebula_pink"]}" stop-opacity="{pink_outer}"/>
      <stop offset="100%" stop-color="{palette["nebula_pink"]}" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="glowViolet" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="{palette["nebula_violet"]}" stop-opacity="{violet_inner}"/>
      <stop offset="50%" stop-color="{palette["nebula_violet"]}" stop-opacity="{violet_outer}"/>
      <stop offset="100%" stop-color="{palette["nebula_violet"]}" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="glowCyan" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="{palette["nebula_cyan"]}" stop-opacity="{cyan_inner}"/>
      <stop offset="100%" stop-color="{palette["nebula_cyan"]}" stop-opacity="{cyan_outer}"/>
    </radialGradient>
    <linearGradient id="streak" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="{streak_a[0]}" stop-opacity="{streak_a[1]}"/>
      <stop offset="50%" stop-color="{streak_b[0]}" stop-opacity="{streak_b[1]}"/>
      <stop offset="100%" stop-color="{streak_c[0]}" stop-opacity="{streak_c[1]}"/>
    </linearGradient>
    <radialGradient id="vignette" cx="50%" cy="45%" r="75%">
      <stop offset="{v_start_offset}%" stop-color="{v_start_color}" stop-opacity="{v_start_alpha}"/>
      <stop offset="{v_end_offset}%" stop-color="{v_end_color}" stop-opacity="{v_end_alpha}"/>
    </radialGradient>
    <filter id="soft" x="-50%" y="-50%" width="200%" height="200%">
      <feGaussianBlur stdDeviation="28"/>
    </filter>
    <filter id="softSmall" x="-50%" y="-50%" width="200%" height="200%">
      <feGaussianBlur stdDeviation="10"/>
    </filter>
  </defs>

  <rect width="{width}" height="{height}" fill="url(#sky)"/>

  <!-- nebulosas -->
  <ellipse cx="{width * 0.198:.0f}" cy="{height * 0.704:.0f}" rx="{width * 0.323:.0f}" ry="{height * 0.481:.0f}" fill="url(#glowViolet)" filter="url(#soft)"/>
  <ellipse cx="{width * 0.792:.0f}" cy="{height * 0.278:.0f}" rx="{width * 0.292:.0f}" ry="{height * 0.444:.0f}" fill="url(#glowPink)" filter="url(#soft)"/>
  <ellipse cx="{width * 0.615:.0f}" cy="{height * 0.889:.0f}" rx="{width * 0.219:.0f}" ry="{height * 0.278:.0f}" fill="url(#glowCyan)" filter="url(#soft)"/>

  <!-- rayo diagonal -->
  <g transform="rotate(-24 {width / 2:.0f} {height / 2:.0f})">
    <rect x="{width * 0.156:.0f}" y="{height * 0.435:.0f}" width="{width * 0.781:.0f}" height="3" fill="url(#streak)" filter="url(#softSmall)"/>
    <rect x="{width * 0.219:.0f}" y="{height * 0.463:.0f}" width="{width * 0.625:.0f}" height="1.4" fill="url(#streak)" opacity="0.7"/>
    <rect x="{width * 0.292:.0f}" y="{height * 0.407:.0f}" width="{width * 0.469:.0f}" height="1" fill="url(#streak)" opacity="0.5"/>
  </g>

  <!-- campo de estrellas -->
  {stars(palette, width, height)}

  <!-- lucero principal con órbita -->
  <circle cx="{width * 0.693:.0f}" cy="{height * 0.307:.0f}" r="120" fill="url(#glowPink)" filter="url(#soft)"/>
  <circle cx="{width * 0.693:.0f}" cy="{height * 0.307:.0f}" r="34" fill="{palette["main_core"]}" opacity="0.95"/>
  <circle cx="{width * 0.693:.0f}" cy="{height * 0.307:.0f}" r="34" fill="url(#glowPink)"/>
  {orbit(width * 0.693, height * 0.307, 130, 42, -18, palette["orbit"][0], 1.4, orbit_inner)}
  {orbit(width * 0.693, height * 0.307, 168, 54, -18, palette["orbit"][1], 0.9, orbit_outer)}

  <!-- segundo lucero -->
  <circle cx="{width * 0.245:.0f}" cy="{height * 0.278:.0f}" r="90" fill="url(#glowCyan)" filter="url(#soft)"/>
  <circle cx="{width * 0.245:.0f}" cy="{height * 0.278:.0f}" r="12" fill="{palette["secondary_core"]}" opacity="0.9"/>
  {orbit(width * 0.245, height * 0.278, 96, 30, 22, palette["secondary_orbit"], 1, 0.35)}

  <rect width="{width}" height="{height}" fill="url(#vignette)"/>
</svg>
'''


def main() -> int:
    parser = argparse.ArgumentParser(description="Genera el fondo de Nova SDDM.")
    parser.add_argument("--light", action="store_true", help="genera la variante clara")
    parser.add_argument("--width", type=int, default=1920)
    parser.add_argument("--height", type=int, default=1080)
    args = parser.parse_args()

    palette = LIGHT if args.light else DARK
    name = "background-light" if args.light else "background"
    random.seed(20261202)

    svg_path = ASSETS / f"{name}.svg"
    png_path = ASSETS / f"{name}.png"
    svg_path.write_text(build_svg(palette, args.width, args.height), encoding="utf-8")
    print(f"escrito {svg_path}")

    rsvg = shutil.which("rsvg-convert")
    if not rsvg:
        print("rsvg-convert no está instalado; dejo solo el SVG. (pacman -S librsvg)", file=sys.stderr)
        return 1

    subprocess.run([rsvg, "-w", str(args.width), "-h", str(args.height), "-o", str(png_path), str(svg_path)], check=True)
    print(f"escrito {png_path} ({png_path.stat().st_size // 1024} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
