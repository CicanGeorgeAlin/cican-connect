# CICAN CONNECT — Supabase Prototype Setup Runbook

**Status:** Preparation only. A founder-owned Free development project exists; no migrations or frontend connection are installed.
**Use:** A disposable development project with fictional test accounts and synthetic data only.

## 1. Before creating a project

Do not create a backend project until the founder is ready to own the account and its recovery/security settings. Use a founder-controlled email address and a unique password stored in a password manager. Enable MFA on the Supabase account. Never send credentials, project secrets or recovery codes in ChatGPT.

This runbook does not authorise real provider applications, evidence uploads, customer enquiries or production data.

## 2. Create a disposable Free project

1. Open https://supabase.com and create/sign in to the founder-owned account.
2. Create a new project for CICAN CONNECT development.
3. Select the Free plan only. Do not enter payment details or upgrade.
4. Use a strong, unique database password and store it privately.
5. Choose the closest available EU region if offered, then record the selected region for later transfer/privacy assessment.
6. Name the project clearly as a development/synthetic-data project, not production.
7. Do not add any real provider, customer or staff personal information.

Supabase pricing, available regions, quotas and account requirements can change. Recheck the official plan page before proceeding: https://supabase.com/pricing.

## 3. Configure API exposure conservatively

In the Supabase dashboard, inspect API settings before running migrations:
- Keep the exposed schemas list to the minimum required. The private schema must not be exposed through the Data API.
- Do not expose private application, reviewer, evidence or audit tables.
- The intended public read surface is only public.provider_directory.
- Do not create broad grants or permissive policies to make a frontend demo work.
- Do not place the service_role or secret key in GitHub Pages, browser JavaScript, repository files, screenshots or chat.

The SQL migrations include explicit role grants and RLS settings, but project-level API exposure settings must also be checked.

## 4. Review migrations before execution

See [SUPABASE_MIGRATION_INSTALLATION_PLAN.md](SUPABASE_MIGRATION_INSTALLATION_PLAN.md) for the exact ordered inventory, current no-go gates and post-install verification requirements.

The repository contains:
- supabase/migrations/0001_private_provider_schema.sql
- supabase/migrations/0002_application_workflow_rpcs.sql
- supabase/migrations/0003_reviewer_role_audit.sql
- supabase/migrations/0004_independent_review_controls.sql
- supabase/migrations/0005_independent_review_audit.sql
- supabase/migrations/0006_reviewer_authority_hierarchy.sql
- supabase/migrations/0007_independent_review_configuration_rpc.sql
- supabase/migrations/0008_reviewer_access_lifecycle.sql
- supabase/migrations/0009_provider_publication_confirmation.sql
- supabase/migrations/0010_provider_owned_profile_editing.sql
- `0011_controlled_dublin_service_areas.sql` — constrains provider area declarations to the four documented Dublin local-authority identifiers.
- `0012_provider_owned_service_catalogue.sql` — creates 73 controlled service identifiers, catalogue versioning, owner-scoped service and area RPCs, pending-only declarations and private audit events.

They are scaffolds, not a certified migration package. Have the SQL reviewed before execution. Apply them only to the disposable development project after confirming the target project and backup/export approach. Do not run them against a production or unrelated project.

The second migration creates authenticated RPCs:
- submit_provider_application — stores an application privately.
- review_provider_application — checks the server-managed reviewer role, prevents self-review/conflicted review, restricts triage to reviewers and final decisions to senior moderators, and enforces a second-review gate when configured.
- withdraw_provider_application — lets an applicant withdraw only their own reviewable application, including while independent review is pending.
- assign_reviewer_role / revoke_reviewer_role — senior moderators can grant or revoke ordinary reviewer access. They cannot create, promote, revoke or self-modify senior-moderator roles.
- require_independent_application_review — senior moderators can require a second application review; the database trigger records auth.uid() and labels database-owner changes without a JWT as unattributed.
- suspend_reviewer_role / reinstate_reviewer_role — senior moderators can suspend or reinstate ordinary reviewers with a reason code. Expired roles cannot be reinstated; a fresh time-limited grant is required.
- assign_reviewer_role now accepts an optional expiry timestamp. Expired or suspended roles cannot triage, declare conflicts, configure independent review, or make decisions.

These functions do not publish provider profiles. No live application UI, provider account flow or frontend/backend connection exists; the repository contains static demonstrations only.

## 5. Synthetic test identities

After the founder has reviewed the project settings, create test users with reserved example addresses such as:
- applicant-a@example.test
- applicant-b@example.test
- reviewer@example.test

Use fictional business names and fake contact information only. Do not use a real person's email address or phone number for these test records.

