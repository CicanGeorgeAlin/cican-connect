#!/usr/bin/env python3
"""Dependency-free smoke checks for the CICAN CONNECT static release."""
from html.parser import HTMLParser
from pathlib import Path
import json
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SITE_URL = "https://cicangeorgealin.github.io/cican-connect/"

class SiteParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.internal_links = []
        self.categories = []
        self.meta = {}
        self.links = []
        self.forms = set()
        self.inputs = set()
        self.scripts = []
        self._script_type = None
        self._script_data = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if attrs.get("id"):
            self.ids.add(attrs["id"])
        if tag == "a" and attrs.get("href", "").startswith("#") and len(attrs["href"]) > 1:
            self.internal_links.append(attrs["href"][1:])
        if tag == "button" and attrs.get("class") == "cat":
            self.categories.append(attrs.get("data-name", ""))
        if tag == "meta":
            key = attrs.get("name") or attrs.get("property")
            if key:
                self.meta[key] = attrs.get("content", "")
        if tag == "link":
            self.links.append(attrs)
        if tag == "form" and attrs.get("id"):
            self.forms.add(attrs["id"])
        if tag == "input" and attrs.get("id"):
            self.inputs.add(attrs["id"])
        if tag == "script":
            self._script_type = attrs.get("type")
            self._script_data = []

    def handle_data(self, data):
        if self._script_type:
            self._script_data.append(data)

    def handle_endtag(self, tag):
        if tag == "script" and self._script_type:
            self.scripts.append((self._script_type, "".join(self._script_data)))
            self._script_type = None
            self._script_data = []

def require(condition, message):
    if not condition:
        raise AssertionError(message)
    print(f"PASS  {message}")

