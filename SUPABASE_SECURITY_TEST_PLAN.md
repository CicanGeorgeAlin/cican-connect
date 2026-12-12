# CICAN CONNECT — Supabase Security Test Plan

**Status:** Local PostgreSQL integration harness added to GitHub Actions; no Supabase project is connected and no tests against a live Supabase backend have been run.  
**Test data:** Synthetic accounts and fictional businesses only.

## 1. Scope

This plan tests the access boundary described in `BACKEND_DECISION.md` and the starter schema in `supabase/migrations/0001_private_provider_schema.sql`.

The migration is deliberately conservative:
- private application, reviewer, service, area, evidence and audit tables live in a non-exposed `private` schema;
- browser roles `anon` and `authenticated` receive no schema usage or table privileges there;
- row-level security is enabled and forced on private tables, with no browser-role policies;
- the only browser-readable table is `public.provider_directory`, containing curated, provider-approved display fields;
- browser roles receive SELECT only on that public projection;
- no browser or service role has direct privileges on private tables; application operations must use narrowly scoped, reviewed SECURITY DEFINER workflows; the service-role key must never be embedded in the website.

This is a safe starting boundary, not a complete working application. Do not grant direct browser access to private tables to make a UI easier.

## 2. Synthetic test identities

Create only after the founder has created and controls a Supabase test project:
- Anonymous visitor (no account).
- Applicant A.
- Applicant B.
- Reviewer.
- Senior moderator.
- Server-side test process using a secret held only in the server environment.

Use fake email addresses under a reserved example domain, fictional business names and no real contact details or documents.

## 3. Required deny/allow tests

| ID | Identity | Attempt | Expected result |
|---|---|---|---|
| P01 | Anonymous | Read `private.provider_applications` | Denied: schema/table inaccessible |
| P02 | Applicant A | Read private schema directly | Denied |
| P03 | Applicant A | Read Applicant B's application | Denied |
| P04 | Applicant A | Insert/update/delete private application directly | Denied |
| P05 | Applicant A | Change own application status to approved | Denied |
| P06 | Applicant A | Assign self reviewer role | Denied |
| P07 | Reviewer | Read private application table directly from browser | Denied in this initial architecture; reviewer operations must use a server-side authorised workflow |
| P08 | Anonymous | Read `public.provider_directory` | Allowed; published projection only |
| P09 | Anonymous | Insert/update/delete `public.provider_directory` | Denied |
| P10 | Applicant A | Read public provider directory | Allowed |
| P11 | Authenticated applicant | Read private evidence files/storage | Denied; no upload bucket is part of this migration |
| P12 | Server workflow | Publish a provider without recorded provider publication confirmation | Must be rejected by application logic |
| P13 | Server workflow | Publish pending/rejected service or area claims | Must be rejected |
| P14 | Server workflow | Copy private contact, evidence references or reviewer notes into public projection | Must be rejected by publication validation |
| P15 | Server workflow | Modify or delete an earlier review event | Must be rejected; audit history is append-only by application design and DB grants |
| P16 | Reviewer | Approve own application | Must be rejected or require documented independent second review |
| P17 | Any browser user | Access service-role/secret key in page source, network response or repository | Must not be present; treat any exposure as an incident and rotate the key |
| P18 | Anonymous | Enumerate private table names or read private rows through REST/GraphQL | No private data or usable private API exposed |

## 4. Required RPC workflow tests

The second migration adds authenticated server-side functions for submission, review-state changes and applicant withdrawal. These functions are still untested against a Supabase project.

