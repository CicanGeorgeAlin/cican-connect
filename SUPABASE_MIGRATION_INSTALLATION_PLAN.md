# CICAN CONNECT — Supabase migration installation plan

**Status: PREPARATION ONLY — DO NOT RUN THIS DOCUMENT AS SQL**

Project: `cican-connect-dev`
Repository: `CicanGeorgeAlin/cican-connect`
Scope: disposable development project; synthetic identities and records only.

## 1. Verified project preflight (12 December 2026)

Founder-shared dashboard screenshots show:
- Project status: Healthy.
- Region: `eu-west-1`.
- Compute: Nano.
- Data API exposed schemas: `public` and `graphql_public`; `private` was not selected.
- Exposed tables and functions: none available at inspection time.
- Automatic exposure of new tables: OFF.
- Database Tables page: zero tables in the `public` schema.
- Free plan: managed scheduled backups are not included.

These are dashboard observations, not an API penetration test, database-wide inventory, or restore test. The zero-table observation applied to `public`; it does not prove all schemas are empty.

## 2. Migration inventory

Apply only after the independent review gate in section 5 is cleared. Preserve this exact order:

1. `supabase/migrations/0001_private_provider_schema.sql`
2. `supabase/migrations/0002_application_workflow_rpcs.sql`
3. `supabase/migrations/0003_reviewer_role_audit.sql`
4. `supabase/migrations/0004_independent_review_controls.sql`
5. `supabase/migrations/0005_independent_review_audit.sql`
6. `supabase/migrations/0006_reviewer_authority_hierarchy.sql`
7. `supabase/migrations/0007_independent_review_configuration_rpc.sql`
8. `supabase/migrations/0008_reviewer_access_lifecycle.sql`
9. `supabase/migrations/0009_provider_publication_confirmation.sql`
10. `supabase/migrations/0010_provider_owned_profile_editing.sql`
11. `supabase/migrations/0011_controlled_dublin_service_areas.sql`
12. `supabase/migrations/0012_provider_owned_service_catalogue.sql`

Each migration contains its own transaction boundary. Do not combine, reorder, partially edit, or manually retype them. Do not run a migration twice after an uncertain result; inspect the database state and error first.

## 3. Static review observations

A repository inspection on 12 December 2026 found:
- All 12 migration files are present in the default branch.
- The migration files use explicit `BEGIN` / `COMMIT` transaction boundaries.
- The browser-facing privileged workflow functions use `SECURITY DEFINER` with an empty `search_path` setting in the inspected definitions.
- The package contains explicit revokes/grants and private-schema RLS setup.
- Several migrations explicitly label themselves prototype-only or design safeguards and state that independent review is required before live use.
- Migration 0001 creates the private application/reviewer schema and a separate public directory projection.
- Migrations 0009–0012 add provider confirmation, profile editing, controlled Dublin service areas and provider-owned service catalogue functions.

These are source inspections, not an independent security certification. The synthetic PostgreSQL CI suite is not equivalent to Supabase Auth, Data API, dashboard-role or production testing.

## 4. Rules for any future controlled installation

- Use this project only; never select either of the founder's other Supabase projects.
- Do not upgrade the plan or enter payment details.
- Use synthetic users and fictional business data only.
- Keep automatic exposure of new tables OFF.
- Keep `private` absent from Data API exposed schemas.
- Do not expose private tables or private functions.
- Do not put a service-role/secret key in the browser, GitHub Pages, source control or chat.
- Stop on the first SQL error. Save the complete error text, do not improvise a fix, and do not continue to the next migration.
- After each migration, verify the expected objects and privileges before proceeding.
- If the result of a Run action is ambiguous, inspect state before retrying.
- No real provider applications, customer enquiries, uploads or personal data may be collected in this development environment.

## 5. No-go gates before the first SQL execution

The following are still required:
1. Independent review of the complete migration set and the SQL test harness, including Supabase-specific behaviour of roles, RLS, SECURITY DEFINER ownership, trigger execution, grants, exposed RPCs and schema privileges.
2. A documented recovery path suitable for the Free project. Managed backups are not available on the displayed plan; do not assume rollback or restore is available.
3. Confirmation that the exact project is disposable and contains no valuable data.
4. A reviewed, bounded installation procedure with read-only verification queries and clear stop conditions.
5. Explicit founder approval to begin executing SQL in `cican-connect-dev`.

Until all five gates are satisfied, do not paste or execute migration SQL in the Supabase SQL Editor.

## 6. Post-install verification requirements

A read-only SQL query pack is committed at `supabase/verification/post_install_read_only_checks.sql`. It inspects schema/table privileges, RLS flags, sequence grants, expected RPC execution grants, registry counts, expected private tables, the obsolete reviewer-assignment overload and the initial public-directory row count. It does not modify data. Run it only after installation has been explicitly approved and completed; it does not verify Supabase Dashboard Data API exposure or replace authenticated end-to-end tests.

If installation is later approved, verify at minimum:
- All expected tables exist in the intended schemas.
- Every private table has RLS enabled and forced where specified.
- No `anon`, `authenticated` or `service_role` direct privileges exist on private application tables.
- `private` is absent from Data API exposed schemas.
- No private tables or functions are exposed through the Data API.
- Public directory read access is limited to the intended projection and policy.
- Public RPC execute grants match the intended authenticated-only workflow.
- No application/provider records were created by schema installation.
- Controlled taxonomy counts are 73 services and 4 Dublin local-authority areas.
- No public directory row exists and no provider profile has been published.

A successful SQL run alone does not clear these checks.

## 7. Current decision

**No migrations have been executed in Supabase.** The project remains an empty, disposable development project. Continue with review and preparation only; do not describe the backend as live or production-ready.
