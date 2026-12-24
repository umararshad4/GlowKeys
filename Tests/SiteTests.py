"""Verify the public gallery matches the presets bundled with the app."""
import json
from pathlib import Path

site = Path("site")
themes = json.loads((site / "themes.json").read_text())
assert len(themes) == 48, "Expected 48 themes"
assert len(set(t["name"] for t in themes)) == len(themes), "Theme names must be unique"
assert len(set(t["category"] for t in themes)) == 10, "Expected ten categories"
scenes = {
    "dragon", "phoenix", "whale", "jellyfish", "jungle", "desert", "earth", "planets",
    "aurora", "waves", "fireflies", "meteors", "orbit", "rain", "pulse",
}
assert set(t["scene"] for t in themes) == scenes, "Every scene needs at least one theme"
for category, count in {"Animals": 12, "Jungle": 3, "Desert": 3, "Earth": 3}.items():
    assert sum(t["category"] == category for t in themes) == count, category
for index, theme in enumerate(themes):
    still = (site / f"previews/{index}.png").read_bytes()
    clip = (site / f"previews/{index}.mp4").read_bytes()
    assert still[:4] == b"\x89PNG" and len(still) > 1000, theme["name"]
    assert clip[4:8] == b"ftyp" and len(clip) > 1000, theme["name"]
    assert still == Path(f"build/GlowKeys.app/Contents/Resources/{index}.png").read_bytes()
previews = site / "previews"
assert len(list(previews.glob("*.png"))) == len(themes), "Stale preview stills"
assert len(list(previews.glob("*.mp4"))) == len(themes), "Stale preview clips"
print(f"PASS {len(themes)} gallery videos and bundled stills across 10 categories")

version = Path("VERSION").read_text().strip()
html = (site / "index.html").read_text()
releases = "https://github.com/umararshad4/GlowKeys/releases"
download = f"{releases}/download/v{version}/GlowKeys-{version}-arm64.zip"
assert html.count(f'href="{download}"') == 2, "Check both download buttons"
assert f'href="{releases}/tag/v{version}"' in html, "Missing release notes link"
assert f"GlowKeys v{version}" in html, "Incorrect version label"
assert f"Explore {len(themes)} animated themes" in html, "Incorrect theme count in description"
assert f"Show all {len(themes)} themes" in html, "Incorrect theme count on the show-all button"
print(f"PASS website download links, theme counts and release notes for v{version}")
