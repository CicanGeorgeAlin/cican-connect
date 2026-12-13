# CICAN CONNECT — Platform Security Architecture Review

**Review type:** Repository/source review and design assessment  
**Status:** Preliminary; NOT a penetration test, independent certification, legal opinion, or production-readiness approval  
**Reviewed baseline:** Default branch at Stage 35 preparation, including migrations 0001–0012, current Supabase setup/install plans, security test plan, publication/evidence/privacy designs, PostgreSQL CI and Pages workflow.  
**Environment:** GitHub Pages static site; founder-shared Supabase dashboard observations for disposable `cican-connect-dev`. No Supabase migration has been executed.

## 1. Executive decision

**Decision: NO-GO for live provider/customer data, uploads, applications, enquiries, or public provider publication.**

The repository has meaningful defensive design elements: private-schema separation, revocation of direct browser/service-role access to private tables, forced RLS on the inspected private tables, narrowly scoped authenticated SECURITY DEFINER RPCs, server-side role checks, append-only audit triggers, controlled vocabularies, owner-scoped edits, optimistic version checks, and synthetic PostgreSQL integration coverage.

Those controls are still unverified in the actual Supabase environment. The GitHub CI database is a disposable PostgreSQL 16 instance with synthetic Supabase-compatible roles/auth stubs. It does not reproduce Supabase Auth, Data API exposure, hosted role ownership, dashboard configuration, production key handling, storage, network abuse, or operational recovery.

No publication endpoint, live evidence upload/storage/scanning pipeline, real reviewer workbench, live privacy intake, incident alerting, monitored support channel, or tested backup/restore capability has been established. The site remains a static GitHub Pages experience and previews remain demonstrations.

## 2. Scope and evidence standard

This review separates:
- **Implemented in repository:** code or configuration directly inspected.
- **Synthetic-tested:** a path exercised in disposable PostgreSQL or static CI.
- **Dashboard-observed:** a founder-shared Supabase settings screenshot recorded in project documentation.
- **Design-only:** a proposal or workflow document without deployed implementation.
- **Not verified:** requires live environment inspection, independent specialist review, or operational evidence.

The source review included the migration inventory 0001–0012, installation and setup plans, read-only post-install checks, security test plan, package/evidence/publication designs, static smoke checks and GitHub Actions workflows. This review does not assert that every line of every external service configuration has been tested.

## 3. System map and trust boundaries

### Current deployed boundary
1. Visitor browser → static GitHub Pages files.
2. Client-side service taxonomy/search and demonstration previews → local browser state only.
3. GitHub Actions → static smoke tests and deployment; separate PostgreSQL 16 synthetic integration workflow.
4. Supabase project → exists as a founder-controlled Free development project according to recorded dashboard observations, but is not connected to the website and has no migrations applied.

### Intended future boundary (not live)
1. Provider browser → Supabase Auth session.
2. Authenticated browser → narrowly granted RPC entry points only.
3. SECURITY DEFINER functions → private application/reviewer tables with explicit identity, ownership, role, version and state checks.
4. Independent moderation and evidence review → approved, version-bound public package.
5. Publication transaction → curated public projection only.
6. Anonymous visitor → read-only public directory projection.

The future design must not let browser clients access private schemas, directly write moderation state, upload untrusted evidence into public storage, or hold service-role credentials.

## 4. Controls found in the repository

