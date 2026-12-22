"""Move pending notes to a dated release. Does not commit, tag or publish."""
import datetime
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parents[1]
version = root / "VERSION"
log = root / "CHANGELOG.md"
levels = ["major", "minor", "patch"]
if len(sys.argv) != 2 or sys.argv[1] not in levels:
    sys.exit("Usage: python3 scripts/prepare.py major|minor|patch")
previous = version.read_text().strip()
parts = [int(item) for item in previous.split(".")]
index = levels.index(sys.argv[1])
parts[index] += 1
parts[index + 1:] = [0] * (2 - index)
new = ".".join(map(str, parts))
text = log.read_text()
header = "## Unreleased\n"
if text.count(header) != 1 or f"## {new} " in text:
    sys.exit("Check Unreleased and the proposed version in CHANGELOG.md")
pending = text.split(header, 1)[1].split("\n## ", 1)[0]
if not re.search(r"^- \S", pending, re.M):
    sys.exit("Add a bullet under Unreleased before preparing a release")
date = datetime.datetime.now(datetime.timezone.utc).date()
site = root / "site" / "index.html"
html = site.read_text()
for pattern, count in [
    ("releases/download/v{v}/GlowKeys-{v}-arm64.zip", 2),
    ('releases/tag/v{v}"', 1),
    ("GlowKeys v{v} ↗", 1),
]:
    old = pattern.format(v=previous)
    if html.count(old) != count:
        sys.exit(f"Check the website before bumping {old}")
    html = html.replace(old, pattern.format(v=new))
site.write_text(html)
log.write_text(text.replace(header, f"{header}\n## {new} — {date}\n", 1))
version.write_text(new + "\n")
print(f"Prepared v{new}. Review the diff and run scripts/release.sh v{new}")
