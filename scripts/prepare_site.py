#!/usr/bin/env python3
"""Build a minimal allowlisted GitHub Pages artifact for CICAN CONNECT."""
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "_site"
ALLOWLIST = (
    "index.html",
    "directory.html",
    "provider-profile-preview.html",
    "provider-workflow-preview.html",
    "provider-service-editor-preview.html",
    "404.html",
    "favicon.svg",
    "robots.txt",
    "sitemap.xml",
)

def main():
    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    OUTPUT.mkdir()
    for name in ALLOWLIST:
        source = ROOT / name
        if not source.is_file() or source.is_symlink():
            raise SystemExit(f"Refusing to publish missing, non-file or symlink: {name}")
        shutil.copyfile(source, OUTPUT / name)
    actual = {p.name for p in OUTPUT.iterdir()}
    expected = set(ALLOWLIST)
    if actual != expected:
        raise SystemExit(f"Artifact allowlist mismatch: extra={actual-expected}, missing={expected-actual}")
    print(f"Prepared {len(ALLOWLIST)} explicitly allowlisted website files in _site/")

if __name__ == "__main__":
    main()
