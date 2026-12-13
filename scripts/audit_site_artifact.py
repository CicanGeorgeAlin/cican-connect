#!/usr/bin/env python3
"""Verify the Pages artifact contains only approved public site files."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SITE = ROOT / "_site"
ALLOWLIST = {
    "index.html",
    "directory.html",
    "provider-profile-preview.html",
    "provider-workflow-preview.html",
    "provider-service-editor-preview.html",
    "404.html",
    "favicon.svg",
    "robots.txt",
    "sitemap.xml",
}
FORBIDDEN_SUFFIXES = {".md", ".sql", ".py", ".yml", ".yaml", ".json", ".toml", ".env", ".pem", ".key"}
if not SITE.is_dir():
    raise SystemExit("Pages artifact directory _site/ is missing")
entries = list(SITE.iterdir())
if any(p.is_symlink() or not p.is_file() for p in entries):
    raise SystemExit("Pages artifact contains a symlink or non-file entry")
names = {p.name for p in entries}
if names != ALLOWLIST:
    raise SystemExit(f"Artifact contents differ from allowlist: extra={names-ALLOWLIST}, missing={ALLOWLIST-names}")
for path in entries:
    if path.suffix.lower() in FORBIDDEN_SUFFIXES or path.name.startswith("."):
        raise SystemExit(f"Forbidden file type/name in Pages artifact: {path.name}")
for required in ("index.html", "404.html", "robots.txt", "sitemap.xml"):
    if not (SITE / required).is_file():
        raise SystemExit(f"Required public site file missing: {required}")
print(f"PASS: artifact contains exactly {len(ALLOWLIST)} allowlisted public files and no source, SQL, scripts or hidden files.")
