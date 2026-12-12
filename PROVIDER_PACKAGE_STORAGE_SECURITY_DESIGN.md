# CICAN CONNECT — Immutable Provider Package Storage and Security Design

**Status:** Design only. No migration, table, function, endpoint or provider workflow is implemented. No SQL is run in Supabase.

## 1. Purpose and design boundary

This document translates the package-confirmation concept into a database-neutral-to-Supabase implementation specification. It must be reconciled against every migration and tested in disposable PostgreSQL before any implementation. It does not authorise installation.

The package is a frozen, exact public-listing proposal. Provider confirmation and reviewer decisions must refer to the same immutable package UUID, revision and digest. Publication remains a separate future transaction and remains disabled.

## 2. Existing source tables and version limitations

The current migrations establish these source records:

| Source | Existing fields relevant to a package | Existing change signal |
|---|---|---|
| `private.business_profiles` | `id`, `application_id`, `business_name`, `public_display_name`, `description`, `website_url`, `profile_status`, `profile_version`, `catalogue_version` | Profile trigger increments `profile_version` for the four public profile fields; catalogue RPCs increment `catalogue_version`. |
| `private.provider_applications` | applicant owner and `application_status` | Workflow status changes; no single application version currently covers all package eligibility inputs. |
| `private.service_offerings` | taxonomy ID, provider description, exclusions, price type/amount/currency/unit/inclusions/exclusions, approval status, approved scope, reviewer and decision time | Catalogue RPC increments profile catalogue version for its own service writes. |
| `private.service_areas` | area ID/type, provider confirmation, approval status | Catalogue RPC increments catalogue version for its own area writes. |
| `private.service_taxonomy` | stable service ID, category and display labels, active flag | No package-specific taxonomy revision currently exists. |
| `private.service_area_taxonomy` | stable area ID/type, display label and active flag | No package-specific taxonomy revision currently exists. |
| `private.claim_checks` | claim type, evidence type/source/reference, status, scope, checked/recheck dates, reviewer, public label/explanation | No complete package-wide evidence version currently exists. |
| `private.provider_publication_confirmations` | business, profile version, provider user, timestamp | Bound to profile version only; not a full package. |
| `public.provider_directory` | public display projection, provider ID and slug | No declared unique internal business-profile mapping. |

The snapshot builder must not infer missing contact/image permissions or claim that a service, area, qualification or evidence item is approved. It must not use a client-supplied payload as its source of truth.

## 3. Proposed private tables

Names below are proposals, not existing objects. Keep all records in the non-exposed `private` schema.

### 3.1 `private.provider_listing_package_counters`

One row per business, used only to allocate monotonically increasing package revisions.

- `business_id uuid primary key references private.business_profiles(id) on delete restrict`
- `last_revision bigint not null check (last_revision > 0)`
- `updated_at timestamptz not null`

Allocate the next revision in the same transaction as package creation, by locking this row with `SELECT ... FOR UPDATE` and incrementing it. Add no client write grant. Do not use `max(revision)+1` without a lock.

### 3.2 `private.provider_listing_packages`

Immutable package header and exact snapshot.

- `id uuid primary key`
- `business_id uuid not null references private.business_profiles(id) on delete restrict`
- `package_revision bigint not null check (package_revision > 0)`
- `profile_version integer not null check (profile_version > 0)`
- `catalogue_version integer not null check (catalogue_version > 0)`
- `package_schema_version text not null`
- `publication_policy_version text not null`
- `payload jsonb not null` — only approved-for-display fields; never private notes or raw evidence
- `source_manifest jsonb not null` — exact source table, row UUID, relevant version/decision identifiers and source digest
- `canonical_payload text not null` — exact canonical UTF-8 JSON string used for hashing
- `package_hash text not null check (package_hash matches lowercase SHA-256 hex)`
- `state text not null` — constrained to the package lifecycle in section 7
- `created_at timestamptz not null`
- `created_by uuid` — trusted authenticated actor or explicit service/database-owner attribution; never a client-asserted identity