| ID | Identity | Attempt | Expected result |
|---|---|---|---|
| R01 | Anonymous | Execute `submit_provider_application` | Denied: no execute grant and authentication is required |
| R02 | Applicant A | Submit with all required fields and current notice/terms versions | Creates a private `submitted` application and minimal audit event |
| R03 | Applicant A | Submit without accuracy confirmation, privacy-notice acknowledgement, provider-terms acceptance or notice/terms version | Rejected |
| R04 | Applicant A | Call reviewer decision RPC | Rejected: reviewer role required |
| R05 | Applicant A | Withdraw own submitted application | Allowed; status becomes withdrawn and audit event is appended |
| R06 | Applicant A | Withdraw Applicant B's application | Rejected as not found |
| R07 | Reviewer | Move another applicant's reviewable application to `under_review` or `needs_information` | Allowed only with reviewer role and reason/policy version |
| R08 | Reviewer | Approve or decline own application | Rejected: independent review required |
| R09 | Reviewer | Set an arbitrary or invalid status | Rejected |
| R10 | Reviewer | Review a withdrawn, declined or already-final application | Rejected |
| R11 | Applicant | Call review RPC after changing profile metadata to claim reviewer | Rejected; reviewer role comes from server-managed private table |
| R12 | Browser role | Directly insert/update/delete private application or audit tables | Denied |
| R13 | Service role | Update or delete a review event | Rejected by append-only trigger |
| R14 | Any browser user | Execute an RPC without a valid authenticated session | Rejected |
| R15 | Anonymous | Read public provider projection | Allowed; only deliberately curated public fields |
| R16 | Applicant | Inspect public directory after own application submission | No automatic publication; no row appears until a separate reviewed publication process exists |

The repository includes a disposable PostgreSQL 16 integration harness in `supabase/tests/` and `.github/workflows/database-tests.yml`. The initial run **48916355979** passed on commit `62871f6934717649a75b585c157390abfc1cdd7c`. The expanded run **48916684724** passed on commit `3006476099177e64f6635c3b5e6c4657720c1c38`: both migrations applied and the expanded synthetic integration suite passed. This is a local PostgreSQL integration test, not a live Supabase test. It does not validate Supabase Auth/API exposure settings, production secrets, backup/restore or every P-/R-series case. A static text check is not an access-control test.

## 5. Tests required before a real application endpoint

1. Confirm `private` is not in Supabase's exposed schemas/API configuration.
2. Confirm `anon` and `authenticated` have no USAGE on `private` and no table privileges.
3. Confirm RLS is enabled and forced for every private table.
4. Confirm no permissive RLS policies were accidentally added to private tables.
5. Confirm public directory has SELECT only for browser roles.
6. Inspect the public projection with synthetic data and verify it contains only explicitly approved fields.
7. Test applicant ownership, reviewer assignment and publication decisions through server-side handlers.
8. Test server-side handlers with missing, invalid, expired and revoked sessions.
9. Test reviewer MFA, role revocation, rate limits, abuse protection and account recovery.
10. Test audit events for approval, decline, evidence outcome, publication, pause and removal.
11. Test export, restore, deletion and retention workflows.
12. Run dependency, secret-scanning and security-header checks before launch.

## 6. Design gaps deliberately left for the next implementation stage

The SQL file is a schema scaffold, not an end-to-end onboarding product. It does not yet implement:
- applicant sign-up or account recovery;
- server-side application submission/edit functions;
- reviewer assignment and independent approval workflow beyond the initial role-checked decision RPC;
- immutable audit-event enforcement via database triggers;
- a validated publication function;
- customer enquiries or reviews;
- file upload, scanning, evidence retention or deletion;
- privacy notice and consent/version capture at a live point of collection;
- production backup/restore and incident response.

Do not solve these gaps by exposing private tables or placing a service-role key in browser code.

## 7. Go/no-go rule

No real provider applications, evidence uploads or customer enquiries until every required test above has a recorded pass, the operational privacy/legal review is complete, a monitored contact and complaint route exists, and the founder explicitly approves the live collection stage.


## 8. Local PostgreSQL CI harness

Files: `supabase/tests/bootstrap.sql`, `supabase/tests/workflow.sql`, and `.github/workflows/database-tests.yml`. The workflow starts a disposable PostgreSQL 16 service, creates synthetic `anon`, `authenticated` and `service_role` roles plus a minimal `auth.uid()` stub, applies all twelve committed migrations in order (0001–0012), asserts that the active registry contains exactly 73 service identifiers and four Dublin service-area identifiers, and runs the synthetic role/workflow/affirmative-acceptance integration suite.

The database is ephemeral and contains no real people or provider data. Passing this suite validates migration execution and only the specific paths exercised by the tests against PostgreSQL. It does not validate Supabase Auth, Supabase API exposure settings, production secrets, backup/restore, browser security, legal compliance or every P-/R-series case. It is not a live Supabase security test. The Pages workflow is separate and checks the static website before publishing it.

