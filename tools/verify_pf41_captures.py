#!/usr/bin/env python3
"""Verify the PF41 viewport evidence without treating headless metrics as images."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image


def verify(root: Path) -> dict:
    records = []
    scenarios = (
        ("canopies", "pf41_canopy_scene.json"),
        ("residents", "pf41_resident_routes_scene.json"),
    )
    for width in (640, 780):
        for scenario, report_name in scenarios:
            folder = root / f"pf41-{scenario}-{width}x360"
            report = json.loads((folder / report_name).read_text())
            assert report.get("rendered") is True, (folder, "viewport not rendered")
            assert report.get("failures") == [], (folder, report.get("failures"))
            assert isinstance(report.get("checks"), int) and report["checks"] > 0, folder
            assert isinstance(report.get("cases"), list) and report["cases"], folder
            names = report.get("images")
            assert isinstance(names, list) and names, (folder, "no images declared")
            assert len(names) == len(set(names)), (folder, "duplicate image declaration")
            declared = set()
            for name in names:
                relative = Path(name)
                assert not relative.is_absolute() and ".." not in relative.parts, name
                image = folder / relative
                assert image.suffix.lower() == ".png" and image.is_file(), image
                declared.add(image.resolve())
                with Image.open(image) as opened:
                    opened.load()
                    assert opened.size == (width, 360), (image, opened.size)
                    assert len(opened.getcolors(maxcolors=width * 360 + 1)) > 30, image
                records.append({
                    "file": str(image.relative_to(root)),
                    "bytes": image.stat().st_size,
                    "sha256": hashlib.sha256(image.read_bytes()).hexdigest(),
                    "width": width,
                    "height": 360,
                })
            actual = {path.resolve() for path in folder.rglob("*.png")}
            assert actual == declared, (folder, "unreported or missing PNG", actual ^ declared)
            if scenario == "residents":
                assert report.get("resident_positions_forced") is False, folder
                assert report.get("resident_routes_forced") is False, folder
                assert report.get("hero_camera_staged") is True, folder
            else:
                assert report.get("negative") is False, folder
                assert report.get("other_actors_hidden") is False, folder
                assert report.get("visibility_threshold") == 0.5, folder
                for case in report["cases"]:
                    before = case["baseline_viewport"]
                    after = case["corrected_viewport"]
                    assert before.get("valid") is True and before["visibility"] < 0.5, case
                    assert after.get("valid") is True and after["visibility"] >= 0.5, case
    return {
        "viewport_widths": [640, 780],
        "viewport_height": 360,
        "scenarios": [name for name, _ in scenarios],
        "physical_device_tested": False,
        "human_art_approval": False,
        "images": records,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path)
    args = parser.parse_args()
    result = verify(args.root)
    (args.root / "pf41-captures-verification.json").write_text(
        json.dumps(result, indent=2) + "\n"
    )
    print("PF41_CAPTURE_FILES_OK", len(result["images"]))


if __name__ == "__main__":
    main()
