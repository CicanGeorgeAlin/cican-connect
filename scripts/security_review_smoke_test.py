#!/usr/bin/env python3
"""Static guard for the CICAN CONNECT platform security architecture review."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
review_path = ROOT / "PLATFORM_SECURITY_ARCHITECTURE_REVIEW.md"
assert review_path.is_file(), "platform security architecture review exists"
review = review_path.read_text(encoding="utf-8")
required = [
    "NO-GO for live provider/customer data",
    "Trust boundaries",
    "Priority findings and risk register",
    "SECURITY DEFINER",
    "Supabase Auth",
    "immutable package",
    "backup/export",
    "GitHub Actions",
    "Verification plan — synthetic tests still required",
    "No SQL was run",
    "No live Supabase API/RLS/Auth/storage test was performed",
    "Final Stage 35 decision: NO-GO",
]
for phrase in required:
    assert phrase.lower() in review.lower(), f"missing review requirement: {phrase}"
assert "CVSS" not in review or "not CVSS scores" in review, "do not invent CVSS scoring"
assert "GDPR compliance claim" in review or "No legal compliance, GDPR compliance" in review
assert "No SQL was run" in review
print("CICAN CONNECT platform security review smoke checks passed.")