## 9. Expanded local integration cases

The expanded `supabase/tests/workflow.sql` adds:
- Applicant may withdraw their own reviewable application.
- Submission is rejected when accuracy confirmation is false.
- Submission is rejected when the privacy notice version is missing.
- Reviewer cannot review an application submitted by the same account.
- Arbitrary review status values are rejected.
- Anonymous visitors can read the public directory projection but cannot write to it.
- Authenticated applicants cannot write to the public directory projection.
- Final application decisions cannot be reopened by a reviewer.
- Applicants cannot withdraw after a final decision.
- Audit DELETE is rejected as well as UPDATE.

These checks run only in the disposable PostgreSQL 16 CI database using synthetic identities. Expanded workflow **48916684724** completed successfully on 12 December 2026. A further test expansion is now committed as `2108bcf94b0a546344a8d35fd2bf45f4b09acbf1`; it adds authenticated public-projection write denial, final-decision non-reopening, withdrawal-after-final-decision denial and audit DELETE rejection. Its CI result must be checked before those four new cases are marked passed. Do not describe the entire P01–P18/R01–R16 plan as complete because many listed cases remain design requirements or require the real Supabase environment.


## 11. Explicit acknowledgement and terms acceptance

The submission RPC now requires three separate affirmative inputs: acknowledgement that the current privacy notice was presented, acceptance of the current provider terms, and confirmation that the application information is accurate and the applicant is authorised to submit it. It also checks both submitted document version identifiers against the server-managed private.active_application_documents record; browser-supplied stale or invented versions are rejected. The private application record stores separate timestamps for privacy-notice acknowledgement and provider-terms acceptance, alongside the exact versions presented. A privacy-notice acknowledgement is a record of receipt, not a claim that the privacy notice itself is consent to processing. The disposable PostgreSQL integration suite rejects submission if either acknowledgement or terms acceptance is false. Both negative cases and a persistence check for the exact notice/terms versions plus acknowledgement timestamps passed in workflow **48917820438** on 12 December 2026, along with successful application of both migrations and the remaining synthetic integration tests. These fields and checks remain prototype scaffolding until independently reviewed and tested in the actual selected backend.


## 12. Latest end-to-end local CI verification

PostgreSQL 16 workflow **48917565908** completed successfully on 12 December 2026 for the updated repository state. The workflow created the synthetic Supabase-compatible roles and auth stub, applied migrations 0001 and 0002, and passed the full synthetic workflow test step. This includes the new negative cases for missing privacy-notice acknowledgement and missing provider-terms acceptance. This remains a disposable local PostgreSQL integration test and does not establish live Supabase compatibility, API exposure settings, production readiness, or completion of all P01–P18/R01–R16 cases.


## 13. Acknowledgement evidence persistence verification

The suite now inspects the synthetic Applicant A record after submission and confirms that the exact `privacy-v1` and `terms-v1` versions are stored, and that `privacy_notice_acknowledged_at`, `provider_terms_accepted_at` and `accuracy_confirmed_at` are non-null. This persistence assertion passed in workflow **48917820438** on 12 December 2026. No real provider data is used.


## 14. Server-managed active document versions

The application submission RPC must not trust a document version supplied by the browser merely because it is non-empty. Migration 0001 now defines private.active_application_documents, a private single-row configuration record for the current privacy notice and provider terms versions. It is included in the private-schema deny-by-default/RLS setup and is writable only by the database owner; the service_role used by server-side application operations has no table privileges on this configuration. Migration 0002 compares both submitted version identifiers with this active record and rejects submission if the record is not configured or either version is stale/mismatched. The disposable integration suite seeds synthetic privacy-v1 and terms-v1 values as the database owner and verifies a stale version is rejected and the service_role cannot modify the active configuration. This does not itself approve or publish legal documents; the real versions must be selected only after the actual notice and terms are reviewed and approved.


## 15. Active document version integrity — CI result

PostgreSQL 16 workflow **48924288063** completed successfully on 12 December 2026. Both migrations applied and the full synthetic integration suite passed. It verifies that a browser-supplied stale privacy-notice version is rejected and that the server-side service_role cannot update the active document-version configuration. The active configuration is seeded only by the database owner in CI. The run is a disposable local PostgreSQL test, not a live Supabase test; the real legal documents and active version identifiers remain unconfigured.