| Area | Observed repository control | Evidence limit |
|---|---|---|
| Private data | Migration 0001 creates `private`, revokes schema access from public/anon/authenticated/service_role, enables and forces RLS on initial private tables, revokes direct table grants. | Must verify effective privileges and function-owner behaviour in hosted Supabase. |
| Public directory | `public.provider_directory` is a separate projection with SELECT-only browser grants and a read policy. | No publication function exists; projection contents and actual API exposure remain untested. |
| RPC boundary | Inspected RPCs use SECURITY DEFINER and empty `search_path`; functions explicitly qualify object names and perform auth/ownership/role checks. | Every function owner, EXECUTE grant, nested call and hosted role interaction needs independent review. |
| Reviewer authority | Migrations add reviewer/senior-moderator hierarchy, conflict declarations, second-review configuration and reviewer suspension/expiry. | Initial senior-moderator bootstrap is database-owner controlled; shared owner sessions cannot prove the human actor. |
| Audit | Review and role audit events have append-only triggers and private access controls. | Trigger bypass/owner privileges, partition/backup behaviour, audit completeness and operational review are not proven. |
| Provider editing | Profile/service/area RPCs check owner, approved_limited state, expected version and controlled vocabularies; declarations remain pending. | Live Auth identity, race conditions under hosted load and every state transition need tests. |
| Consent records | Submission requires current server-managed notice/terms versions and separate affirmative acknowledgements/accuracy confirmation. | Real notices/terms are not approved or configured; no live collection point exists. |
| CI | Workflow applies migrations 0001–0012 to PostgreSQL 16 with synthetic roles/auth stub and executes workflow tests. | Not equivalent to Supabase-hosted testing or complete threat coverage. |
| Deployment | Pages workflow uses read-only contents permission, Pages write and OIDC token for deployment; static smoke tests run before publish. | Third-party action pinning, dependency/supply-chain policy, artifact contents and repository branch protections require review. |

## 5. Priority findings and risk register

Severity labels are qualitative project priorities, not CVSS scores. Probability is an engineering judgement under the currently unconnected state.

| ID | Priority | Finding / risk | Required treatment |
|---|---|---|---|
| S01 | Critical launch blocker | No live Supabase compatibility/security validation. Hosted role defaults, RLS, grants, function owners and Data API exposure may differ from the synthetic harness. | Complete independent SQL review and controlled disposable-project validation before any live collection. |
| S02 | Critical launch blocker | No publication transaction/RPC exists. Provider approval and service declarations cannot yet be safely transformed into a public listing. | Implement a separately reviewed atomic publication gate bound to exact approved package version and provider confirmation. |
| S03 | Critical launch blocker | No evidence upload, quarantine, malware scanning, private object storage, signed access or deletion pipeline exists. | Do not accept files. Design and test isolated upload pipeline, content validation, least-privilege storage policies, retention and purge. |
| S04 | High | SECURITY DEFINER functions are a high-impact trust boundary. A mistaken owner, grant, search path, nested function or trigger can bypass intended controls. | Independently inspect every function and trigger, owner, EXECUTE grant, default privilege, schema USAGE, dynamic SQL and call graph. |
| S05 | High | Current publication/evidence/package policy is substantially design-only; no immutable package snapshot/hash or reviewer binding is implemented. | Build canonical immutable snapshots, hash and exact-version sign-off only after policy and independent reviewer authority are approved. |
| S06 | High | Database-owner actions without JWT identity are correctly labelled unattributed, but cannot provide individual accountability. | Use named, MFA-protected, individual operator identities and audited privileged access; avoid shared admin sessions. |
| S07 | High | No demonstrated tested backup/export and restore path for the Free Supabase project. | Keep project disposable and synthetic-only. Demonstrate export, protected storage and restore before non-disposable data. |
| S08 | High | No operational incident monitoring, alerting, on-call ownership or live reporting route exists. | Establish accountable monitored route, access controls, escalation and rehearsal before data collection. |
| S09 | High | No live privacy-rights intake, retention execution or deletion/cascade process exists. | Approve processing purposes, controller/processor roles, retention schedule and operational rights workflow before collection. |
| S10 | High | No rate limiting, bot/abuse controls, signup throttling, email verification, MFA policy or account-recovery test is evidenced. | Add server-side abuse controls and test enumeration, credential stuffing, spam, resource exhaustion and recovery abuse. |
| S11 | High | Public projection includes JSON fields for contact, pricing, evidence labels and approved services/areas; future publisher must enforce strict field-level allowlists and rights. | Publish only validated, explicitly approved values; reject private notes, direct evidence references and unsupported claims. |
| S12 | Medium | GitHub Actions uses major-version action tags (checkout/configure-pages/upload-pages/deploy-pages); dependency provenance and pinning policy are not evidenced. | Pin actions to reviewed immutable commit SHAs, automate updates, review permissions and protect main. |
| S13 | Medium | Pages artifact uploads repository root (`path: .`). Future accidental files could be published if introduced. | Use an explicit allowlisted build/output directory and test artifact contents. |
| S14 | Medium | Static smoke checks are textual/regression checks; they do not prove browser security, headers, accessibility, runtime behaviour or backend access control. | Add browser-level tests, header checks, dependency/secret scans and independent security testing. |
| S15 | Medium | No live log retention, alert review, anomaly detection or operational access review is established. | Define minimised logs, retention, access, review cadence and incident correlation before launch. |
| S16 | Medium | Public listing freshness, service scope and evidence expiry are not implemented as live scheduled controls. | Establish policy-backed expiry/recheck, automatic suppression and visible update timestamps before listing. |