Bootstrap the initial senior_moderator role only through a founder-controlled database-owner session after confirming the intended test user's immutable Auth UUID. The owner-session audit will honestly record this as unattributed unless a separate authenticated operator identity is available; do not treat a supplied assigned_by value as proof of the human operator. Once a senior moderator exists, that account can grant/revoke ordinary reviewer access through the authenticated assign_reviewer_role and revoke_reviewer_role RPCs. These functions cannot create, promote, revoke or self-modify a senior_moderator. Never expose private role tables to browser clients.

## 6. Required verification

The repository also includes [read-only post-install SQL checks](supabase/verification/post_install_read_only_checks.sql). These inspect catalog privileges, RLS flags, expected RPC grants, taxonomy counts and the initial public-directory state. They are for use only after an explicitly approved installation and do not replace the live access tests below.

Before connecting any website code:
1. Confirm anonymous users cannot access private schema or tables.
2. Confirm authenticated applicants cannot directly read or write private tables.
3. Confirm only authenticated sessions can execute the intended narrowly scoped RPCs, and that each function has the expected owner/reviewer authority checks.
4. Confirm Applicant A cannot withdraw Applicant B's application.
5. Confirm applicants cannot call reviewer decisions.
6. Confirm a reviewer cannot review their own application.
7. Confirm a reviewer can change only allowed statuses and must provide a reason/policy version.
8. Confirm audit events cannot be updated or deleted.
9. Confirm an application submission does not create a public directory record.
10. Confirm no secret key appears in the browser or repository.

Record each test result, date, project environment and tester in a separate non-sensitive test log. A static GitHub Actions smoke test is not a substitute for these live access-control tests.

## 7. Stop conditions

Stop without upgrading or entering real data if:
- Supabase asks for payment details or a paid plan to proceed;
- the intended EU region is unavailable and data-location review is incomplete;
- a private schema/table is exposed to browser roles;
- a secret key appears in client code or repository history;
- any cross-account access test succeeds unexpectedly;
- no reliable export/restore process can be demonstrated;
- the project pauses or reaches a free quota limit.

Do not work around a failed security test by granting broad access. Fix the design first.

## 8. Official references

- Supabase pricing: https://supabase.com/pricing
- Supabase API security: https://supabase.com/docs/guides/api/securing-your-api
- Supabase Row Level Security: https://supabase.com/docs/guides/database/postgres/row-level-security
- Supabase database backups: https://supabase.com/docs/guides/platform/backups
- Supabase project pausing: https://supabase.com/docs/guides/platform/free-project-pausing

## Initial table inventory check — 12 December 2026

The founder shared the Database Tables page for `cican-connect-dev`, with schema selector set to `public`. It showed:
- `public` schema: 0 tables created.
- The dashboard offered an optional trigger to automatically enable Row Level Security on new tables; it had not been configured in the screenshot.
- This is evidence only about the visible `public` schema at that time. It does not establish that every schema is empty.

Do not create tables manually. The migration package should create the intended schema and explicitly configure RLS/privileges. Before applying it, complete a full migration/security review and confirm the intended private-schema posture. Consider the dashboard's automatic-RLS trigger only after checking its compatibility with the migrations; do not enable it blindly.

## Backup and recovery check — 12 December 2026

The founder shared the Database Backups page for `cican-connect-dev`. The dashboard states that the Free Plan does not include project backups; scheduled backups require an upgrade. No upgrade or payment action was taken.

Operational consequence:
- Do not upgrade or enter payment details for this project.
- No managed backup/point-in-time restore is currently confirmed for this Free project.
- Keep this project disposable and synthetic-only; do not enter real provider/customer data.
- Before any future migration run, preserve the exact migration files and commit SHAs in GitHub and apply/test in small, ordered stages.
- If a migration fails, stop and inspect the error before retrying; do not improvise destructive rollback SQL.
- For any future non-disposable or real-data environment, establish and test a separate backup/export and restore procedure before migration or launch.

## Data API exposure check — 12 December 2026

The founder shared a screenshot of the `cican-connect-dev` project's Data API settings. It showed:
- Exposed schemas: `public` and `graphql_public` (2 of 2 selected).
- `private` was not listed among the selected schemas.
- Exposed tables: none available at the time of inspection.
- Exposed functions: none available at the time of inspection.
- Automatically expose new tables: OFF.
- Extra search path: `public`, `extensions`.

This is a useful conservative starting configuration. It is a dashboard screenshot observation, not a live API penetration test. The `private` schema does not yet exist because migrations have not been run. After any approved migration installation, re-check that `private` remains absent from exposed schemas and that no private tables/functions have Data API access. Keep automatic exposure OFF.

## 9. Current state

- Founder-controlled Supabase organisation: available.
- Disposable development project: `cican-connect-dev`, created and shown as Healthy in the founder's dashboard on 12 December 2026; dashboard shows region `eu-west-1` and Nano compute.
- Project URL: visible in the founder's dashboard; do not copy credentials or secret keys into this repository or chat.
- GitHub repository connection: not configured.
- Migrations: committed to GitHub only; not executed in Supabase.
- Initial Data API exposure: dashboard showed only `public` and `graphql_public`; `private` was not selected. This is a screenshot observation, not an API security test.
- Test users: none created.
- Real provider applications: not accepted.
- Public provider listings: none.