## 16. Least-privilege service-role boundary

The schema migration now revokes schema usage and all direct table/sequence privileges on the private schema from anon, authenticated and service_role. The current SECURITY DEFINER RPCs execute in the database-owner context and perform their own authentication, ownership or reviewer-role checks. The service_role retains read-only access to the public provider projection but no direct write grant; future publication must be implemented as a reviewed, audited transaction rather than a broad service-role table write. CI checks that service_role cannot read private applications or insert directly into the public directory. This is a local PostgreSQL role simulation; validate exact Supabase grants and function ownership in a dedicated project before any live data.


## 17. Least-privilege CI verification

PostgreSQL 16 workflow **48924434410** completed successfully on 12 December 2026. Both migrations applied and the complete synthetic workflow test step passed after direct private-schema access was revoked from anon, authenticated and service_role, and direct service_role writes to the public provider projection were removed. The suite confirmed that the SECURITY DEFINER application workflows still operate, while service_role cannot directly read private applications, change active legal-document versions or write public directory rows. The Pages workflow **48924437978** also passed all deployment stages, including static smoke tests. These are local PostgreSQL role simulations and static-site tests, not validation of a live Supabase project.


## 18. Server-managed reviewer policy version

Reviewer decisions now compare the supplied policy version with a private, database-owner-managed active review-policy record. The reviewer RPC rejects missing configuration and stale or invented policy identifiers before changing application status or writing the audit event. The disposable PostgreSQL suite seeds a synthetic policy-v1 and verifies a reviewer cannot submit policy-old. This ensures the audit record cannot merely echo an arbitrary version supplied by the caller. The actual moderation policy and active version remain subject to founder approval and operational review.


## 19. Reviewer policy version CI result

PostgreSQL 16 workflow **48924575673** completed successfully on 12 December 2026. Both migrations applied and the complete synthetic workflow suite passed, including rejection of a reviewer decision that supplies a stale or invented policy version. The active reviewer-policy version is stored in a private, database-owner-managed record; the decision RPC checks it before changing application status or writing the audit event. Pages workflow **48924575652** also passed all static smoke checks and deployment stages. This remains local CI evidence, not live Supabase validation or approval of the real moderation policy.


## 20. Reviewer role administration and audit

Migration 0003 adds a private reviewer-role event table and a database trigger that records reviewer-role assignment, change and revocation. Each event stores the affected user UUID, event type, old/new role, an actor UUID from auth.uid() for authenticated changes, an explicit actor_identity_source, the database session role, and timestamp. Database-owner actions without a JWT identity are marked unattributed; assigned_by is not treated as proof of the human actor. The log has no browser/service-role grants and rejects UPDATE/DELETE. The role table remains manually provisioned by a database owner; there is no self-service role-assignment RPC. Database-session identity is not proof of the human operator when a shared administrative connection is used, and a manually supplied assigned_by value is not independently authenticated. Production administration therefore still requires named individual access, MFA, restricted database-owner access and an independently reviewable administrative audit trail.

At the time of the original migration-0003 role audit, the review RPC treated `reviewer` and `senior_moderator` identically. Migration 0006 supersedes that limitation with the distinct triage/final-decision permissions documented in sections 25–26.

The disposable PostgreSQL workflow must apply migrations 0001, 0002 and 0003 and test role assignment, role change, revocation and append-only role audit behaviour. These tests are not evidence of live Supabase dashboard identity, role provisioning or production audit coverage.


## 21. Reviewer-role audit — PostgreSQL CI result

PostgreSQL 16 workflow **48935538003** completed successfully on 12 December 2026. All three migrations applied, and the synthetic workflow integration suite passed. It verified that reviewer-role assignment creates an audit event with the expected subject, assigned role, supplied assigning-user UUID and database session role; a role change is recorded with old/new roles; revocation is recorded; and the role audit rejects UPDATE and DELETE. A further negative-test set in the follow-on workflow **48935538003** also verified that service_role cannot read reviewer assignments, assign a reviewer role, or read the reviewer-role audit log. This is a disposable PostgreSQL simulation only. It does not validate Supabase Dashboard identity, production administration, MFA, audit export/retention, or whether the supplied assigning-user UUID truthfully identifies a human operator.