Constraints:
- `unique (business_id, package_revision)`
- `unique (business_id, id, package_revision, package_hash)` for composite references from confirmation/decision records where practical.
- Hash and canonical payload are required; no mutable JSON patch/update API.
- Foreign keys use `ON DELETE RESTRICT` so audit history cannot disappear with a source row.

### 3.3 `private.provider_package_confirmations`

Append-only provider authorization for one exact snapshot.

- `id uuid primary key`
- `package_id uuid not null references private.provider_listing_packages(id) on delete restrict`
- `business_id uuid not null references private.business_profiles(id) on delete restrict`
- `package_revision bigint not null`
- `package_hash text not null`
- `provider_user_id uuid not null references auth.users(id) on delete restrict`
- `confirmation_document_version text not null`
- `confirmed_at timestamptz not null`
- `withdrawn_at timestamptz`
- `withdrawal_reason_code text`

Use a composite foreign key to prove package ID, business, revision and hash all identify the same package. Enforce at most one active confirmation per package using a carefully designed partial unique index or a single immutable confirmation plus append-only withdrawal event. Prefer append-only events if withdrawal history must be retained without updating the confirmation row.

The owner must be derived by joining the package's business profile to its application and comparing `provider_applications.applicant_user_id = auth.uid()`. Never accept a provider user ID as authority from the client.

### 3.4 `private.provider_package_review_decisions`

Append-only reviewer decisions for the exact same package.

- `id uuid primary key`
- `package_id uuid not null`
- `business_id uuid not null`
- `package_revision bigint not null`
- `package_hash text not null`
- `reviewer_user_id uuid not null references auth.users(id) on delete restrict`
- `publication_permission_version text not null`
- `decision text not null` — explicit constrained vocabulary, e.g. approve, request_changes, reject
- `reason_code text not null`
- `decided_at timestamptz not null`

Composite foreign key must bind the decision to the exact package identity. Reviewer authority must be a dedicated publication permission, not inferred from ordinary reviewer or senior-moderator application authority. Include active/suspended/expiry checks, conflict checks, reviewer independence and required second review. Those policies must be specified and reviewed separately before code exists.

### 3.5 Append-only event history

Package state transitions, confirmation withdrawal, reviewer decisions, supersession and invalidation should be recorded as immutable events. Each event should contain package ID/hash, event type, timestamp, authenticated actor identity where available, actor identity source, policy version and a minimised reason code. Do not store raw evidence, private contact values or free-form reviewer notes in a public payload or event metadata.

Whether a single `provider_package_events` table or separate typed event tables is safer must be decided during migration review. The event model must not rely solely on a mutable `state` column.

## 4. Snapshot builder and exact source manifest

Only a trusted server-side function may build a package. It must:

1. Authenticate and resolve the business/application relationship from trusted records.
2. Lock the business profile row, then lock/read source rows in a deterministic order.
3. Require an eligible application/profile lifecycle state; reject suspended, removed, declined or withdrawn cases.
4. Select only offerings whose moderation state and approved scope permit the precise public claim; do not expose pending/restricted/rejected/withdrawn offerings.
5. Select only service areas that have explicit provider confirmation and independently approved state; do not interpret a provider declaration as approved coverage.
6. Select only evidence claims whose status, scope, public label and recheck policy currently permit display. If the evidence matrix or expiry policy is unresolved, omit the claim rather than invent a label.
7. Resolve taxonomy names from the current private taxonomy rows and include their IDs and exact labels in the manifest.
8. Omit public contact and image data entirely until a separate consent, ownership, source and withdrawal model is approved.
9. Construct the allowlisted payload and source manifest, canonicalize them, compute the digest, and store the complete immutable snapshot.
10. Recheck source versions immediately before commit. If any relevant source changed during construction, abort and retry from a clean transaction.

