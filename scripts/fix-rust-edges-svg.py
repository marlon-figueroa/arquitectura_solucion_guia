#!/usr/bin/env python3
"""Saca del borde inferior los conectores que Mermaid deja debajo del cuadro."""

from __future__ import annotations

import re
import sys
from pathlib import Path


def node_geom(svg: str, name: str) -> tuple[float, float, float, float, float, float] | None:
    match = re.search(
        rf'id="my-svg-flowchart-{re.escape(name)}-\d+"[^>]*transform="translate\(([^,]+),\s*([^)]+)\)">(.*?)(?=<g class="node |</g></g></g>)',
        svg,
        flags=re.S,
    )
    if not match:
        return None
    cx, cy = float(match.group(1)), float(match.group(2))
    body = match.group(3)
    rect = re.search(
        r'<rect[^>]*x="([^"]+)" y="([^"]+)" width="([^"]+)" height="([^"]+)"',
        body,
    )
    if rect:
        x, y, width, height = (float(value) for value in rect.groups())
        left, top = cx + x, cy + y
        return left, top, left + width, top + height, cx, cy
    circle = re.search(r'<circle[^>]*r="([^"]+)"', body)
    if circle:
        radius = float(circle.group(1))
        return cx - radius, cy - radius, cx + radius, cy + radius, cx, cy
    polygon = re.search(r'<polygon[^>]*points="([^"]+)"', body)
    if polygon:
        nums = [float(value) for value in re.findall(r"-?\d+(?:\.\d+)?", polygon.group(1))]
        xs, ys = nums[0::2], nums[1::2]
        half_w = (max(xs) - min(xs)) / 2
        half_h = (max(ys) - min(ys)) / 2
        return cx - half_w, cy - half_h, cx + half_w, cy + half_h, cx, cy
    return None


def path_points(d: str) -> list[tuple[float, float]]:
    nums = [float(value) for value in re.findall(r"-?\d+(?:\.\d+)?", d)]
    return list(zip(nums[0::2], nums[1::2]))


def reroute(svg: str) -> str:
    edges = list(re.finditer(r'(<path d=")([^"]+)("[^>]*id="[^"]*?(L_([A-Za-z0-9]+)_([A-Za-z0-9]+)_\d+)")', svg))
    # replace from the end so offsets stay valid
    for edge in reversed(edges):
        d = edge.group(2)
        source, target = edge.group(5), edge.group(6)
        src = node_geom(svg, source)
        dst = node_geom(svg, target)
        if not src or not dst:
            continue
        src_left, src_top, src_right, src_bottom, src_cx, _src_cy = src
        _dst_left, dst_top, _dst_right, _dst_bottom, dst_cx, _dst_cy = dst
        # only rectangles: a circle or diamond does not have a flat underside
        if abs((src_right - src_left) - (src_bottom - src_top)) < 1 and src_bottom - src_top < 50:
            # likely a circle; skip if the node body has a circle and no wide rect
            node = re.search(
                rf'id="my-svg-flowchart-{re.escape(source)}-\d+"[^>]*>.*?(?=<g class="node |</g></g></g>)',
                svg,
                flags=re.S,
            )
            if node and "<rect" not in node.group(0):
                continue
        pts = path_points(d)
        if len(pts) < 2:
            continue
        (x1, y1), (x2, y2) = pts[0], pts[1]
        starts_on_bottom = abs(y1 - src_bottom) <= 1.5 and src_left - 1 <= x1 <= src_right + 1
        leaves_sideways = abs(y1 - y2) <= 0.8 and abs(x1 - x2) > 2
        if not (starts_on_bottom and leaves_sideways):
            continue
        mid_y = (src_bottom + dst_top) / 2
        new_d = (
            f"M{src_cx:.3f},{src_bottom:.3f}"
            f"L{src_cx:.3f},{mid_y:.3f}"
            f"L{dst_cx:.3f},{mid_y:.3f}"
            f"L{dst_cx:.3f},{dst_top:.3f}"
        )
        svg = svg[: edge.start(2)] + new_d + svg[edge.end(2) :]
    return svg


def main() -> None:
    for raw in sys.argv[1:]:
        path = Path(raw)
        path.write_text(reroute(path.read_text()))


if __name__ == "__main__":
    main()