## 22. Reviewer conflict declarations and two-person application approval

Migration 0004 adds a private, append-only reviewer_conflicts record and the authenticated `public.declare_reviewer_conflict` RPC. Only a user with a reviewer role can declare a conflict against an existing application. Conflict types are controlled values (family relationship, personal relationship, financial interest, prior involvement, other); the declaration is written to the immutable review event history. A reviewer with a declared conflict for an application is blocked from taking review action on that application. There is deliberately no browser-accessible conflict deletion or clearance function; any correction/administrative resolution needs a separately designed, independently audited process.

The same migration adds private.application_review_controls. A database-owner-managed flag can require independent approval for a particular application, with a reason code and configuring account recorded. When the first reviewer selects approved_limited, the application moves to pending_independent_review rather than final approval. The first reviewer cannot complete the second decision. A different, unconflicted reviewer must record the final approved_limited or declined decision; both reviewer IDs and timestamps are stored, and the transitions are written to review_events. This is an application decision gate only: it does not publish a profile or replace the separate provider-profile publication approval/consent process. Declines and non-final review actions are not currently subject to the second-approval gate; only approvals explicitly flagged by the database owner are held for a second reviewer.

The disposable PostgreSQL suite tests conflict declaration, blocking of the conflicted reviewer, action by a different reviewer, provisional approval, rejection of same-reviewer second approval, completion by a distinct reviewer, and persistence of both reviewer identities. It also checks that service_role cannot read the private conflict/control tables. These tests are not live Supabase tests and do not prove that the declared conflicts are exhaustive or independently verified. Real operation needs a conflict declaration policy, periodic renewal, a safe correction process, named reviewer identities, and independent oversight of database-owner configuration.


## 23. Independent-review control configuration audit and withdrawal

Migration 0005 adds a private append-only configuration audit for database-owner-managed independent-review requirements. Configuration changes record the application, requirement flag, reason code, supplied configuring account, database session role and timestamp. The service_role has no direct access. Once a first reviewer has recorded a provisional approval, the requirement flag/reason/configuring identity cannot be changed and the control record cannot be deleted. Configuration must be created while the application is still in a reviewable state. This makes the independent-review gate harder to bypass accidentally or silently, but does not independently authenticate the human operator behind a database-owner session.

The applicant withdrawal RPC now permits withdrawal from pending_independent_review, so a provider is not trapped waiting for a second reviewer. The disposable PostgreSQL suite checks the configuration audit, denies service-role access, rejects changes to the requirement after first approval, protects the audit log against UPDATE/DELETE, and verifies applicant withdrawal while the second review is pending.


## 24. Independent review configuration hardening — CI result

PostgreSQL 16 workflow **48971513349** completed successfully on 12 December 2026. All five migrations applied and the full synthetic workflow integration test step passed. The added assertions verified that the database-owner-configured independent-review requirement is written to a private audit record; service_role cannot read that audit; the requirement cannot be switched off after the first reviewer records a provisional approval; the configuration audit rejects UPDATE and DELETE; and an applicant can withdraw while the application awaits the second reviewer. The existing two-person approval and declared-conflict checks also passed. GitHub Pages deployment **48971513440** passed all static smoke checks and publication stages.

These results apply only to the disposable PostgreSQL 16 harness and static GitHub Pages deployment. They do not prove live Supabase compatibility, authenticate a human operator behind a database-owner session, validate a real-world conflict declaration, or implement public-profile publication. The independent-review requirement is currently applied only when a trusted database owner explicitly configures it for an application.


## 25. Reviewer authority hierarchy and role audit attribution

Migration 0006 makes the reviewer roles materially different. An ordinary reviewer can move an application into review, request information, and submit an approval recommendation only when an application has an explicitly configured independent-review requirement; that recommendation moves the case to pending_independent_review. A reviewer cannot approve an unflagged application or decline an application. Only a senior_moderator can make final approvals/refusals or complete the second decision on an independently reviewed application.

Senior moderators can grant and revoke ordinary reviewer access using authenticated assign_reviewer_role and revoke_reviewer_role RPCs. These functions cannot create, promote, revoke or self-modify senior_moderator roles. Initial senior-moderator bootstrap and later senior-role changes remain a founder/database-owner operation. The role table remains inaccessible to browser/service roles.