## 6. Required architecture controls before a backend connection

### Identity and sessions
- Require verified provider accounts and robust recovery; assess MFA for reviewers and privileged operators.
- Derive identity only from the verified server-side Auth context, never caller-supplied user IDs or role labels.
- Test revoked, expired, malformed and missing sessions against every RPC.
- Prevent account enumeration and abuse through rate limits and generic responses where appropriate.

### Database and RPC
- Independently review all 12 migrations and test harness for hosted Supabase behaviour.
- Verify function ownership, EXECUTE grants, default privileges, RLS bypass behaviour, trigger ownership, extension functions, schema usage and all SECURITY DEFINER call paths.
- Keep `private` out of Data API exposed schemas; keep automatic exposure of new tables OFF.
- Verify anon/authenticated/service_role direct private table and sequence privileges are absent.
- Confirm only intended public projection reads are granted.
- Ensure all owner-scoped writes lock the relevant parent row and enforce expected version to avoid lost updates.
- Ensure all state changes and audit writes occur in one transaction; failed audit write must roll back the state change.
- Treat database-owner operations without a verified operator identity as unattributed.

### Evidence and publication
- No file intake until private storage, quarantine, file type/size limits, malware scanning, metadata stripping, signed access, retention and deletion are implemented and tested.
- Evidence decisions must be claim-specific, scope-specific, time-bounded and source-attributed.
- Public labels must be generated from controlled approved templates, never copied from free-text reviewer notes.
- Provider contact and image rights require explicit, version-bound permission.
- Publication must be atomic, independently authorised, conflict-free, bound to an immutable package hash and exact provider confirmation.
- Any material edit, evidence expiry, complaint, restriction or permission withdrawal must invalidate or pause the relevant public state through a tested workflow.

### Hosting and supply chain
- Keep Pages static and free of privileged credentials.
- Pin GitHub Actions to immutable reviewed SHAs; use least-privilege workflow permissions and environment protection.
- Protect `main` with review and required CI; use secret scanning and dependency alerts.
- Publish only a dedicated allowlisted build directory, not repository root.
- Review headers, CSP, external links, forms, analytics and third-party scripts before any live data flow.

### Privacy and operations
- Determine processing purposes and lawful bases, controller/processor roles, international transfer position, retention periods and data-subject workflows before collection.
- Do not use consent as a catch-all lawful basis; distinguish acknowledgement of a notice from consent.
- Establish a monitored complaint/privacy/incident contact route and named responsibility.
- Demonstrate backup/export, restore, deletion, incident response and business continuity exercises.
- Keep provider applications, customer enquiries, uploads and reviews disabled until all launch gates pass.

## 7. Verification plan — synthetic tests still required

The following are proposed test cases, not claims that they have all passed:

