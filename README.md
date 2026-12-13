# CICAN CONNECT

**DUBLIN, SORTED.** A free-to-explore, evidence-led local services discovery platform.

Founder: CICAN GEORGE ALIN  
Launch market: Dublin, Ireland  
Hosting target: GitHub Pages  
Repository: https://github.com/CicanGeorgeAlin/cican-connect

## Project principles
- Free customer access and transparent provider terms.
- No fabricated providers, reviews, credentials or verification claims.
- Distinguish identity, qualifications, insurance and customer feedback.
- Clear pricing labels: fixed, from-price, estimate or quote required.
- Privacy-by-design and data minimisation.
- Accessible, mobile-first, lightweight progressive enhancement.

## Current release
The static homepage introduces the Irish-inspired brand, eight service families and client-side service-term search. The directory preview demonstrates service and Dublin-area selection with an honest empty state. Separate provider profile and application/review previews explain the intended experience; none connects to a provider database, accepts applications or returns live listings. The category search was syntax-checked and exercised against 13 sample queries, including common aliases. No invented provider profiles or unsupported verification claims are displayed.

## Product documents
- [Product specification](PRODUCT_SPEC.md) — promise, MVP boundaries, trust model, privacy/legal gates and success measures.
- [Dublin service taxonomy](SERVICE_TAXONOMY.md) — categories, subcategories, risk gates and supply-acquisition priorities.
- [Search taxonomy](SEARCH_TAXONOMY.md) — customer search terms, common aliases and current prototype search limits.
- [Provider onboarding](PROVIDER_ONBOARDING.md) — free application flow, minimum data, evidence review, moderation and privacy gates.
- [Provider profile editor workflow](PROVIDER_PROFILE_EDITOR.md) — owner-scoped editing, field limits, version conflicts, audit and no-auto-publication boundaries.
- [Provider data model](PROVIDER_DATA_MODEL.md) — database-neutral schema, public/private boundaries, access controls, evidence lifecycle and pre-launch security tests.
- [Provider evidence matrix](PROVIDER_EVIDENCE_MATRIX.md) — Dublin service-by-service legal gates, proportionate evidence, public labels and official Irish sources.
- [Provider acquisition plan](PROVIDER_ACQUISITION_PLAN.md) — free-first founding-provider proposition, opt-in Dublin recruitment channels, interview plan and pilot scorecard.
- [Founding-provider invitation](FOUNDING_PROVIDER_INVITATION.md) — plain-English, no-pressure explanation of the proposed initial pilot.
- [Provider research log](PROVIDER_RESEARCH_LOG.md) — non-identifying conversation notes and aggregate learning template.
- [First provider conversation guide](PROVIDER_CONVERSATION_GUIDE.md) — respectful 15–20 minute interview script and founder review process.
- [Customer demand research plan](CUSTOMER_DEMAND_RESEARCH.md) — Dublin resident interviews, search-demand evidence, category scoring and privacy gates.
- [Category intelligence matrix](CATEGORY_INTELLIGENCE_MATRIX.md) — provisional eight-category scoring, first-pilot recommendation and evidence gates.
- [First MVP blueprint](MVP_BLUEPRINT.md) — first directory scope, user journeys, architecture boundaries, privacy/security gates and delivery stages.
- [Directory preview](directory.html) — interactive service and Dublin-area selector with a clearly disclosed no-live-listings state.
- [Provider profile preview](provider-profile-preview.html) — fictional, visibly labelled demonstration of service scope, pricing, evidence and contact fields.
- [Provider workflow preview](provider-workflow-preview.html) — non-production walkthrough of provider application requirements, human review, evidence states and pre-launch safeguards.
- [Backend decision](BACKEND_DECISION.md) — provisional zero-cost backend comparison, Supabase prototype choice, security boundaries and release gates.
- [Supabase migration installation plan](SUPABASE_MIGRATION_INSTALLATION_PLAN.md) — exact ordered migration inventory, current no-go gates, recovery precautions and post-install verification requirements; preparation only.
- [Read-only post-install SQL checks](supabase/verification/post_install_read_only_checks.sql) — catalog, RLS, direct privilege, RPC grant, registry-count and empty-directory checks; run only after an explicitly approved installation.
- [Supabase prototype schema](supabase/migrations/0001_private_provider_schema.sql) — private-first SQL scaffold; no browser access to application data and no live account connected.
- [Reviewer-role audit migration](supabase/migrations/0003_reviewer_role_audit.sql) — private append-only audit of reviewer-role assignment, change and revocation; manual database-owner provisioning remains in place.
- [Reviewer access lifecycle migration](supabase/migrations/0008_reviewer_access_lifecycle.sql) — senior moderators can suspend/reinstate ordinary reviewers; reviewer grants can carry expiry dates; suspended/expired roles fail authorization checks and lifecycle changes are audited.
- [Provider publication confirmation migration](supabase/migrations/0009_provider_publication_confirmation.sql) — provider confirmation is bound to an exact profile version; material public-field edits invalidate earlier confirmation; confirmation never publishes a profile.
- [Controlled provider service catalogue](PROVIDER_SERVICE_CATALOGUE.md) — 73 stable service IDs across the eight launch categories; service declarations, EUR price labels and area changes remain private and pending until review.
- [Provider-owned service catalogue migration](supabase/migrations/0012_provider_owned_service_catalogue.sql) — owner-scoped, catalogue-versioned service and area declarations; cannot set moderation fields or publish.
- [Controlled Dublin service-area taxonomy](DUBLIN_SERVICE_AREA_TAXONOMY.md) and [migration 0011](supabase/migrations/0011_controlled_dublin_service_areas.sql) — restrict provider service-area declarations to four documented local-authority identifiers; declarations remain pending until independently reviewed.
- [Provider-owned profile editing migration](supabase/migrations/0010_provider_owned_profile_editing.sql) — authenticated owners of approved applications can edit a narrow set of unpublished profile fields using version checks; edits are audited and never published automatically.
- [Independent-review configuration RPC migration](supabase/migrations/0007_independent_review_configuration_rpc.sql) — senior moderators configure second review through an authenticated RPC; audit captures authenticated actor identity and marks owner sessions without a JWT as unattributed.
- [Reviewer authority hierarchy migration](supabase/migrations/0006_reviewer_authority_hierarchy.sql) — ordinary reviewers can triage and recommend flagged approvals; senior moderators make final decisions and manage reviewer access; audit attribution distinguishes authenticated actions from unattributed database-owner sessions.
- [Application workflow RPC migration](supabase/migrations/0002_application_workflow_rpcs.sql) — authenticated submission, reviewer decision and applicant withdrawal functions; submission separately records privacy-notice acknowledgement, provider-terms acceptance and accuracy/authority confirmation, and checks both document versions against private server-managed active configuration; prototype only, not deployed to a Supabase project.
- [Supabase setup runbook](SUPABASE_SETUP_RUNBOOK.md) — founder-controlled setup steps, synthetic accounts, security checks and stop conditions.
- [Supabase security test plan](SUPABASE_SECURITY_TEST_PLAN.md) — synthetic-role allow/deny tests, local PostgreSQL CI harness and explicit launch blockers.
- [Provider publication safeguards](PROVIDER_PUBLICATION_POLICY.md) — version-specific provider approval, independent review, public-field allowlist, correction/removal and publication test gates.
- [Controlled publication checklist](PROVIDER_PUBLICATION_CHECKLIST.md) — gate-by-gate review record, exact-version sign-off, public projection allowlist, pause/removal playbook and pre-pilot no-go conditions; operational design only.
- [Provider publication transaction design](PROVIDER_PUBLICATION_TRANSACTION_DESIGN.md) — proposed moderator-controlled atomic publication, package-version binding, independent review, public-field allowlist and lifecycle controls; design only, no publication code.
- [Immutable provider package storage and security design](PROVIDER_PACKAGE_STORAGE_SECURITY_DESIGN.md) — proposed private snapshot tables, exact-hash consent, access controls, source invalidation and synthetic test requirements; design only.
- [Evidence, permission and publication decision rules](PROVIDER_EVIDENCE_PERMISSION_DECISION_RULES.md) — evidence freshness, controlled public wording, contact/image rights, independent publication authority and no-go rules; design only.
- [Provider evidence review workflow design](PROVIDER_EVIDENCE_REVIEW_WORKFLOW_DESIGN.md) — claim intake, source/match/scope checks, freshness, reviewer escalation, audit and synthetic test requirements; design only.
- [Evidence reviewer permissions and workbench design](EVIDENCE_REVIEWER_PERMISSION_WORKBENCH_DESIGN.md) — separate scoped capabilities, case assignment, conflict controls, independent review, queue security and synthetic tests; design only.
- [Provider evidence decision catalogue](PROVIDER_EVIDENCE_DECISION_CATALOGUE.md) — controlled source, identity, scope, legal-gate and freshness outcomes; versioned public-label templates; disagreement escalation and synthetic tests; design only.
- [Evidence policy governance and change control](EVIDENCE_POLICY_GOVERNANCE_DESIGN.md) — policy versioning, Class A–D changes, independent approval, historical decision impact, emergency suppression and public change communication; design only.
- [Complaints, corrections and provider appeals](COMPLAINTS_CORRECTIONS_AND_PROVIDER_APPEALS.md) — separate customer reports, provider corrections, evidence/publication appeals, urgent restrictions, privacy and independent review; design only.
- [Provider trust and transparency framework](PROVIDER_TRUST_AND_TRANSPARENCY_FRAMEWORK.md) — E0–E5 explanations, evidence-label limits, freshness, service-specific boundaries, provider/customer rights and CICAN CONNECT accountability; design only.
- [Provider data protection and privacy framework](PROVIDER_DATA_PROTECTION_AND_PRIVACY_FRAMEWORK.md) — proposed data minimisation, public/private classification, purpose and lawful-basis review, data-subject rights, retention, security, vendor/transfer assessment and mandatory launch gates; design only, no live collection.
- [Data lifecycle and retention schedule framework](DATA_LIFECYCLE_AND_RETENTION_SCHEDULE_FRAMEWORK.md) — record-by-record triggers, holds, deletion/anonymisation, backup restoration, public cache removal and synthetic tests; numeric periods remain unapproved pending legal/privacy review.
- [Data subject rights and privacy operations workflow](DATA_SUBJECT_RIGHTS_AND_PRIVACY_OPERATIONS_WORKFLOW.md) — proposed access, rectification, erasure, restriction, objection, portability, identity checks, response governance and privacy-case escalation; design only, no live request channel.
- [Privacy governance and accountability framework](PRIVACY_GOVERNANCE_AND_ACCOUNTABILITY_FRAMEWORK.md) — proposed roles, decision rights, conflict management, policy change control, assurance and transparency; no appointments or live processing.
- [Security incident and data breach response plan](SECURITY_INCIDENT_AND_DATA_BREACH_RESPONSE_PLAN.md) — proposed incident triage, containment, evidence preservation, breach assessment, notification review and safe recovery; no live alerting or response channel.
- [Business continuity and disaster recovery plan](BUSINESS_CONTINUITY_AND_DISASTER_RECOVERY_PLAN.md) — proposed service priorities, source recovery, backup/restore, migration failure, account continuity and synthetic exercises; no recovery capability or backup guarantee claimed.
- [Complete provider package confirmation design](PROVIDER_PACKAGE_CONFIRMATION_DESIGN.md) — immutable public-package snapshot, canonical hash, exact provider consent, reviewer hash binding and invalidation rules; design only.
- [PostgreSQL test bootstrap](supabase/tests/bootstrap.sql) and [workflow integration tests](supabase/tests/workflow.sql) — ephemeral database setup and synthetic access-control checks.
- [Database integration workflow](.github/workflows/database-tests.yml) — applies all twelve migrations to disposable PostgreSQL 16 on relevant changes.
- [Competitor research](COMPETITOR_RESEARCH.md) — dated public-source desk review of YourPro, FindPro, OnlineTradesmen.ie, StarOfService and IrishServices.ie.
- [Visual design system](DESIGN_SYSTEM.md) — midnight/forest foundation with restrained Irish tricolour accents and CICAN lime actions.
- `robots.txt`, `sitemap.xml` and `favicon.svg` — initial crawler, sitemap and browser identity files.