The role audit no longer trusts the mutable reviewer_roles.assigned_by value as proof of actor identity. It records auth.uid() when the change is performed through an authenticated RPC and labels database-owner changes with no authenticated user as database_owner_session_unattributed. It also records session_user, which identifies the database session role, not necessarily the human operating a shared SQL editor session.

The synthetic PostgreSQL suite covers reviewer triage, denial of reviewer final approval/refusal, senior-moderator final decisions, reviewer grant/revoke permissions, self-change denial, protection of senior roles, authenticated actor attribution, and unattributed database-owner promotion/revocation. These tests run only in the disposable PostgreSQL 16 harness and are not live Supabase authentication tests.


## 26. Six-migration CI and reviewer permission verification (historical)

Migration 0006 was added after the earlier reviewer role audit. It replaces the shared reviewer/senior-moderator permission check with distinct authority. Reviewers may set under_review and needs_information. They may submit an approval recommendation only when an application has an explicit independent-review control, which holds the case in pending_independent_review. Senior moderators alone may approve or decline ordinary applications and finalise second-review cases.

Senior moderators can grant/revoke ordinary reviewer access using authenticated RPCs. Self-assignment/self-revocation is rejected. The RPCs cannot create, promote or revoke senior_moderator roles. Founder/database-owner bootstrap and promotion actions remain manual and are labelled unattributed when auth.uid() is absent.

Migration 0006 also changes reviewer-role audit attribution: the audit trigger records auth.uid() rather than trusting the caller-supplied reviewer_roles.assigned_by field. Events record actor_identity_source as authenticated_user or database_owner_session_unattributed. The database session role is recorded separately and must not be interpreted as the human operator identity.

PostgreSQL 16 CI workflow **48972161339** is the current validation attempt for this migration and its expanded test suite. An earlier run exposed two test-fixture sequencing problems (the applicant withdrawal test reused an application that had already been finally approved, and a final refusal test still ran as an ordinary reviewer); both test fixtures were corrected. Do not mark the new hierarchy verified until the corrected run completes successfully. The Pages workflow **48972161357** passed static smoke checks and deployment for the corresponding code commit. This is still a disposable PostgreSQL harness, not a live Supabase test.


## 27. Authenticated independent-review configuration and actor provenance

Migration 0007 adds the senior-moderator-only `public.require_independent_application_review` RPC. An ordinary reviewer cannot impose or alter the second-review requirement. The RPC validates the application is still in a reviewable state, requires a concise reason code, and records the authenticated senior moderator through `auth.uid()`. Once the first reviewer has acted, the existing trigger prevents changes to the requirement.

The database trigger now overwrites `configured_by` with `auth.uid()` on configuration changes. A database-owner session without an authenticated JWT therefore records NULL for configured_by and actor_id, with actor_identity_source set to database_owner_session_unattributed. A supplied UUID in configured_by is not accepted as proof of the human actor. The audit event also records the database session role, which is not necessarily a human identity.

The synthetic PostgreSQL suite tests that ordinary reviewers cannot configure the requirement, an authenticated senior moderator can, the event records that moderator as the actor, and a database-owner session cannot forge actor identity by supplying a UUID. The service_role remains unable to read the private control/audit tables. This is still a local PostgreSQL simulation; no live Supabase project is connected.


## 28. Independent-review configuration RPC — PostgreSQL CI result

PostgreSQL 16 integration workflow **48972657771** completed successfully on 12 December 2026. All seven migrations applied, including migration 0007, and the complete synthetic workflow integration suite passed. The new cases verified that an ordinary reviewer cannot configure a second-review requirement; an authenticated senior moderator can configure it through the dedicated RPC; the audit event records that moderator as actor; and a database-owner session cannot forge a human identity by supplying a UUID in configured_by. Database-owner changes without auth.uid() are recorded with NULL actor/configured_by and actor_identity_source=database_owner_session_unattributed. The suite also retained the earlier checks for requirement locking after first approval, append-only audit history, service-role isolation, reviewer permissions, conflict declarations, applicant withdrawal and no automatic publication.

