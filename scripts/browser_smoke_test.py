#!/usr/bin/env python3
"""Real-browser smoke checks for the CICAN CONNECT static Pages artifact.

Requires Playwright and a Chromium browser installed by the GitHub Actions job.
Only the generated static artifact is served; no backend or external data is used.
"""
from pathlib import Path
from urllib.parse import urlparse
import sys
from playwright.sync_api import sync_playwright

BASE = sys.argv[1].rstrip("/") + "/"
PAGES = [
    "index.html",
    "directory.html",
    "provider-profile-preview.html",
    "provider-workflow-preview.html",
    "provider-service-editor-preview.html",
]
errors = []

def check(condition, message):
    if not condition:
        raise AssertionError(message)
    print("PASS  " + message)

with sync_playwright() as p:
    browser = p.chromium.launch()
    for viewport in [{"width": 1365, "height": 900}, {"width": 390, "height": 844}]:
        for filename in PAGES:
            page = browser.new_page(viewport=viewport)
            page_errors = []
            page.on("pageerror", lambda error: page_errors.append(str(error)))
            response = page.goto(BASE + filename, wait_until="networkidle")
            check(response is not None and response.status == 200, f"{filename} loads at {viewport['width']}px")
            check(bool(page.title().strip()), f"{filename} has a document title")
            check(page.locator("html").get_attribute("lang") == "en-IE", f"{filename} declares en-IE")

            # Accessibility checks run against the exact built artifact in Chromium.
            axe_path = Path("node_modules/axe-core/axe.min.js").resolve()
            check(axe_path.is_file(), "pinned axe-core accessibility engine is installed")
            page.add_script_tag(path=str(axe_path))
            audit = page.evaluate("""async () => {
              const result = await axe.run(document, {
                runOnly: { type: "tag", values: ["wcag2a", "wcag2aa", "wcag21a", "wcag21aa", "best-practice"] }
              });
              return result.violations.map(v => ({
                id: v.id, impact: v.impact, help: v.help,
                nodes: v.nodes.map(n => ({ target: n.target, summary: n.failureSummary }))
              }));
            }""")
            serious = [v for v in audit if v["impact"] in ("critical", "serious")]
            if serious:
                for violation in serious:
                    print("ACCESSIBILITY VIOLATION " + filename + ": " + str(violation))
            check(not serious, f"{filename} has no critical or serious axe-core accessibility violations")

            # Visible keyboard focus must move through real interactive controls.
            page.keyboard.press("Tab")
            focus = page.evaluate("""() => {
              const el = document.activeElement;
              if (!el || el === document.body || el === document.documentElement) return null;
              const style = getComputedStyle(el);
              const rect = el.getBoundingClientRect();
              return {
                tag: el.tagName,
                visible: rect.width > 0 && rect.height > 0 && style.visibility !== "hidden" && style.display !== "none",
                outlineStyle: style.outlineStyle,
                outlineWidth: style.outlineWidth,
                boxShadow: style.boxShadow,
                name: (el.innerText || el.getAttribute("aria-label") || el.getAttribute("title") || el.getAttribute("placeholder") || "").trim()
              };
            }""")
            check(bool(focus and focus["visible"]), f"{filename} keyboard Tab reaches a visible control")
            if focus:
                has_focus_style = (focus["outlineStyle"] not in ("none", "") and focus["outlineWidth"] not in ("0px", "0")) or focus["boxShadow"] != "none"
                check(has_focus_style, f"{filename} first keyboard-focused control has a visible focus treatment")
            overflow = page.evaluate("document.documentElement.scrollWidth > document.documentElement.clientWidth")
            check(not overflow, f"{filename} has no horizontal page overflow at {viewport['width']}px")

            # Validate same-site links and fragment targets without navigating away.
            links = page.locator("a[href]").evaluate_all("""els => els.map(a => ({
              href: a.getAttribute('href'), target: a.getAttribute('target')
            }))""")
            for link in links:
                href = link["href"] or ""
                if href.startswith("#") and len(href) > 1:
                    check(page.locator("#" + href[1:]).count() > 0, f"{filename} fragment target {href} exists")
                elif href and not href.startswith(("http://", "https://", "mailto:", "tel:", "javascript:")):
                    local = href.split("#", 1)[0].split("?", 1)[0]
                    if local:
                        check((Path("_site") / local).is_file(), f"{filename} local link {local} exists")

            if filename == "index.html":
                page.locator("#serviceSearch").fill("gardener")
                page.locator("#searchForm button[type=submit]").click()
                check("Gardens & outdoor services" in page.locator("#searchResult").inner_text(),
                      "homepage gardener search finds the gardens category")
                check(page.locator('.cat[aria-current="true"]').count() >= 1,
                      "homepage search marks a matching category accessibly")
                page.locator("#serviceSearch").fill("no-such-service-xyz")
                page.locator("#searchForm button[type=submit]").click()
                check("No matching launch category" in page.locator("#searchResult").inner_text(),
                      "homepage search explains an unmatched term")
                page.locator("#serviceSearch").fill("Sparky")
                page.locator("#searchForm button[type=submit]").click()
                check("Building & skilled trades" in page.locator("#searchResult").inner_text(),
                      "homepage search resolves the sparky alias")
                check(page.locator('.cat[aria-current="true"]').count() == 1,
                      "homepage alias search highlights exactly one matching category")
                page.locator("#serviceSearch").fill("plumber")
                page.locator("#searchForm button[type=submit]").click()
                check("Building & skilled trades" in page.locator("#searchResult").inner_text(),
                      "homepage search resolves plumber to the trades category")
                alias_cases = [
                    ("roofer", "Building & skilled trades"),
                    ("cleaner", "Cleaning & maintenance"),
                    ("movers", "Moving & transport"),
                    ("mechanic", "Vehicle services"),
                    ("accountant", "Business & digital services"),
                    ("photographer", "Events & creative services"),
                ]
                for query, expected_category in alias_cases:
                    page.locator("#serviceSearch").fill(query)
                    page.locator("#searchForm button[type=submit]").click()
                    check(expected_category in page.locator("#searchResult").inner_text(),
                          f"homepage alias {query} resolves to {expected_category}")
                page.locator("#serviceSearch").fill("GARDENER")
                page.locator("#searchForm button[type=submit]").click()
                check("Gardens & outdoor services" in page.locator("#searchResult").inner_text(),
                      "homepage search is case-insensitive")
                page.locator("#serviceSearch").fill("bike repair")
                page.locator("#searchForm button[type=submit]").click()
                check("Vehicle services" in page.locator("#searchResult").inner_text(),
                      "homepage search resolves a multi-word vehicle-service alias")
                page.locator("#serviceSearch").fill("landscaper")
                page.locator("#searchForm button[type=submit]").click()
                check("Gardens & outdoor services" in page.locator("#searchResult").inner_text(),
                      "homepage search resolves landscaper to outdoor services")
                page.locator("#serviceSearch").fill("  garden   maintenance  ")
                page.locator("#searchForm button[type=submit]").click()
                check("Gardens & outdoor services" in page.locator("#searchResult").inner_text(),
                      "homepage search collapses repeated and surrounding whitespace")
                page.locator("#serviceSearch").fill("plumbing / heating")
                page.locator("#searchForm button[type=submit]").click()
                check("Building & skilled trades" in page.locator("#searchResult").inner_text(),
                      "homepage search normalizes punctuation between service terms")
                page.locator("#serviceSearch").fill("électrician")
                page.locator("#searchForm button[type=submit]").click()
                check("Building & skilled trades" in page.locator("#searchResult").inner_text(),
                      "homepage search ignores diacritics in service terms")
                page.locator("#serviceSearch").fill("   ")
                page.locator("#searchForm button[type=submit]").click()
                check("Type a service to search" in page.locator("#searchResult").inner_text(),
                      "homepage search gives guidance for a blank query")
                page.locator("#categoryGrid .cat").filter(has_text="Vehicle services").click()
                check("Vehicle services" in page.locator("#searchResult").inner_text(),
                      "homepage category cards can be selected directly")
            elif filename == "directory.html":
                page.locator("#directoryForm button[type=submit]").click()
                check(not page.locator("#directoryStatus").evaluate("(el) => el.classList.contains('visible')"),
                      "directory does not show results when required filters are missing")
                check(not page.locator("#service").evaluate("(el) => el.checkValidity()"),
                      "directory service selection is required")
                page.locator("#service").select_option(label="Cleaning & maintenance")
                page.locator("#area").select_option(label="Dublin City")
                page.locator("#directoryForm button[type=submit]").click()
                check("No approved listings published yet." in page.locator("#statusTitle").inner_text(),
                      "directory filter displays honest empty-state result")
                check("You selected Cleaning & maintenance in Dublin City." in page.locator("#statusText").inner_text(),
                      "directory empty state reflects selected service and area")
                check("not connected to a provider database" in page.locator("#statusText").inner_text(),
                      "directory clearly discloses that results are not live")
                page.locator("#area").select_option(label="Fingal")
                page.locator("#directoryForm button[type=submit]").click()
                check("Cleaning & maintenance in Fingal" in page.locator("#statusText").inner_text(),
                      "directory updates its result for a changed area")
                page.locator("#service").select_option(label="Garden maintenance")
                page.locator("#area").select_option(label="South Dublin")
                page.locator("#directoryForm button[type=submit]").click()
                check("Garden maintenance in South Dublin" in page.locator("#statusText").inner_text(),
                      "directory supports a second service and Dublin area combination")
            elif filename == "provider-service-editor-preview.html":
                check(page.locator("#serviceList .service-option").count() == 73,
                      "service editor renders all 73 controlled services")
                first = page.locator("#serviceList input[type=radio]").first
                first.check()
                check(page.locator("#selectedTitle").inner_text() != "Select a service above",
                      "service editor selection updates the selected service")
                check(page.locator("#addService").is_enabled(),
                      "service editor enables draft action after a valid selection")
                # Exercise price validation, local draft lifecycle and explicit area selection.
                dialogs = []
                page.on("dialog", lambda dialog: (dialogs.append(dialog.message), dialog.accept()))
                page.locator("#priceType").select_option("fixed")
                page.locator("#addService").click()
                check(bool(dialogs) and "amount" in dialogs[-1].lower(),
                      "service editor rejects a priced declaration without amount and unit")
                page.locator("#amount").fill("85")
                page.locator("#unit").fill("per hour")
                page.locator("#description").fill("Synthetic browser-test description.")
                page.locator("#addService").click()
                check(page.locator("#draftCount").inner_text() == "1",
                      "service editor adds a valid service to the temporary draft")
                check(page.locator("#draftItems .draft").count() == 1,
                      "service editor displays the newly added draft service")
                page.locator("#serviceList input[type=radio]").nth(1).check()
                first.check()
                check(page.locator("#addService").is_disabled(),
                      "service editor re-selects an existing draft and prevents adding it twice")
                page.locator(".area input[value='dublin_city']").check()
                check("Dublin City" in page.locator("#areaSummary").inner_text(),
                      "service editor reflects explicitly selected coverage")
                page.locator("#reviewDraft").click()
                check("Nothing has been saved or submitted" in page.locator("#reviewStatus").inner_text(),
                      "service editor review message confirms the draft is not submitted")
                page.locator("#draftItems button[data-remove]").click()
                check(page.locator("#draftCount").inner_text() == "0",
                      "service editor removes a draft entry and updates the count")

            check(not page_errors, f"{filename} has no uncaught JavaScript errors")
            page.close()
    browser.close()

print("CICAN CONNECT browser smoke tests passed.")