- [Platform security architecture review](PLATFORM_SECURITY_ARCHITECTURE_REVIEW.md) — Stage 35 repository/source assessment, risk register, trust boundaries, synthetic verification plan and explicit no-go gates; preliminary design review only, not a penetration test or certification.

- [Pages artifact allowlist](scripts/prepare_site.py) and [artifact audit](scripts/audit_site_artifact.py) — Stage 36 builds a minimal static-site artifact from explicit public files and rejects unlisted files, hidden files, symlinks and source/configuration file types before deployment.

## Stage 37 — browser-level release checks

The Pages workflow now installs Playwright/Chromium in its disposable GitHub Actions runner and tests the exact allowlisted `_site/` artifact at desktop (1365px) and mobile (390px) viewports before publication. The browser suite checks page loading, document language/title, horizontal overflow, same-site and fragment links, uncaught JavaScript errors, homepage service search, directory empty-state filtering, and rendering/selection behaviour in the 73-service editor. These are repeatable Chromium CI checks, not a substitute for manual assistive-technology testing or a broad device matrix. The completed browser run passed: desktop and mobile checks confirmed the service search, directory empty-state filtering, all 73 editor services, and no uncaught JavaScript errors. Later stages add automated accessibility and provider-editor interaction checks; these remain regression checks, not a full device or assistive-technology assessment.