GitHub Pages deployment **48972727681** completed successfully. The static smoke suite, Pages configuration, artifact upload and publication all passed. These remain synthetic local PostgreSQL 16 and static-site CI results, not tests against a live Supabase project. No real provider applications or customer data are collected.


## 29. Reviewer access lifecycle — migration 0008

Migration 0008 adds `access_status` (active/suspended) and optional `expires_at` to reviewer roles. The authorization helper returns true only for the required role when it is active and its expiry is absent or still in the future. The reviewer decision RPC, conflict-declaration RPC, reviewer administration RPCs and independent-review configuration RPC now enforce this condition.

Senior moderators can suspend or reinstate ordinary reviewers with mandatory reason codes. Self-suspension/reinstatement is blocked, and senior-moderator role lifecycle remains founder/database-owner controlled. An expired role cannot be reinstated; a new time-limited grant is required. Existing revoke remains a hard removal with append-only audit.

The reviewer-role audit now records access status and expiry before/after changes. Authenticated actions are attributed using auth.uid(); database-owner changes without an authenticated identity are explicitly marked unattributed. Expiry is enforced at authorization time; there is no scheduled job required to deactivate an expired account.

Synthetic tests cover a time-limited grant, immediate suspension, denial of application review and conflict declaration while suspended, reinstatement, expiry denial, and honest audit attribution. These checks are pending the PostgreSQL 16 CI run for migration 0008 and must not be described as passed until the run completes. No live Supabase project is connected.


Migration 0008 validation summary: grant with future expiry passed; suspended reviewer could not review or declare conflicts; senior moderator reinstatement passed; expired reviewer could not review or declare conflicts; suspension, reinstatement and expiry audit events passed; expiry actor attribution was correctly marked unattributed for the database-owner test operation. Full workflow **48973589572** passed.

## 30. Provider-owned profile editing — migration 0010

Migration 0010 adds a version-checked owner RPC for the four allowed profile fields. It requires auth.uid(), derives ownership through the private application relationship, requires application_status=approved_limited, and permits only unpublished/paused profiles. It rejects published, suspended and removed profiles, stale versions, overlong fields and non-HTTPS website URLs. It records only the changed field names and profile versions in the append-only review event log. It does not expose private tables or publish a directory entry.

PostgreSQL 16 integration workflow **48976075372** passed on 12 December 2026. All ten migrations applied and the complete synthetic suite passed. New assertions verified cross-applicant denial, stale-version denial, rejection of non-HTTPS websites, successful owner editing, profile version increment, authenticated actor/changed-field audit metadata and no automatic publication. GitHub Pages deployment **48976075365** passed its static smoke tests and deployment. This remains a disposable CI harness; no live Supabase project, authenticated browser client or real provider data is connected.


## 31. Twelve-migration provider catalogue validation — 12 December 2026

Migration 0012 adds the controlled 73-service taxonomy, catalogue-versioned provider-owned service declarations and explicit Dublin service-area declarations/withdrawals. The provider can submit descriptions, exclusions and one of four pricing types; numeric amounts are EUR and require a unit. New or materially changed declarations remain pending. The RPCs do not permit provider-supplied moderation fields or publication.

PostgreSQL 16 workflow **48977464365** passed. All twelve migrations applied in order, the registry assertion confirmed exactly 73 active service identifiers and four active Dublin local-authority identifiers, and the complete synthetic role/workflow/affirmative-acceptance integration suite passed. Tests include ownership isolation, unknown service and area rejection, quote-required price validation, pending-only declarations, version conflict rejection, area withdrawal (including withdrawal after taxonomy deactivation), private-table isolation and no automatic publication.

The provider-facing [service editor preview](provider-service-editor-preview.html) is a static local-only demonstration. The strengthened GitHub Pages workflow **48979464492** passed all static smoke checks, including the 73 unique service IDs, four controlled areas, canonical URL, no data transmission/persistence and the explicit preview-only boundary, then completed publication. No live Supabase project, real provider account, customer enquiry or real personal data is connected or collected.

These checks validate only the migration paths exercised in the disposable PostgreSQL 16 harness and the static release checks. They do not establish Supabase Auth/API behaviour, production configuration, browser security, legal compliance, data protection readiness, backup/restore or independent security certification. The no-go rule in section 7 remains in force.