def main():
    html_path = ROOT / "index.html"
    require(html_path.is_file(), "homepage file exists")
    html = html_path.read_text(encoding="utf-8")
    parser = SiteParser()
    parser.feed(html)

    require(html.lstrip().lower().startswith("<!doctype html>"), "HTML5 doctype present")
    require('lang="en-IE"' in html, "Irish English document language declared")
    require(len(parser.categories) == 8, "exactly eight launch service categories are present")
    require(all(parser.categories) and len(set(parser.categories)) == 8, "category names are present and unique")
    require("searchForm" in parser.forms and "serviceSearch" in parser.inputs, "service search form and input are present")
    require("addEventListener('submit'" in html, "search form submit handler is present")
    require("prefers-reduced-motion:reduce" in html, "reduced-motion preference is respected")
    require("aria-live=\"polite\"" in html and "role=\"status\"" in html, "search feedback has a live status region")

    canonical = next((x.get("href") for x in parser.links if x.get("rel") == "canonical"), None)
    require(canonical == SITE_URL, "canonical URL matches the published site")
    require(parser.meta.get("description", "").strip(), "search description is present")
    require(parser.meta.get("og:title") and parser.meta.get("og:description"), "Open Graph title and description are present")
    require(parser.meta.get("twitter:card"), "social card metadata is present")
    require(any(x.get("rel") == "icon" and x.get("href") == "favicon.svg" for x in parser.links), "SVG favicon is linked")

    structured = [body for kind, body in parser.scripts if kind == "application/ld+json"]
    require(len(structured) == 1, "one JSON-LD structured-data block is present")
    graph = json.loads(structured[0]).get("@graph", [])
    types = {node.get("@type") for node in graph}
    require({"Organization", "WebSite"}.issubset(types), "Organization and WebSite structured data parse")

    for target in parser.internal_links:
        require(target in parser.ids, f"internal link target exists: #{target}")

    robots = (ROOT / "robots.txt").read_text(encoding="utf-8")
    require("User-agent: *" in robots and "sitemap.xml" in robots, "robots.txt allows crawling and references sitemap")
    sitemap = ET.parse(ROOT / "sitemap.xml").getroot()
    ns = {"s": "http://www.sitemaps.org/schemas/sitemap/0.9"}
    locations = [node.text for node in sitemap.findall("s:url/s:loc", ns)]
    require(SITE_URL in locations, "XML sitemap contains the canonical homepage")
    require((ROOT / "favicon.svg").is_file(), "favicon asset exists")
    require((ROOT / "404.html").is_file(), "branded not-found page exists")

    directory_path = ROOT / "directory.html"
    require(directory_path.is_file(), "directory preview page exists")
    directory_html = directory_path.read_text(encoding="utf-8")
    directory_parser = SiteParser()
    directory_parser.feed(directory_html)
    directory_canonical = next((x.get("href") for x in directory_parser.links if x.get("rel") == "canonical"), None)
    require(directory_canonical == SITE_URL + "directory.html", "directory preview canonical URL is correct")
    require("directoryForm" in directory_parser.forms, "directory preview has an interactive filter form")
    require('id="service"' in directory_html and 'id="area"' in directory_html, "directory preview has service and Dublin area selectors")
    require("No approved listings published yet." in directory_html, "directory preview explains the empty state honestly")
    require("does not send or store your search" in directory_html, "directory preview discloses local-only search behaviour")
    require('href="directory.html"' in html, "homepage links to the directory preview")
    require(SITE_URL + "directory.html" in locations, "XML sitemap includes the directory preview")

    profile_path = ROOT / "provider-profile-preview.html"
    require(profile_path.is_file(), "provider profile preview page exists")
    profile_html = profile_path.read_text(encoding="utf-8")
    profile_parser = SiteParser()
    profile_parser.feed(profile_html)
    profile_canonical = next((x.get("href") for x in profile_parser.links if x.get("rel") == "canonical"), None)
    require(profile_canonical == SITE_URL + "provider-profile-preview.html", "provider profile preview canonical URL is correct")
    require("DEMONSTRATION ONLY" in profile_html and "NOT A REAL BUSINESS" in profile_html, "provider profile is clearly labelled fictional")
    require("Not checked — demo" in profile_html, "provider evidence states are not falsely represented as verified")
    require("cannot be contacted" in profile_html, "fictional provider profile cannot be mistaken for a contactable listing")
    require("provider-profile-preview.html" in directory_html, "directory preview links to provider profile example")
    require(SITE_URL + "provider-profile-preview.html" in locations, "XML sitemap includes the provider profile preview")

    workflow_path = ROOT / "provider-workflow-preview.html"
    require(workflow_path.is_file(), "provider workflow preview page exists")
    workflow_html = workflow_path.read_text(encoding="utf-8")
    workflow_parser = SiteParser()
    workflow_parser.feed(workflow_html)
    workflow_canonical = next((x.get("href") for x in workflow_parser.links if x.get("rel") == "canonical"), None)
    require(workflow_canonical == SITE_URL + "provider-workflow-preview.html", "provider workflow preview canonical URL is correct")
    require("WORKFLOW DEMONSTRATION ONLY" in workflow_html, "provider workflow preview is clearly marked as a demonstration")
    require("NO DATA IS COLLECTED, STORED OR SENT" in workflow_html, "provider workflow preview explicitly disables data collection")
    require("No live applications" in workflow_html and "No applicant information is held here" in workflow_html, "review queue contains no fabricated applicant records")
    require("before accepting real applications" in workflow_html, "provider workflow lists launch safeguards")
    require("provider-workflow-preview.html" in directory_html, "directory preview links to provider workflow example")
    require(SITE_URL + "provider-workflow-preview.html" in locations, "XML sitemap includes the provider workflow preview")
    editor_path = ROOT / "provider-service-editor-preview.html"
    require(editor_path.is_file(), "interactive provider service editor preview exists")
    editor_html = editor_path.read_text(encoding="utf-8")
    editor_parser = SiteParser()
    editor_parser.feed(editor_html)
    editor_canonical = next((x.get("href") for x in editor_parser.links if x.get("rel") == "canonical"), None)
    require(editor_canonical == SITE_URL + "provider-service-editor-preview.html", "service editor canonical URL is correct")
    require("PREVIEW ONLY" in editor_html and "NO DATA IS COLLECTED, STORED OR SENT" in editor_html, "service editor explicitly prevents real submissions")
    require("const services=" in editor_html and "73 services shown" in editor_html, "service editor contains the controlled launch catalogue")
    editor_services = json.loads(editor_html.split("const services=", 1)[1].split(";const categories", 1)[0])
    editor_service_ids = [item["id"] for item in editor_services]
    require(len(editor_services) == 73 and len(set(editor_service_ids)) == 73, "interactive editor contains 73 unique service identifiers")
    require(len({item["categoryId"] for item in editor_services}) == 8, "interactive editor covers all eight launch categories")
    require(all(item["category"] and item["name"] for item in editor_services), "all editor service choices have a category and label")
    require(all(x in editor_html for x in ['value="quote_required"','value="fixed"','value="from"','value="estimate"']), "editor exposes the four documented pricing types")
    require("fetch(" not in editor_html and "localStorage" not in editor_html and "sessionStorage" not in editor_html, "service editor does not transmit or persist draft data")
    require(all(x in editor_html for x in ["dublin_city","dun_laoghaire_rathdown","fingal","south_dublin"]), "service editor exposes only the four controlled Dublin areas")
    require("quote_required" in editor_html and "price_unit" not in editor_html, "service editor distinguishes quote-required and priced declarations")
    require("provider-service-editor-preview.html" in workflow_html, "workflow preview links to interactive service editor")
    require(SITE_URL + "provider-service-editor-preview.html" in locations, "XML sitemap includes the service editor preview")

    schema_path = ROOT / "supabase" / "migrations" / "0001_private_provider_schema.sql"
    require(schema_path.is_file(), "Supabase prototype schema exists")
    schema_sql = schema_path.read_text(encoding="utf-8")
    require("create schema if not exists private" in schema_sql, "private application schema is separated")
    require("revoke all on schema private from public, anon, authenticated, service_role" in schema_sql, "browser and service roles cannot directly access private schema")
    require("enable row level security" in schema_sql and "force row level security" in schema_sql, "private tables enforce row-level security")
    require("grant select on table public.provider_directory to anon, authenticated" in schema_sql, "browser roles can read only the public directory projection")
    require("revoke all on table private.%I from public, anon, authenticated, service_role" in schema_sql and "grant all on table private.%I to service_role" not in schema_sql, "private records have no direct service-role table grants")
    require("price_type text check (price_type in ('fixed','from','estimate','quote_required'))" in schema_sql, "service offerings use explicit price types")
    require("price_currency text not null default 'EUR'" in schema_sql and "price_unit text" in schema_sql, "service pricing declares EUR and a unit")
    require("privacy_notice_acknowledged_at timestamptz" in schema_sql and "provider_terms_accepted_at timestamptz" in schema_sql, "application schema records notice acknowledgement and provider terms acceptance")
    require("private.active_application_documents" in schema_sql and "active_application_documents" in schema_sql.split("foreach t in array array[", 1)[1].split("] loop", 1)[0], "active application document versions are private and server-managed")
    require("private.active_review_policy" in schema_sql and "active_review_policy" in schema_sql.split("foreach t in array array[", 1)[1].split("] loop", 1)[0], "active reviewer policy version is private and server-managed")
    require("grant all on table private.review_events to service_role" not in schema_sql, "service role cannot update or delete audit events through table grants")
    require("SUPABASE_SECURITY_TEST_PLAN.md" in (ROOT / "README.md").read_text(encoding="utf-8"), "README indexes the Supabase security test plan")
    require("SUPABASE_SETUP_RUNBOOK.md" in (ROOT / "README.md").read_text(encoding="utf-8"), "README indexes the Supabase setup runbook")
    setup_runbook = (ROOT / "SUPABASE_SETUP_RUNBOOK.md").read_text(encoding="utf-8")
    require("Disposable development project: `cican-connect-dev`" in setup_runbook and "Migrations: committed to GitHub only; not executed in Supabase." in setup_runbook, "setup runbook records the development project while keeping migrations unapplied")
    require("SUPABASE_MIGRATION_INSTALLATION_PLAN.md" in (ROOT / "README.md").read_text(encoding="utf-8"), "README indexes the controlled Supabase migration plan")
    require("synthetic" in setup_runbook.lower() and "Stop conditions" in setup_runbook, "setup runbook requires synthetic data and defines stop conditions")
    rpc_path = ROOT / "supabase" / "migrations" / "0002_application_workflow_rpcs.sql"
    require(rpc_path.is_file(), "application workflow RPC migration exists")
    rpc_sql = rpc_path.read_text(encoding="utf-8")
    require("public.submit_provider_application" in rpc_sql and "public.review_provider_application" in rpc_sql and "public.withdraw_provider_application" in rpc_sql, "submission, reviewer decision and withdrawal RPCs exist")
    require(rpc_sql.count("security definer") == 3, "all workflow RPCs use controlled security-definer execution")
    require(rpc_sql.count("set search_path = ''") >= 3, "workflow RPCs pin an empty search path")
    require("grant execute on function public.submit_provider_application" in rpc_sql and "to authenticated" in rpc_sql, "application RPCs are granted to authenticated users only")
    require("reviewer permission required" in rpc_sql.lower(), "review RPC checks server-managed reviewer role")
    require("independent review required" in rpc_sql.lower(), "review RPC prevents self-review")
    require("review_events are append-only" in rpc_sql, "audit mutation trigger is present")
    require("provider_directory" not in rpc_sql, "application workflow RPCs do not publish public profiles")

    # Provider-owned confirmation, profile editing and catalogue RPCs must never
    # write to the public projection. Publication remains a separate future
    # moderator-controlled workflow with its own gates and tests.
    provider_migrations = [
        ROOT / "supabase" / "migrations" / f"{n:04d}_" for n in range(9, 13)
    ]
    provider_migration_sql = []
    for prefix in provider_migrations:
        matches = list(prefix.parent.glob(prefix.name + "*.sql"))
        require(len(matches) == 1, f"exactly one migration exists for {prefix.name}")
        provider_migration_sql.append(matches[0].read_text(encoding="utf-8"))
    require(
        all("provider_directory" not in sql.lower() for sql in provider_migration_sql),
        "provider confirmation, profile editing and service catalogue migrations cannot write or reference the public directory",
    )
    publication_policy = (ROOT / "PROVIDER_PUBLICATION_POLICY.md").read_text(encoding="utf-8")
    require(
        "No publication endpoint exists" in publication_policy
        and "publication still requires its own" in publication_policy.lower(),
        "publication policy keeps listing publication separate from application approval and provider confirmation",
    )
    publication_checklist_path = ROOT / "PROVIDER_PUBLICATION_CHECKLIST.md"
    require(publication_checklist_path.is_file(), "controlled provider publication checklist exists")
    publication_checklist = publication_checklist_path.read_text(encoding="utf-8")
    require(
        all(term in publication_checklist for term in [
            "Exact-version rule", "Public projection allowlist", "Final decision record",
            "Pause, correction, suspension and removal playbook", "Pre-pilot release gate",
            "Default decision: unpublished.",
        ]),
        "publication checklist covers version binding, allowlist, audit, removal and no-go gates",
    )
    require(
        "No publication endpoint or publication RPC exists" in publication_checklist
        and "migrations remain committed to GitHub only" in publication_checklist,
        "publication checklist accurately states the non-production implementation boundary",
    )
    publication_design_path = ROOT / "PROVIDER_PUBLICATION_TRANSACTION_DESIGN.md"
    require(publication_design_path.is_file(), "controlled provider publication transaction design exists")
    publication_design = publication_design_path.read_text(encoding="utf-8")
    require(
        all(term in publication_design for term in [
            "Critical design gaps", "Proposed publication state machine",
            "Required gates", "Reviewer and independence model",
            "Public projection allowlist", "Atomic transaction outline",
            "Pause, suspension, removal and expiry", "Required synthetic regression tests",
            "Current decision: NO-GO.",
        ]),
        "publication transaction design documents version binding, reviewer controls, allowlist, atomicity, lifecycle and test gates",
    )
    require(
        "No publication RPC" in publication_design
        and "No SQL has been run in Supabase" in publication_design,
        "publication transaction design explicitly remains non-production and unapplied",
    )
    package_design_path = ROOT / "PROVIDER_PACKAGE_CONFIRMATION_DESIGN.md"
    require(package_design_path.is_file(), "complete provider package confirmation design exists")
    package_design = package_design_path.read_text(encoding="utf-8")
    require(
        all(term in package_design for term in [
            "Proposed package identity", "Canonicalization and hashing",
            "Snapshot lifecycle", "Invalidation rules", "Provider confirmation record",
            "Reviewer decision binding", "Concurrency and atomicity",
            "Required synthetic regression tests", "NO-GO for Supabase implementation",
        ]),
        "package confirmation design covers immutable snapshots, hashes, invalidation, reviewer binding and tests",
    )
    require(
        "No SQL is run in Supabase" in package_design
        and "Design proposal only" in package_design,
        "package confirmation design remains documentation-only",
    )
    evidence_rules_path = ROOT / "PROVIDER_EVIDENCE_PERMISSION_DECISION_RULES.md"
    require(evidence_rules_path.is_file(), "evidence and publication permission decision rules exist")
    evidence_rules = evidence_rules_path.read_text(encoding="utf-8")
    require(
        all(term in evidence_rules for term in [
            "Evidence record contract", "Freshness and expiry decision rules",
            "Public wording catalogue rules", "Public contact permission model",
            "Image permission and rights model", "Independent publication authority",
            "Decision table for package eligibility", "Required tests before implementation",
            "Current decision: NO-GO.",
        ]),
        "evidence decision rules cover freshness, contact/image permissions, reviewer separation and go/no-go gates",
    )
    require(
        "No image upload, storage, scanning, consent or takedown workflow exists" in evidence_rules
        and "No such permission table or UI exists today" in evidence_rules
        and "No live data, collection, upload, publication or Supabase SQL execution" in evidence_rules,
        "evidence decision rules preserve the no-live-collection and no-publication boundary",
    )
    evidence_workflow_path = ROOT / "PROVIDER_EVIDENCE_REVIEW_WORKFLOW_DESIGN.md"
    require(evidence_workflow_path.is_file(), "provider evidence review workflow design exists")
    evidence_workflow = evidence_workflow_path.read_text(encoding="utf-8")
    require(
        all(term in evidence_workflow for term in [
            "Existing schema facts and limitations", "Evidence claim lifecycle",
            "Reviewer workbench", "Check procedure and evidence record",
            "Two-person review and escalation", "Audit and change history",
            "Decision effects", "Synthetic test plan",
            "Current decision: NO-GO for implementation",
        ]),
        "evidence review design covers lifecycle, source checks, reviewer independence, audit and tests",
    )
    require(
        "No evidence-review RPC" in evidence_workflow
        and "No evidence file upload/storage/scanning workflow exists" in evidence_workflow
        and "No evidence outcome can set a provider profile to published" in evidence_workflow
        and "no SQL is run in Supabase" in evidence_workflow,
        "evidence review design retains no-live-collection and no-publication boundary",
    )
    reviewer_design_path = ROOT / "EVIDENCE_REVIEWER_PERMISSION_WORKBENCH_DESIGN.md"
    require(reviewer_design_path.is_file(), "evidence reviewer permission/workbench design exists")
    reviewer_design = reviewer_design_path.read_text(encoding="utf-8")
    require(
        all(term in reviewer_design for term in [
            "Existing authority model", "Proposed least-privilege permission model",
            "Assignment, conflicts and independent review", "Queue model and case assignment",
            "Data-access and API security requirements", "Required synthetic security and workflow tests",
        ]),
        "reviewer design covers separate capabilities, scoped access, conflicts, queue and security tests",
    )
    require(
        "Application reviewer without evidence capability" in reviewer_design
        and "Senior moderator without evidence capability" in reviewer_design
        and "no queue, no endpoint and no database changes" in reviewer_design
        and "No SQL is run in Supabase" in reviewer_design,
        "reviewer design prevents role inheritance and live backend claims",
    )
    evidence_catalogue_path = ROOT / "PROVIDER_EVIDENCE_DECISION_CATALOGUE.md"
    require(evidence_catalogue_path.is_file(), "provider evidence decision catalogue exists")
    evidence_catalogue = evidence_catalogue_path.read_text(encoding="utf-8")
    require(
        all(term in evidence_catalogue for term in [
            "Decision dimensions must remain separate", "Controlled decision codes",
            "Controlled public label catalogue", "Template rendering and validation",
            "Disagreement and escalation protocol", "Mapping to current schema: explicit gap",
            "Required synthetic tests", "NO-GO for implementation",
        ]),
        "evidence catalogue covers separate decisions, labels, template validation, disagreement and schema gap",
    )
    require(
        "No code can set" in evidence_catalogue
        and "No schema change is made by this document" in evidence_catalogue
        and "no SQL is run in Supabase" in evidence_catalogue,
        "evidence catalogue cannot publish or change live database state",
    )
    governance_path = ROOT / "EVIDENCE_POLICY_GOVERNANCE_DESIGN.md"
    require(governance_path.is_file(), "evidence policy governance design exists")
    governance = governance_path.read_text(encoding="utf-8")
    require(
        all(term in governance for term in [
            "Policy objects and version boundaries", "Roles and separation of duties",
            "Change classification", "Change request and approval record",
            "Impact analysis when a policy changes", "Transition rules for existing decisions",
            "Emergency changes and urgent suppression", "Publication, change log and public communication",
            "Required governance tests",
        ]),
        "policy governance covers versioning, independent approvals, impact analysis and emergency response",
    )
    require(
        "Proposer cannot solely approve own material proposal" in governance
        and "No automatic bulk approval is permitted" in governance
        and "No policy operation can publish a profile" in governance
        and "No SQL is run in Supabase" in governance,
        "policy governance prevents self-approval, retroactive auto-approval and live publication",
    )
    complaints_path = ROOT / "COMPLAINTS_CORRECTIONS_AND_PROVIDER_APPEALS.md"
    require(complaints_path.is_file(), "complaints, corrections and provider appeals design exists")
    complaints = complaints_path.read_text(encoding="utf-8")
    require(
        all(term in complaints for term in [
            "Separate case types", "Triage and priority", "Immediate restriction and preservation",
            "Provider correction workflow", "Provider appeal workflow", "Privacy, security and retention",
            "Audit record and metrics", "Required synthetic tests",
        ]),
        "complaint design covers separate routes, triage, appeals, privacy and audit",
    )
    require(
        "A precautionary pause is not a final finding of wrongdoing" in complaints
        and "Original decision-maker cannot be sole appeal reviewer" in complaints
        and "No case outcome directly writes the public directory" in complaints
        and "NO-GO for live complaint intake or provider appeals" in complaints,
        "complaint safeguards preserve fairness, independent appeals and no-live-intake boundary",
    )
    trust_path = ROOT / "PROVIDER_TRUST_AND_TRANSPARENCY_FRAMEWORK.md"
    require(trust_path.is_file(), "provider trust and transparency framework exists")
    trust = trust_path.read_text(encoding="utf-8")
    require(
        all(term in trust for term in [
            "Trust is not one score or badge", "Public information classes and disclosure",
            "Explain every positive evidence label", "Freshness, source outages and changed circumstances",
            "Service-specific boundaries", "Provider profile transparency requirements",
            "CICAN CONNECT's own accountability", "Required synthetic tests",
        ]),
        "trust framework covers evidence classes, limitations, freshness and platform accountability",
    )
    require(
        "These levels are not interchangeable, cumulative or a ranking" in trust
        and "Payment must never change a trust decision" in trust
        and "NO-GO for live trust labels or provider publication" in trust
        and "No SQL is run in Supabase" in trust,
        "trust framework blocks trust scores, paid verification and live publication",
    )
    privacy_path = ROOT / "PROVIDER_DATA_PROTECTION_AND_PRIVACY_FRAMEWORK.md"
    require(privacy_path.is_file(), "provider data protection and privacy framework exists")
    privacy = privacy_path.read_text(encoding="utf-8")
    require(
        all(term in privacy for term in [
            "Provider information: proposed minimum and optional fields",
            "Purpose register and lawful-basis decisions",
            "Public, private and internal data flow",
            "Provider and customer rights workflows",
            "Retention, deletion and backups",
            "Evidence documents, images and third-party data",
            "Processors, vendors and international transfers",
            "Security, logging and incident response",
            "Irish/EU legal review required",
            "Launch gates — all mandatory",
            "Required synthetic tests before implementation",
        ]),
        "privacy framework covers minimisation, purpose, rights, retention, vendors, incidents and launch gates",
    )
    require(
        "No lawful basis is selected by this design" in privacy
        and "No retention periods are set by this framework" in privacy
        and "NO-GO for live provider/customer data collection" in privacy
        and "No personal data is collected by this document and no SQL is run in Supabase" in privacy,
        "privacy framework avoids invented legal decisions and preserves no-live-collection boundary",
    )
    require(
        "PROVIDER_DATA_PROTECTION_AND_PRIVACY_FRAMEWORK.md" in (ROOT / "README.md").read_text(encoding="utf-8"),
        "README indexes the provider privacy framework",
    )
    lifecycle_path = ROOT / "DATA_LIFECYCLE_AND_RETENTION_SCHEDULE_FRAMEWORK.md"
    require(lifecycle_path.is_file(), "data lifecycle and retention framework exists")
    lifecycle = lifecycle_path.read_text(encoding="utf-8")
    require(
        all(term in lifecycle for term in [
            "Record-by-record lifecycle matrix",
            "Retention schedule register — mandatory fields",
            "Holds, disputes and exceptions",
            "Deletion and anonymisation execution model",
            "Public removal and cache propagation",
            "Backups, restores and disaster recovery",
            "User rights and deletion requests",
            "Required synthetic tests",
            "Approval and implementation gates",
        ]),
        "lifecycle framework covers record triggers, holds, deletion, backups, rights and tests",
    )
    require(
        "no numeric retention periods" in lifecycle.lower()
        and "No retention schedule values are activated" in lifecycle
        and "NO-GO for live provider/customer data" in lifecycle
        and "No deletion job" in lifecycle,
        "lifecycle framework leaves periods to legal review and creates no live deletion or collection system",
    )
    require(
        "DATA_LIFECYCLE_AND_RETENTION_SCHEDULE_FRAMEWORK.md" in (ROOT / "README.md").read_text(encoding="utf-8"),
        "README indexes the data lifecycle and retention framework",
    )
    rights_path = ROOT / "DATA_SUBJECT_RIGHTS_AND_PRIVACY_OPERATIONS_WORKFLOW.md"
    require(rights_path.is_file(), "data subject rights and privacy operations workflow exists")
    rights = rights_path.read_text(encoding="utf-8")
    require(
        all(term in rights for term in [
            "Rights and request types",
            "Intake: minimum request information",
            "Identity and authority verification",
            "Case lifecycle and responsibilities",
            "Search and data mapping",
            "Decision framework by right",
            "Third-party recipients and processors",
            "Response and legal timing",
            "Audit, security and record minimisation",
            "Required synthetic tests",
            "Launch gates",
        ]),
        "rights workflow covers request types, identity, search, decisions, processors and launch controls",
    )
    require(
        "This design deliberately does not invent a deadline or service-level promise" in rights
        and "NO-GO for live privacy-rights intake" in rights
        and "This document creates no privacy request portal" in rights
        and "No SQL is run" in rights,
        "rights workflow avoids invented deadlines and preserves no-live-intake boundary",
    )
    require(
        "DATA_SUBJECT_RIGHTS_AND_PRIVACY_OPERATIONS_WORKFLOW.md" in (ROOT / "README.md").read_text(encoding="utf-8"),
        "README indexes data subject rights workflow",
    )
    governance_path = ROOT / "PRIVACY_GOVERNANCE_AND_ACCOUNTABILITY_FRAMEWORK.md"
    require(governance_path.is_file(), "privacy governance and accountability framework exists")
    governance = governance_path.read_text(encoding="utf-8")
    require(
        all(term in governance for term in [
            "Governance roles — proposed, not appointed",
            "Decision-rights matrix",
            "Conflicts of interest and independence",
            "Policy and control register",
            "Change control and policy review",
            "Accountability evidence and records",
            "Training and operational readiness",
            "Monitoring, assurance and corrective action",
            "Public transparency and accountability reporting",
            "Required synthetic tests",
            "Approval and implementation gates",
        ]),
        "privacy governance covers accountable roles, separation, policy changes, assurance and transparency",
    )
    require(
        "This document appoints nobody" in governance
        and "does not certify legal compliance" in governance
        and "NO-GO for live personal-data processing" in governance
        and "No SQL is run" in governance,
        "privacy governance does not invent appointments, compliance claims or live processing",
    )
    require(
        "PRIVACY_GOVERNANCE_AND_ACCOUNTABILITY_FRAMEWORK.md" in (ROOT / "README.md").read_text(encoding="utf-8"),
        "README indexes privacy governance framework",
    )
    incident_path = ROOT / "SECURITY_INCIDENT_AND_DATA_BREACH_RESPONSE_PLAN.md"
    require(incident_path.is_file(), "security incident and data breach response plan exists")
    incident = incident_path.read_text(encoding="utf-8")
    require(
        all(term in incident for term in [
            "What counts as an incident",
            "Severity and triage",
            "Reporting and escalation route",
            "Immediate containment",
            "Evidence preservation and investigation",
            "Personal data breach assessment",
            "Notification and communication assessment",
            "Recovery and safe restoration",
            "Vendor and processor incidents",
            "Incident closure and lessons learned",
            "Required synthetic tests",
            "Approval and implementation gates",
        ]),
        "incident plan covers detection, triage, containment, evidence, breach assessment, recovery and closure",
    )
    require(
        "This document creates no alerting" in incident
        and "Do not invent or promise statutory deadlines" in incident
        and "NO-GO for live incident-response claims or personal-data processing" in incident
        and "No SQL is run" in incident,
        "incident plan avoids false operational claims and invented notification deadlines",
    )
    require(
        "SECURITY_INCIDENT_AND_DATA_BREACH_RESPONSE_PLAN.md" in (ROOT / "README.md").read_text(encoding="utf-8"),
        "README indexes security incident response plan",
    )
    continuity_path = ROOT / "BUSINESS_CONTINUITY_AND_DISASTER_RECOVERY_PLAN.md"
    require(continuity_path.is_file(), "business continuity and disaster recovery plan exists")
    continuity = continuity_path.read_text(encoding="utf-8")
    require(
        all(term in continuity for term in [
            "Continuity objectives and service priorities",
            "Scenarios covered",
            "Dependency and asset register",
            "Source control and static website recovery",
            "Database recovery readiness",
            "Backup strategy and protection",
            "Restore sequence and integrity gates",
            "Migration and release failure",
            "Account and key-person continuity",
            "Testing and exercises",
            "Required synthetic tests",
            "Approval and implementation gates",
        ]),
        "continuity plan covers dependencies, source recovery, database backups, restore and exercises",
    )
    require(
        "No managed scheduled backups were confirmed" in continuity
        and "Do not invent recovery time objectives (RTO)" in continuity
        and "This plan creates no backups" in continuity
        and "NO-GO for production data" in continuity
        and "No SQL is run" in continuity,
        "continuity plan avoids invented recovery guarantees and preserves no-live-data boundary",
    )
    require(
        "BUSINESS_CONTINUITY_AND_DISASTER_RECOVERY_PLAN.md" in (ROOT / "README.md").read_text(encoding="utf-8"),
        "README indexes business continuity and disaster recovery plan",
    )
    test_plan = (ROOT / "SUPABASE_SECURITY_TEST_PLAN.md").read_text(encoding="utf-8")
    require("Synthetic test identities" in test_plan and "Expected result" in test_plan, "security plan defines synthetic role tests and expected outcomes")
    bootstrap_path = ROOT / "supabase" / "tests" / "bootstrap.sql"
    workflow_test_path = ROOT / "supabase" / "tests" / "workflow.sql"
    db_workflow_path = ROOT / ".github" / "workflows" / "database-tests.yml"
    require(bootstrap_path.is_file() and workflow_test_path.is_file(), "ephemeral PostgreSQL bootstrap and integration tests exist")
    require(db_workflow_path.is_file(), "database integration workflow exists")
    db_workflow = db_workflow_path.read_text(encoding="utf-8")
    require("postgres:16" in db_workflow and all(f"{n:04d}_" in db_workflow for n in range(1,13)), "database workflow runs all twelve migrations on PostgreSQL 16")
    workflow_tests = workflow_test_path.read_text(encoding="utf-8")
    role_audit_path = ROOT / "supabase" / "migrations" / "0003_reviewer_role_audit.sql"
    require(role_audit_path.is_file(), "reviewer role audit migration exists")
    role_audit_sql = role_audit_path.read_text(encoding="utf-8")
    require("private.reviewer_role_events" in role_audit_sql and "reviewer_roles_audit_changes" in role_audit_sql, "reviewer role changes have a private audit trigger")
    require("reviewer_role_events are append-only" in role_audit_sql and "revoke all on table private.reviewer_role_events from public, anon, authenticated, service_role" in role_audit_sql, "reviewer role audit is append-only and inaccessible to browser/service roles")
    require("owner promotion is recorded as unattributed" in workflow_tests and "owner revocation is recorded as unattributed" in workflow_tests, "database tests distinguish database-owner role changes from authenticated actors")
    require("public.assign_reviewer_role" in (ROOT / "supabase" / "migrations" / "0006_reviewer_authority_hierarchy.sql").read_text(encoding="utf-8") and "public.revoke_reviewer_role" in (ROOT / "supabase" / "migrations" / "0006_reviewer_authority_hierarchy.sql").read_text(encoding="utf-8"), "senior moderators have controlled reviewer assignment and revocation RPCs")
    require("actor_identity_source" in (ROOT / "supabase" / "migrations" / "0006_reviewer_authority_hierarchy.sql").read_text(encoding="utf-8") and "authenticated_user" in workflow_tests and "database_owner_session_unattributed" in workflow_tests, "role audit distinguishes authenticated actors from unattributed database-owner sessions")
    require("reviewer cannot make final approval" in workflow_tests and "reviewer cannot make final refusal" in workflow_tests and "senior moderator can make final application decision" in workflow_tests, "database tests enforce distinct reviewer and senior-moderator decision powers")
    require("ordinary reviewer cannot assign reviewer roles" in workflow_tests and "senior moderator reviewer revocation is audited" in workflow_tests, "database tests enforce reviewer administration hierarchy")
    require("ordinary reviewer cannot directly change role table" in workflow_tests and "ordinary reviewer cannot directly delete role records" in workflow_tests, "database tests deny direct reviewer-role table mutation")
    require("private.reviewer_conflicts" in (ROOT / "supabase" / "migrations" / "0004_independent_review_controls.sql").read_text(encoding="utf-8"), "private reviewer conflict records are defined")
    require("public.declare_reviewer_conflict" in (ROOT / "supabase" / "migrations" / "0004_independent_review_controls.sql").read_text(encoding="utf-8"), "reviewers can declare conflicts through a controlled RPC")
    require("Declared conflict of interest; reviewer cannot act on this application" in workflow_tests, "database tests block a conflicted reviewer")
    require("Second independent reviewer required" in workflow_tests and "distinct senior moderator completed final approval" in workflow_tests, "database tests require a different reviewer for flagged approvals")
    require("service role cannot read reviewer conflicts" in workflow_tests and "service role cannot read independent review controls" in workflow_tests and "service role cannot read independent review configuration audit" in workflow_tests, "database tests protect conflict and independent-review controls from service-role access")
    require("independent-review configuration records authenticated senior moderator" in workflow_tests and "independent review requirement is locked after first approval" in workflow_tests, "database tests audit and freeze independent review requirements")
    require("applicant can withdraw while independent review is pending" in workflow_tests, "database tests preserve applicant withdrawal during second review")
    require("application_review_control_events are append-only" in workflow_tests, "database tests protect independent review configuration audit history")
    require("public.require_independent_application_review" in (ROOT / "supabase" / "migrations" / "0007_independent_review_configuration_rpc.sql").read_text(encoding="utf-8"), "senior moderators configure independent review through an authenticated RPC")
    require("database-owner supplied actor UUID is not trusted" in workflow_tests and "independent-review configuration records authenticated senior moderator" in workflow_tests, "database tests verify independent-review actor attribution and prevent owner-supplied identity spoofing")
    require("independent-review configuration requires senior moderator" in workflow_tests, "database tests prevent ordinary reviewers from changing independent-review requirements")
    require("public.suspend_reviewer_role" in (ROOT / "supabase" / "migrations" / "0008_reviewer_access_lifecycle.sql").read_text(encoding="utf-8") and "public.reinstate_reviewer_role" in (ROOT / "supabase" / "migrations" / "0008_reviewer_access_lifecycle.sql").read_text(encoding="utf-8"), "reviewer lifecycle provides suspension and reinstatement RPCs")
    lifecycle_sql = (ROOT / "supabase" / "migrations" / "0008_reviewer_access_lifecycle.sql").read_text(encoding="utf-8")
    require("drop function public.assign_reviewer_role(uuid);" in lifecycle_sql, "reviewer lifecycle removes the obsolete one-argument role-assignment RPC before adding the expiry-aware signature")
    verification_sql_path = ROOT / "supabase" / "verification" / "post_install_read_only_checks.sql"
    require(verification_sql_path.is_file(), "read-only Supabase post-install verification query pack exists")
    verification_sql = verification_sql_path.read_text(encoding="utf-8")
    require("obsolete_assignment_overload_absent" in verification_sql and "has_table_privilege" in verification_sql and "has_sequence_privilege" in verification_sql, "post-install checks inspect stale RPC overloads and direct table/sequence privileges")
    require("update " not in verification_sql.lower() and "delete from " not in verification_sql.lower() and "insert into " not in verification_sql.lower(), "post-install SQL verification pack contains no data-changing statements")
    require("expired reviewer cannot review applications" in workflow_tests and "suspended reviewer cannot review applications" in workflow_tests, "database tests block suspended and expired reviewer access")
    require("reviewer suspension and reinstatement are audited" in workflow_tests and "reviewer expiry is audited without inventing a human actor" in workflow_tests, "database tests audit reviewer suspension, reinstatement and expiry")
    require("service role cannot read reviewer assignments" in workflow_tests and "service role cannot assign reviewer roles" in workflow_tests and "service role cannot read reviewer role audit" in workflow_tests, "database tests deny service-role reviewer administration and audit access")
    require("application stores notice/terms versions and acknowledgement timestamps" in workflow_tests, "database integration tests verify acknowledgement timestamps and notice/terms versions are persisted")
    require(workflow_tests.count("DO $$") == workflow_tests.count("END $$;") and "DO $\n" not in workflow_tests and "END $;" not in workflow_tests, "database test blocks use valid matching PostgreSQL delimiters")
    require("cross-applicant withdrawal denied" in workflow_tests and "non-reviewer review RPC denied" in workflow_tests, "database integration tests cover applicant ownership and reviewer permissions")
    require("audit update trigger rejects mutation" in workflow_tests and "does not auto-publish" in workflow_tests, "database integration tests cover audit immutability and publication boundary")
    require(
        "provider confirmation unexpectedly published a directory record" in workflow_tests
        and "private profile edit unexpectedly published a directory record" in workflow_tests
        and "service declaration auto-published a directory entry" in workflow_tests,
        "database regression tests prove provider confirmation, profile edits and service declarations remain unpublished",
    )
    require("applicant can withdraw own reviewable application" in workflow_tests, "database integration tests cover applicant self-withdrawal")
    require("reviewer cannot review own application" in workflow_tests, "database integration tests prevent reviewer self-review")
    require("arbitrary review status rejected" in workflow_tests, "database integration tests reject arbitrary review statuses")
    require("anonymous visitor can read public directory projection" in workflow_tests and "anonymous visitor cannot write public directory" in workflow_tests, "database integration tests enforce public directory read-only access")
    require("submission without accuracy confirmation denied" in workflow_tests and "submission without privacy notice version denied" in workflow_tests, "database integration tests enforce application confirmation and notice versions")
    require("submission without privacy notice acknowledgement denied" in workflow_tests and "submission without provider terms acceptance denied" in workflow_tests, "database integration tests require affirmative notice acknowledgement and provider terms acceptance")
    require("non-current document version rejected" in workflow_tests and "Privacy notice or provider terms version is not current" in rpc_sql, "database integration tests reject browser-supplied stale document versions")
    require("non-current review policy version rejected" in workflow_tests and "Review policy version is not current" in rpc_sql, "database integration tests reject stale reviewer policy versions")
    require("service role cannot alter active document versions" in workflow_tests, "database integration tests protect active document configuration from service-role writes")
    require("service role has no direct private-table access" in workflow_tests and "service role cannot directly write public directory" in workflow_tests, "database integration tests deny service-role direct private access and public writes")
    require("Local PostgreSQL CI harness" in test_plan, "security plan documents the limits of local PostgreSQL integration")
    readme = (ROOT / "README.md").read_text(encoding="utf-8")
    require("Stage 37 — browser-level release checks" in readme and "The completed browser run passed" in readme, "README records completed Stage 37 browser checks")
    require("Stage 39 — provider editor interaction regression" in readme and "49068319607" in readme, "README records the successful Stage 39 deployment")
    require("Results are pending the current workflow run." not in readme, "Stage 37 deployment section contains no stale pending status")
    print("CICAN CONNECT static release smoke checks passed.")

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"FAIL  {exc}", file=sys.stderr)
        raise