## Roadmap
1. Competitor and product research — desk research and product specification documented; deeper browser-level UX audit remains.
2. Brand, accessibility and UX system — initial responsive homepage committed; small-text contrast adjusted; automated static and Chromium desktop/mobile smoke checks added to deployment; full screen-reader, keyboard and broader device testing remains.
3. Searchable Dublin service taxonomy — homepage categories aligned to the eight launch families; client-side service-term matching and common aliases implemented; 13 sample searches passed in a local JavaScript harness; demand validation and real browser/mobile QA remain.
4. Provider onboarding and evidence workflow — process and minimum-data requirements documented; implementation waits for secure backend and privacy/legal review.
5. Secure backend, moderation and privacy controls — private schema/RPC scaffolds and synthetic PostgreSQL tests are in place; explicit notice acknowledgement and provider-terms acceptance are now required in the submission prototype; live Supabase validation remains outstanding.
6. Customer enquiries and provider responses.
7. Reviews with anti-manipulation controls.
8. Dublin geographic discovery.
9. PWA installation and offline shell.
10. SEO foundations — canonical URL, social metadata, Organization/WebSite structured data, favicon, robots.txt and XML sitemap added; Search Console submission, indexing checks and local landing pages remain.
11. Security, legal and performance testing.
12. Controlled launch and ongoing monitoring.