The project creation does not change the scaffold status of the migrations. Before any SQL is run, follow [the controlled migration installation plan](SUPABASE_MIGRATION_INSTALLATION_PLAN.md), confirm a safe recovery path, complete an independent review of the full migration set, and obtain explicit founder approval. Use synthetic identities and fictional records only.


## Reviewer access lifecycle

Migration 0008 is included in the disposable PostgreSQL 16 CI sequence. A reviewer grant may include a future expiry timestamp. Senior moderators can suspend/reinstate ordinary reviewers with a reason code. All reviewer actions check that the role is active and not expired. An expired role must be granted afresh rather than reinstated. Role status/expiry changes are included in the private audit history. The latest synthetic validation is PostgreSQL workflow 48973589572 (passed) and Pages deployment 48973589561 (passed), 12 December 2026. Do not treat these as live Supabase production tests.


## Version-specific provider publication confirmation (migration 0009)

Migration 0009 adds a monotonically increasing public-profile version and a private confirmation record keyed to the exact version. Only the authenticated applicant who owns an application already marked approved_limited can confirm that current version. A material edit to the public display name, description, business name or website increments the version, so an earlier confirmation cannot authorise the changed profile.

This RPC records provider intent only. It does not approve the profile, create a public directory record, or replace independent reviewer publication approval. The confirmation table is private, append-only from the application interface, and unavailable for direct browser/service-role access. The disposable PostgreSQL CI suite tests valid confirmation, version invalidation, stale-confirmation rejection and the no-auto-publication boundary.

Do not execute this scaffold against a live project until the full migration set, legal documents, privacy controls and independent SQL review have been approved.


## Provider-owned profile editing (migration 0010)

Migration 0010 adds `public.update_own_provider_profile`. It requires an authenticated user who owns the application behind the profile, an `approved_limited` application, and an exact current profile version. Only business name, public display name, description and HTTPS website URL can be changed. The profile must remain unpublished or paused; published, suspended and removed profiles are blocked. Changes increment the profile version through migration 0009's trigger and write an append-only audit event containing only field names and version numbers. A no-op save does not increment the version.

The RPC cannot edit service/evidence/reviewer/publication state and cannot publish a directory record. CI applies migrations 0001–0010 to disposable PostgreSQL 16 and tests cross-applicant denial, stale-version denial, URL validation, valid owner editing, version/audit changes and no automatic publication. Wait for the matching GitHub Actions run to pass before treating the synthetic workflow as verified. This is not a live Supabase editor or a production security review.


### Migration 0010 synthetic validation result

PostgreSQL 16 integration workflow **48976075372** passed on 12 December 2026. All ten migrations applied in order and the full synthetic test suite passed. New profile-editor checks confirmed that another applicant cannot edit the profile, stale versions are rejected, non-HTTPS website values are rejected, the owning applicant can update the allowed fields, the profile version increments, the audit records the authenticated actor and changed field names, and no public directory record is created. GitHub Pages deployment **48976075365** also passed static smoke tests and publication. These are CI results against disposable PostgreSQL and static hosting only, not a live Supabase test or production security approval.


## Provider service catalogue (migration 0012)

The controlled launch catalogue is documented in `PROVIDER_SERVICE_CATALOGUE.md`: 73 service identifiers across the eight launch categories. Later-expansion categories are not active. The migration adds a private taxonomy lookup and a foreign key from provider offerings, plus a separate `catalogue_version` on each business profile.

Authenticated owners of an already `approved_limited` application may use two narrowly scoped RPCs:
- `save_own_service_offering` — declare one controlled service, description, exclusions and price information.
- `set_own_service_area` — explicitly declare or withdraw one of the four controlled Dublin local-authority areas.

Both require the exact current catalogue version. New or materially changed service declarations are reset to `pending`; area declarations are also `pending`. Providers cannot set approval status, approved scope, reviewer identity or decision time. Numeric price amounts are EUR and require a unit; quote-required entries cannot include an amount or unit. Direct access to the private taxonomy and offering tables remains revoked. No RPC writes to the public directory.

The PostgreSQL 16 synthetic workflow **48977464365** passed on 12 December 2026. All twelve migrations applied; the registry assertion confirmed 73 active service identifiers and four active Dublin areas; the complete synthetic workflow test suite passed, including ownership denial, unknown service/area rejection, pricing validation, pending-only declarations, catalogue-version conflicts, withdrawal, private-table isolation and no publication. GitHub Pages deployment **48979464492** passed the strengthened static smoke tests and publication. These are disposable PostgreSQL and static-site CI results only, not a live Supabase test or production security approval.
