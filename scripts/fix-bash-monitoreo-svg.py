#!/usr/bin/env python3
"""Reencamina el retorno del ciclo de monitoreo para que entre por arriba."""

from __future__ import annotations

import re
import sys
from pathlib import Path


def node_box(svg: str, node_prefix: str) -> tuple[float, float, float, float]:
    match = re.search(
        rf'id="my-svg-flowchart-{re.escape(node_prefix)}-\d+"[^>]*transform="translate\(([^,]+),\s*([^)]+)\)">'
        rf'<rect[^>]*x="([^"]+)" y="([^"]+)" width="([^"]+)" height="([^"]+)"',
        svg,
    )
    if not match:
        raise SystemExit(f"No se encontro el nodo {node_prefix} en el SVG de monitoreo.")
    cx, cy, x, y, width, height = (float(value) for value in match.groups())
    left = cx + x
    top = cy + y
    return left, top, left + width, top + height


def main() -> None:
    path = Path(sys.argv[1])
    svg = path.read_text()
    _ciclo_left, ciclo_top, ciclo_right, _ciclo_bottom = node_box(svg, "ciclo")
    _espera_left, espera_top, espera_right, espera_bottom = node_box(svg, "espera")

    edge = re.search(r'(<path d=")([^"]+)("[^>]*id="L_espera_ciclo_0")', svg)
    if not edge:
        raise SystemExit("No se encontro el conector de retorno del monitoreo.")

    start_x = espera_right
    start_y = (espera_top + espera_bottom) / 2
    rail_x = max(espera_right, ciclo_right) + 18
    entry_x = ciclo_right - 36
    entry_y = ciclo_top
    top_y = ciclo_top - 22
    new_path = (
        f"M{start_x:.3f},{start_y:.3f}"
        f"L{rail_x:.3f},{start_y:.3f}"
        f"L{rail_x:.3f},{top_y:.3f}"
        f"L{entry_x:.3f},{top_y:.3f}"
        f"L{entry_x:.3f},{entry_y:.3f}"
    )
    svg = svg[: edge.start(2)] + new_path + svg[edge.end(2) :]

    view = re.search(r'viewBox="([^"]+)"', svg)
    if not view:
        raise SystemExit("El SVG de monitoreo no tiene viewBox.")
    min_x, min_y, width, height = (float(value) for value in view.group(1).split())
    needed_right = rail_x + 16
    current_right = min_x + width
    if needed_right > current_right:
        width += needed_right - current_right
        svg = svg[: view.start(1)] + f"{min_x} {min_y} {width} {height}" + svg[view.end(1) :]
        svg = re.sub(
            r"max-width:\s*[0-9.]+px",
            f"max-width: {width}px",
            svg,
            count=1,
        )

    path.write_text(svg)


if __name__ == "__main__":
    main()
