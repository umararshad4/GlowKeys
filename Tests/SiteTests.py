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

version = Path("VERSION").read_text().strip()
html = (site / "index.html").read_text()
releases = "https://github.com/umararshad4/GlowKeys/releases"
download = f"{releases}/download/v{version}/GlowKeys-{version}-arm64.zip"
assert html.count(f'href="{download}"') == 2, "Check both download buttons"
assert f'href="{releases}/tag/v{version}"' in html, "Missing release notes link"
assert f"GlowKeys v{version}" in html, "Incorrect version label"
print(f"PASS website download links and release notes for v{version}")
