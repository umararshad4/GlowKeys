"""Verify the public gallery matches the presets bundled with the app."""
import json
from pathlib import Path

site = Path("site")
themes = json.loads((site / "themes.json").read_text())
assert len(set(t["category"] for t in themes)) == 6
for index, theme in enumerate(themes):
    still = (site / f"previews/{index}.png").read_bytes()
    clip = (site / f"previews/{index}.mp4").read_bytes()
    assert still[:4] == b"\x89PNG" and len(still) > 1000, theme["name"]
    assert clip[4:8] == b"ftyp" and len(clip) > 1000, theme["name"]
    assert still == Path(f"build/GlowKeys.app/Contents/Resources/{index}.png").read_bytes()
print(f"PASS {len(themes)} gallery videos and bundled stills")