The manifest must record exact source identifiers and the specific source fields/versions used. It should not copy sensitive source content into the manifest. The stored payload is the only preview source; provider and reviewer screens must never rebuild the displayed package from live tables.

## 5. Canonical hash contract

Use one documented cross-language canonicalization algorithm. Do not hash unspecified `jsonb::text` output.

- Canonical encoding: UTF-8 JSON with deterministic object-key ordering.
- Normalize strings to Unicode NFC; trimming/case conversion only where a field-specific rule explicitly requires it.
- Arrays sorted by stable source IDs, not database row order.
- Numeric price amounts represented as exact decimal strings; include EUR and the exact unit.
- Include package schema version, publication policy version and source manifest in the hash input.
- Exclude timestamps, random package UUID, reviewer notes and other volatile/private values unless a separately versioned rule explicitly makes them part of the confirmed content.
- Hash algorithm: SHA-256, lowercase hexadecimal.
- Store canonical bytes/string and payload alongside the digest.

Publish shared test vectors containing input source records, canonical JSON and expected SHA-256. PostgreSQL implementation and any future application implementation must produce identical results for reordered rows, Unicode, null/omitted fields, decimal amounts and changed policy versions.

## 6. Immutability, keys and access control

- Enable and FORCE RLS on all new private tables.
- Revoke direct table/schema access from `public`, `anon`, `authenticated` and `service_role`; grant only narrowly scoped function execution.
- Do not grant browser roles SELECT/INSERT/UPDATE/DELETE on package, confirmation, event or reviewer decision tables.
- Security-definer functions must use an empty search path and fully qualified object names; verify owner, execute grants and behaviour under Supabase's actual roles.
- Add triggers that reject UPDATE/DELETE of immutable snapshots and append-only records. A privileged database owner can bypass some controls, so this is not a defence against a malicious database owner.
- The package builder and workflow functions must be the only intended mutation paths. No generic service-role CRUD.
- Keep package payloads private until a separate publication transaction atomically projects the approved allowlist to the public directory.
- Never store credentials, raw identity documents, personal phone/email or raw evidence files in package payloads.

## 7. Lifecycle and state transitions

Proposed states:

`draft → ready_for_provider → provider_confirmed → under_review → approved_for_publication`

Terminal or superseding states: `superseded`, `withdrawn`, `rejected`, `invalidated`.

Transitions must be enforced by trusted functions, not client-supplied status values. A package becomes `superseded` when a new package revision is created; it becomes `invalidated` if a relevant source or eligibility condition changes before publication. Provider withdrawal and reviewer rejection must retain their own actor/time/reason event. No state transition itself publishes a listing.

## 8. Invalidation and source-change coverage

The current profile and catalogue versions are necessary but insufficient. The eventual implementation must cover:

- Profile name, display name, description, website and any future public slug.
- Every service offering field that can affect public scope, inclusion, exclusions or price; moderation status/scope/reviewer decision.
- Every area declaration, explicit confirmation, area approval state and taxonomy label/active status.
- Every evidence claim source/reference, scope, status, public label/explanation, reviewer decision and checked/recheck dates.
- Application eligibility and profile lifecycle status.
- Publication policy and package schema version.
- Any future public contact/image permission, source, destination, asset identity or withdrawal.
- Changes to taxonomy display labels or active state.

Implementation options:
1. Add trusted triggers to every relevant source table which append an invalidation event for the current package; or
2. Require all writes through controlled RPCs that increment a unified package-source revision, with triggers as defence in depth.

Given current schema includes direct private table writes by database-owner operations and multiple RPC paths, triggers are required as a baseline. A single global package-source version may simplify optimistic checks, but must be updated atomically for all material source changes. The implementation must enumerate every writer and include tests for direct owner SQL changes, not only RPC paths.

Taxonomy changes affect all packages referencing that taxonomy row; invalidation must be scoped by manifest references. Evidence expiry must be evaluated at confirmation, review and publication time, not only when a package is first built.

