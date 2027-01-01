#!/usr/bin/env python3
"""Reencamina un retorno de ciclo para que entre por arriba del nodo destino."""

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
        raise SystemExit(f"No se encontro el nodo {node_prefix}.")
    cx, cy, x, y, width, height = (float(value) for value in match.groups())
    left = cx + x
    top = cy + y
    return left, top, left + width, top + height


def main() -> None:
    path = Path(sys.argv[1])
    edge_id = sys.argv[2]
    source_prefix = sys.argv[3]
    target_prefix = sys.argv[4]
    side = sys.argv[5] if len(sys.argv) > 5 else "right"
    svg = path.read_text()

    target_left, target_top, target_right, _target_bottom = node_box(svg, target_prefix)
    source_left, source_top, source_right, source_bottom = node_box(svg, source_prefix)

    edge = re.search(rf'(<path d=")([^"]+)("[^>]*id="{re.escape(edge_id)}")', svg)
    if not edge:
        raise SystemExit(f"No se encontro el conector {edge_id}.")

    start_y = (source_top + source_bottom) / 2
    top_y = target_top - 22
    entry_y = target_top
    if side == "left":
        start_x = source_left
        rail_x = min(source_left, target_left) - 18
        entry_x = target_left + 36
    else:
        start_x = source_right
        rail_x = max(source_right, target_right) + 18
        entry_x = target_right - 36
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
        raise SystemExit("El SVG no tiene viewBox.")
    min_x, min_y, width, height = (float(value) for value in view.group(1).split())
    if side == "left":
        needed_left = rail_x - 16
        if needed_left < min_x:
            width += min_x - needed_left
            min_x = needed_left
    else:
        needed_right = rail_x + 16
        current_right = min_x + width
        if needed_right > current_right:
            width += needed_right - current_right
    svg = svg[: view.start(1)] + f"{min_x} {min_y} {width} {height}" + svg[view.end(1) :]
    svg = re.sub(r"max-width:\s*[0-9.]+px", f"max-width: {width}px", svg, count=1)

    path.write_text(svg)


if __name__ == "__main__":
    main()