## Deploy and status
GitHub Pages is enabled and the site is deployed through `.github/workflows/pages.yml`.

- Public website: https://cicangeorgealin.github.io/cican-connect/
- Hosting: GitHub Pages (free)
- Deployment method: GitHub Actions
- Latest confirmed deployment: 13 December 2026 — [Stage 39 workflow 49068319607](https://github.com/CicanGeorgeAlin/cican-connect/actions/runs/49068319607) completed successfully; all 13 deployment steps passed, including static/security checks, allowlisted artifact preparation and audit, Chromium desktop/mobile and accessibility/editor interaction tests, Pages configuration, upload and publication. A dependency-free Python smoke-test suite also runs before each deployment.

A successful deployment confirms that GitHub accepted and published the Pages artifact. On 12 December 2026, the separate PostgreSQL 16 integration workflow passed on commit 3006476099177e64f6635c3b5e6c4657720c1c38 (workflow run 48916684724): both SQL migrations executed in an ephemeral database and the expanded synthetic integration suite passed, including applicant-owned withdrawal, required confirmation/notice validation, reviewer self-review rejection, invalid-status rejection, public projection read access and anonymous write denial. The follow-on test expansion committed as 8e89327c38c808b58e4f55d5f7581ebab776cd24 passed in PostgreSQL 16 integration workflow 48917181763 on 12 December 2026. The four added checks passed: authenticated users cannot write the public projection, reviewers cannot reopen a final decision, applicants cannot withdraw after a final decision, and audit events cannot be deleted. This remains an ephemeral local PostgreSQL test, not a live Supabase security test. The Pages deployment workflow 48916685005 also passed for the earlier code commit. The prototype now adds separate affirmative privacy-notice acknowledgement and provider-terms acceptance gates, with timestamps stored on the private application record and negative tests for either missing acknowledgement. PostgreSQL 16 integration workflow 48917820438 passed on 12 December 2026: both migrations applied and the full synthetic workflow test step passed, including rejection of missing notice acknowledgement and terms acceptance, plus persistence of the exact notice/terms versions and all acknowledgement/accuracy timestamps. These are local PostgreSQL and static-site CI results, not live Supabase tests; they do not prove Supabase Auth/API configuration or production readiness. They do not by themselves prove every browser/device rendering detail; responsive and accessibility checks remain part of the QA roadmap.

## Latest application safeguards

The submission prototype accepts only the privacy-notice and provider-terms version identifiers configured in the private database-owner-managed active-document record. The server-side service role cannot change that record. Synthetic PostgreSQL workflow 48924288063 passed on 12 December 2026, checking stale-version rejection and service-role write denial after both migrations were applied. The actual legal documents and active version identifiers remain unconfigured pending review; this is not a live application endpoint.

## Important
This is an early prototype, not a live transactional marketplace. It currently has no backend, user accounts, provider database, customer enquiry storage, payments or operational verification workflow. Do not collect sensitive personal information or publish provider verification claims until the relevant legal, consent, security and moderation workflows have been implemented and tested.


The least-privilege change is verified: PostgreSQL 16 workflow 48924434410 passed both migrations and the synthetic workflow suite after direct service-role access to private tables and writes to the public directory were removed. Pages workflow 48924437978 also completed successfully. These checks do not replace testing against a real Supabase project.


Reviewer decisions now also require the server-managed active review-policy version; stale or invented policy identifiers are rejected before the status change and audit event. PostgreSQL workflow 48924575673 passed the full synthetic integration suite, and Pages workflow 48924575652 deployed successfully. The actual moderation policy version is not activated for a live system. Reviewer-role assignment, role changes and revocations are now captured by a separate private append-only audit table in migration 0003; the CI suite tests these events. Role provisioning remains manual and database-owner controlled. Migration 0006 now separates reviewer triage from senior-moderator final decisions and provides controlled reviewer grant/revocation RPCs. Senior-moderator bootstrap remains founder/database-owner controlled; shared administrative database sessions still cannot independently identify the human operator. No production reviewer administration is enabled.


Reviewer-role administration now has a private append-only audit log. PostgreSQL 16 workflow **48935538003** passed on 12 December 2026: all three migrations applied and synthetic tests verified assignment, role change, revocation and rejection of audit UPDATE/DELETE. The same run also confirmed that service_role cannot read or directly assign reviewer roles or read their audit history. Pages deployment **48935538062** passed all static smoke checks and publication stages. These are local CI tests only; role provisioning remains manual and database-owner controlled, and shared administrative sessions do not independently identify the human operator.


## Reviewer conflict and independent approval controls

Migration 0004 adds private reviewer conflict declarations and a two-person approval gate for applications explicitly flagged by a database owner. A reviewer who declares a conflict cannot act on that application. For a flagged approval, the first reviewer can only move the case to pending_independent_review; a distinct, unconflicted reviewer must make the final approval/decline decision. Both reviewer identities are recorded. The feature does not publish a public provider profile, and the control is not active automatically for every application. It remains a prototype pending independent SQL/security review and live-backend validation.


Migration 0005 adds an append-only audit of independent-review configuration, freezes the requirement once the first reviewer has acted, prevents deletion of its control record, and allows applicants to withdraw while a second review is pending. These safeguards are tested in the disposable PostgreSQL 16 CI workflow. They remain database-owner-controlled prototype mechanisms; they do not prove the identity of a human administrator.


The five-migration reviewer-control prototype passed PostgreSQL 16 integration workflow **48971513349** on 12 December 2026. The suite verified conflict declaration and reviewer exclusion, a separate reviewer proceeding, two-person approval for an explicitly flagged application, the requirement lock after first approval, private configuration audit immutability, service-role isolation and applicant withdrawal while waiting for second review. GitHub Pages deployment **48971513440** passed all static smoke checks and publication stages. These are synthetic local CI results only; the live Supabase backend remains unconnected and no real applications are accepted.


## Reviewer authority hierarchy

Migration 0006 gives the role names real, enforceable differences. Reviewers can move cases into review, request information, and recommend approval only when a separate second-review control is configured. Only senior moderators can make final approvals/refusals and complete second-review decisions. Senior moderators can grant or revoke ordinary reviewer access through authenticated RPCs, but cannot grant, promote, or revoke senior-moderator roles or change their own access. Initial senior-moderator bootstrap and later senior-role changes remain founder/database-owner controlled.

The role audit no longer treats the mutable `assigned_by` field as proof of the actor. Authenticated RPC actions record `auth.uid()`; database-owner session changes with no authenticated user are marked `database_owner_session_unattributed`. The session database role is also recorded, but it does not identify the human using a shared SQL editor session. PostgreSQL 16 synthetic integration and Pages deployment results are recorded in the latest CI runs; these do not constitute live Supabase validation.


The latest reviewer hierarchy code is in migration 0006. Ordinary reviewers can triage and request information; only senior moderators can make final approval/refusal decisions. A reviewer may recommend approval only when a separate independent-review gate is configured. Senior moderators can grant/revoke ordinary reviewer roles but cannot change senior-moderator roles through the application RPCs. Role audit entries use authenticated `auth.uid()` for RPC actions and explicitly mark database-owner changes without a JWT identity as unattributed.


## Latest reviewer authority verification — 12 December 2026

PostgreSQL 16 integration workflow **48972428952** passed: all six migrations applied and the full synthetic workflow test suite succeeded. The tests verify reviewer triage-only authority, senior-moderator final approval/refusal, independent second-review enforcement, controlled reviewer grant/revocation, denial of self-change and direct reviewer-role table mutation, authenticated actor attribution, and honest unattributed labelling for database-owner role changes. The test suite also retains the earlier application-consent, conflict-of-interest, audit immutability, applicant withdrawal and no-auto-publication checks.

GitHub Pages deployment **48972438323** passed the static smoke suite, Pages configuration, artifact upload and publication. This remains a prototype with no live Supabase project, real provider records or live applications. The local CI results are not a production security certification.


The latest six-migration security verification is PostgreSQL 16 workflow **48972428952** and GitHub Pages deployment **48972438323**. Both completed successfully on 12 December 2026. The PostgreSQL suite includes direct authenticated reviewer-role UPDATE/DELETE denial; the Pages run passed the static smoke suite and deployment stages. No live Supabase project has been connected.


## Independent-review configuration verification — 12 December 2026

Migration 0007 adds the authenticated `require_independent_application_review` RPC. Ordinary reviewers cannot set the requirement; senior moderators can. The audit captures `auth.uid()` for authenticated actions. If a database-owner session supplies a misleading `configured_by` UUID without an authenticated identity, the trigger replaces it with NULL and records the event as `database_owner_session_unattributed`.

PostgreSQL 16 workflow **48972657771** passed with all seven migrations and the complete synthetic integration suite. GitHub Pages deployment **48972727681** passed the static smoke tests and all publication stages. The live Supabase project remains unconnected; these are prototype CI results only.


## Reviewer access lifecycle verification — 12 December 2026

Migration 0008 adds active/suspended reviewer access status and optional expiry timestamps. Senior moderators can suspend and reinstate ordinary reviewers with reason codes. Reviewer permissions are checked at the time of each action, so a suspended or expired role cannot review applications, declare conflicts, configure independent review, or administer reviewer access. Expired access cannot be reinstated; a fresh time-limited grant is required. Lifecycle changes and expiry timestamps are retained in the private append-only role audit.

PostgreSQL 16 integration workflow **48973589572** passed: all eight migrations applied and the full synthetic integration suite succeeded, including suspension, reinstatement, expiry and audit-attribution tests. GitHub Pages deployment **48973589561** passed all static smoke and publication stages. These are prototype CI results only; no live Supabase project or real provider data is in use.


## Version-specific publication confirmation — 12 December 2026

Migration 0009 adds a private provider confirmation record tied to an exact public-profile version. Only the authenticated applicant who owns an already approved_limited application can confirm the current version. Material public-field edits increment the version, making earlier confirmation stale. The confirmation RPC does not approve or publish a profile; it cannot write to the public directory. The disposable PostgreSQL 16 integration workflow now applies migration 0009 and tests valid confirmation, stale-version rejection, version history and no automatic publication. Results are pending verification in GitHub Actions. This remains a synthetic prototype, not a live Supabase feature.


## Provider profile editing — 12 December 2026

Migration 0010 adds a narrowly scoped authenticated RPC for the applicant who owns an already approved_limited provider application. It permits edits only to business name, public display name, description and HTTPS website URL on unpublished or paused profiles. The caller must submit the exact current profile version; stale writes are rejected. Material changes increment the version through migration 0009's trigger and add an append-only audit event containing only changed field names and version numbers. Published, suspended and removed profiles cannot use this RPC. It does not approve evidence, alter services or areas, or publish a directory entry.

The PostgreSQL 16 CI workflow now applies migrations 0001–0010 and tests ownership denial, stale-version denial, URL validation, valid owner editing, version increments, audit attribution and no automatic publication. PostgreSQL 16 integration workflow 48976075372 passed on 12 December 2026: all ten migrations applied and the full synthetic suite passed, including ownership denial, stale-version denial, HTTPS validation, valid owner editing, version increment, audit attribution and no automatic publication. GitHub Pages deployment 48976075365 passed static smoke tests and publication. No live Supabase project or provider account is connected.


## Controlled Dublin service areas

See [`DUBLIN_SERVICE_AREA_TAXONOMY.md`](DUBLIN_SERVICE_AREA_TAXONOMY.md) and migration [`0011_controlled_dublin_service_areas.sql`](supabase/migrations/0011_controlled_dublin_service_areas.sql). Only four documented local-authority identifiers are accepted; declarations remain pending until independently reviewed.


## Controlled Dublin service-area validation — 12 December 2026

PostgreSQL 16 integration workflow **48976786707** passed: all twelve migrations applied and the complete synthetic workflow suite succeeded. The new checks reject an unregistered area identifier and confirm that a valid Dublin City declaration remains pending rather than approved. GitHub Pages deployment **48976786689** passed the static smoke tests and publication stages for the migration/workflow update. This is a local synthetic database test; no live Supabase project, provider coverage or provider-facing submission flow is active.


## Interactive provider service editor preview — 12 December 2026

The new [provider service editor preview](provider-service-editor-preview.html) provides a local-only interactive demonstration of the 73 controlled launch services, per-service descriptions and exclusions, four explicit Dublin service areas, and the four pricing formats. Draft entries remain in page memory only and are cleared when the page is refreshed or closed. The preview does not collect, store, upload or submit information and is not connected to Supabase. It is linked from the [provider workflow overview](provider-workflow-preview.html).

PostgreSQL 16 integration workflow [48977464365](https://github.com/CicanGeorgeAlin/cican-connect/actions/runs/48977464365) passed on 12 December 2026: all twelve migrations applied, the controlled registry count check confirmed 73 active services and four active Dublin areas, and the complete synthetic role/workflow/affirmative acceptance integration test step passed. GitHub Pages deployment [48977464424](https://github.com/CicanGeorgeAlin/cican-connect/actions/runs/48977464424) also passed the static website smoke tests, artifact upload and publication. These are local synthetic database and static-site checks, not a live Supabase test or production security certification.


## Final provider service editor deployment — 12 December 2026

GitHub Pages deployment [48979464492](https://github.com/CicanGeorgeAlin/cican-connect/actions/runs/48979464492) completed successfully after the final editor and smoke-test updates. All static smoke checks passed, including 73 unique controlled service identifiers, the four allowed Dublin areas, canonical metadata, and checks that the preview does not transmit or persist draft data. The editor is published at https://cicangeorgealin.github.io/cican-connect/provider-service-editor-preview.html.

PostgreSQL 16 integration workflow [48977464365](https://github.com/CicanGeorgeAlin/cican-connect/actions/runs/48977464365) passed all twelve migrations and the synthetic workflow integration suite. Neither CI run is a live Supabase or production security test. The Supabase account/project remains unconnected; no real applications or customer data are collected.


## Stage 38 — accessibility and keyboard release checks

The browser release suite now injects the pinned axe-core 4.10.3 engine into the exact allowlisted Pages artifact at desktop and mobile viewports. It audits WCAG 2.0/2.1 A/AA and axe best-practice rules, fails publication on critical or serious findings, and checks that keyboard Tab reaches a visible control with a visible focus treatment. These automated checks are a practical regression screen, not a WCAG conformance assessment, accessibility certification or substitute for assistive-technology testing and human review. The workflow installs axe-core only in its disposable CI runner; it is not shipped in the public website artifact.


## Stage 39 — provider editor interaction regression

The Chromium browser suite now exercises the provider service editor's temporary draft lifecycle: missing price amount/unit validation, successful fixed-price draft creation, duplicate-service prevention, explicit Dublin City coverage selection, non-submission review messaging and draft removal. Tests use synthetic values in an isolated browser page only; no provider data is transmitted or stored. These checks complement the Stage 38 accessibility regression screen and do not activate a live application or backend.


## Stage 40 — release record accuracy

The static smoke suite now checks that the README describes Stage 37 browser checks as completed, records the successful Stage 39 deployment, and contains no stale “pending verification” statement. This prevents a successful release from being documented as unfinished. The check validates repository documentation only; it does not query GitHub Actions or independently establish deployment status. The linked run record is the evidence for the reported deployment result.


## Stage 41 — duplicate-service re-selection regression

The provider-editor Chromium test now changes to a different service and then re-selects the service already present in the temporary draft before checking that the add action is disabled. This exercises the actual selection-change path rather than relying on an already-selected radio control. Synthetic browser data only; no application is submitted or stored.


## Stage 42 — customer search and directory interaction regression

The Chromium suite now checks service-search aliases (including “sparky” and “plumber”), unmatched and blank queries, accessible match highlighting, direct category selection, required directory filters, honest no-live-listings messaging, changed-area results and a second service/area combination. All interactions run with synthetic inputs in the isolated static artifact; they do not contact providers, transmit searches or create customer records. These checks verify the preview behaviour only, not live provider availability.


## Stage 43 — search normalization regression

The homepage browser tests now additionally verify case-insensitive service search and two more realistic aliases: “bike repair” and “landscaper”. These checks run in desktop and mobile Chromium against the built static site and use no external services or customer data.

## Stage 44 — whitespace and punctuation search regression

The homepage browser suite additionally checks that surrounding/repeated whitespace is collapsed and punctuation between service terms is normalized (for example, “plumbing / heating”). These are synthetic desktop/mobile Chromium checks against the static artifact; they do not send searches to a server or imply live provider availability.

## Stage 45 — diacritic-insensitive search regression

The homepage browser suite additionally checks that an accented service query (for example, “électrician”) matches the corresponding unaccented catalogue term. This exercises the existing Unicode normalization path in desktop and mobile Chromium using synthetic input only; it does not add provider records or transmit search data.

## Stage 46 — cross-category service alias coverage

The homepage browser suite now exercises additional everyday search terms across building trades, cleaning, moving, vehicle services, business/digital services and events/creative services. These synthetic alias cases run at desktop and mobile sizes against the static artifact; they validate category matching only and do not imply that providers in those categories are currently listed or available.