## 9. Confirmation and reviewer decision transactions

### Provider confirmation

- Accept package UUID and expected hash as selectors only; do not accept public payload, revision, owner identity or authorization facts as truth.
- Lock package and business profile.
- Re-resolve owner from `auth.uid()`.
- Verify package state is `ready_for_provider`, stored hash recomputes correctly, and source versions/manifest are still current.
- Verify the displayed preview is the stored canonical snapshot and the confirmation UI version is current.
- Insert append-only confirmation for that exact package ID/revision/hash.
- Reject stale or superseded packages. A changed package requires a new revision and fresh consent.

### Reviewer decision

- Lock the same package and verify its current digest and source eligibility.
- Check dedicated publication permission, active status, expiry, no conflict, independence and any two-person rule.
- Require the provider's non-withdrawn confirmation for that exact package hash.
- Record decision and reviewer permission-policy version against that exact identity.
- Do not allow application-approval RPCs or existing reviewer roles to substitute for publication review.

### Publication boundary

A future publication transaction must revalidate all of the above and write the public projection plus audit event atomically. It must use a unique internal business mapping and an explicit allowlist. That transaction is outside this design and remains NO-GO.

## 10. Required synthetic tests before any implementation approval

At minimum:

1. Revision allocator serializes concurrent package builds and never duplicates revisions.
2. Cross-business package references and composite FK mismatches fail.
3. Snapshot payload and manifest cannot be updated/deleted through normal roles.
4. Browser and service roles have no direct private-table access.
5. Owner can confirm only their own package; another applicant cannot.
6. Client cannot choose owner ID, package state, reviewer identity, payload or digest.
7. Confirmation rejects wrong hash, stale profile/catalogue/source revision, superseded package and withdrawn application.
8. Every material source-field change invalidates the package; test all source tables and direct-owner updates.
9. Taxonomy label/active changes invalidate only packages that depend on the changed taxonomy entry.
10. Evidence expiry/revocation blocks confirmation, review and publication.
11. Provider withdrawal is append-only and blocks later publication.
12. Reviewer permission is distinct from application reviewer/senior-moderator authority.
13. Suspended/expired/conflicted/self-reviewing reviewer is rejected.
14. Two-person decision cannot be completed by the same reviewer identity.
15. Decisions bound to a different package hash cannot satisfy approval.
16. Canonical hash vectors are stable across row order, Unicode and exact decimal price formats.
17. Private fields and unapproved services/areas/evidence never appear in payload or preview.
18. Source edits racing with package build/confirmation cause rollback, not stale consent.
19. Idempotent retries do not duplicate confirmation or reviewer decisions.
20. All failure paths roll back package, revision, confirmation and event writes atomically.
21. Public directory remains empty and unchanged throughout package workflow tests.
22. RLS, function owner, SECURITY DEFINER, search_path, grants and Supabase API exposure are tested against the actual Supabase role model.

## 11. Implementation sequence after independent review

1. Close unresolved public-field, evidence-label, contact/image consent and publication-permission policies.
2. Inventory every writer/trigger for all source tables and agree the complete invalidation matrix.
3. Finalize table DDL, composite keys, immutability triggers and RLS/grants.
4. Finalize canonical JSON algorithm and shared test vectors.
5. Implement revision allocation and trusted snapshot builder.
6. Implement immutable package storage and event history.
7. Implement exact-package provider preview and confirmation/withdrawal.
8. Implement dedicated publication reviewer permission and exact-hash decisions.
9. Add all synthetic concurrency, invalidation, access-control and rollback tests.
10. Conduct independent SQL/security review and separate Supabase recovery review before any installation approval.

## 12. Current decision

**NO-GO for implementation, Supabase installation or live provider use.** This document is a proposed schema/security design only. Existing migrations 0001–0012 remain unchanged. No SQL is run in Supabase, no package tables exist, no real provider data is held and no public listing can be published through this proposed design.