1. Anonymous cannot enumerate or read private tables through REST or GraphQL.
2. Authenticated user has no direct private schema usage or table/sequence grants.
3. Service role cannot read private applications, reviewer roles, evidence metadata or audit tables.
4. Service role cannot write the public directory directly.
5. Every SECURITY DEFINER function has expected owner, empty search path and exact EXECUTE grants.
6. Anonymous execution of every authenticated RPC is denied.
7. Applicant A cannot access or mutate Applicant B's records.
8. Applicant cannot set application status, reviewer identity, approval scope or publication timestamp.
9. Reviewer cannot decide own case or act after expiry/suspension/revocation.
10. Conflicted reviewer cannot act on the conflicted case.
11. Independent second review requires a distinct eligible reviewer and preserves both actor identities.
12. Senior moderator controls cannot be self-assigned or self-promoted.
13. Missing/stale notice, terms or review-policy version is rejected.
14. Profile/service/area stale-version writes fail without partial changes.
15. Concurrent owner edits cannot overwrite a newer catalogue/profile version.
16. Every state change and audit event commit or roll back atomically.
17. Audit UPDATE/DELETE attempts fail for all relevant roles, including service_role.
18. Trigger functions cannot be bypassed by unexpected role ownership or replication/session settings.
19. Invalid, oversized, malformed and hostile text input is safely rejected/encoded.
20. No SQL injection path exists through dynamic SQL, search terms, slugs or JSON fields.
21. Public projection contains only explicitly allowlisted approved fields.
22. No publication occurs without exact provider confirmation and independent package approval.
23. Any package mutation changes canonical hash and invalidates prior confirmation.
24. Evidence object access is private, signed, short-lived and authorised per case.
25. Upload tests reject spoofed MIME, oversized, malformed, executable and malware test files.
26. Evidence deletion removes object versions, derived previews and cache copies according to approved policy.
27. Rate limits constrain signup, RPC calls, password recovery and public search abuse.
28. Account recovery cannot bypass reviewer MFA or privilege checks.
29. Logs contain no passwords, tokens, private evidence contents or unnecessary personal data.
30. Export/restore, deletion, incident escalation and service recovery are rehearsed and independently checked.

## 8. GitHub workflow observations

The inspected PostgreSQL workflow:
- uses a disposable PostgreSQL 16 service;
- creates synthetic Supabase-compatible roles and an `auth.uid()` stub;
- applies migrations 0001–0012 in order;
- checks controlled taxonomy counts and runs synthetic workflow tests;
- has `contents: read` permission.

The inspected Pages workflow:
- has `contents: read`, `pages: write` and `id-token: write`;
- runs the static smoke script before deployment;
- uploads the repository root as the Pages artifact;
- uses version tags rather than immutable action SHAs.

The final Stage 34 Pages run 49049445588 completed successfully, including static smoke tests, Pages configuration, artifact upload and publication. This does not establish a successful Stage 34 database workflow at that SHA, nor does it test Supabase.

## 9. Ordered remediation gates

**Gate A — independent SQL/security review**
- Review migrations 0001–0012, tests, functions, triggers, owners, grants and Supabase-specific behaviour.
- Resolve every critical/high finding and document reviewer sign-off.

**Gate B — disposable hosted validation**
- Confirm exact project identity and disposability.
- Agree a Free-plan-compatible recovery/export approach.
- Obtain explicit founder approval before any SQL execution.
- Apply in controlled order only after all existing installation-plan gates are met.
- Run read-only checks and authenticated cross-account tests; stop on unexpected results.

**Gate C — operational security**
- MFA, named reviewer identities, protected GitHub branch, pinned actions, secrets/dependency scanning, abuse controls, monitored incident and privacy routes, tested restore.

**Gate D — evidence and publication**
- Build and test private evidence storage/scanning, immutable package snapshots, rights controls, independent approval and atomic publication.

**Gate E — legal/privacy and launch**
- Approve notices/terms, lawful bases, controller/processor mapping, retention, rights operations, complaints and transparency.
- Complete accessibility, browser, performance and independent security tests.
- Obtain explicit founder launch approval.

Until all gates pass, retain the static demonstration-only experience and do not collect real personal data.

## 10. Explicit limitations and current decision

- No SQL was run and no Supabase settings were changed.
- No live Supabase API/RLS/Auth/storage test was performed.
- No penetration test, vulnerability scan or external audit was performed.
- No legal compliance, GDPR compliance, security certification or production-readiness claim is made.
- No publication, evidence upload, provider application, customer enquiry or real-data workflow is activated.
- The Free Supabase project's recorded dashboard state is an observation from founder-shared screenshots, not a current independent live inspection.

**Final Stage 35 decision: NO-GO for production or real personal-data processing. Continue design and synthetic verification only.**
