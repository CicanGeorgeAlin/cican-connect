# CICAN CONNECT — Complete Public Package Confirmation Design

**Status:** Design only. No migration, database function, provider screen, endpoint or live workflow is added. No SQL is run in Supabase.

## 1. Objective

Replace confirmation of only `profile_version` with confirmation of one exact, immutable public-listing package. The provider sees the exact content proposed for public display and explicitly confirms that package. Reviewers approve the same package identity. A later material change makes the old confirmation unusable. This is a prerequisite for publication, not publication itself.

## 2. Current schema facts

Current migrations provide:
- `business_profiles.profile_version`, incremented for business name, display name, description and website URL changes.
- `business_profiles.catalogue_version`, incremented by provider service/area declaration RPCs.
- `provider_publication_confirmations`, keyed by business/profile version.
- Service offerings with description, exclusions, price fields and moderation status/scope/reviewer/decision time.
- Service areas with provider confirmation and moderation status.
- Claim checks with evidence source, scope, status, reviewer, checked/recheck dates and public labels.
- No complete provider-owned public contact/image permission model.
- A public directory projection without a declared unique link to the internal business profile.

The current confirmation does not bind catalogue version, service/area contents, evidence checks, public contact, images, taxonomy labels, publication policy or the final public payload. A catalogue edit can therefore leave a profile-version confirmation present. Do not treat it as full-package consent.

## 3. Proposed package identity

Create a dedicated immutable package snapshot, separate from the existing confirmation table. Each snapshot should contain:
- random package UUID and private business/profile reference;
- monotonically increasing per-business package revision;
- captured profile and catalogue versions;
- package schema and publication-policy versions;
- canonical, allowlisted public payload;
- source manifest identifying exact source row IDs and versions;
- SHA-256 digest of canonical payload plus schema/policy/source-manifest versions;
- creation timestamp and trusted actor/service attribution.

Identity: `(business_id, package_revision, package_schema_version, package_hash)`.

The hash is not a substitute for retaining the exact canonical payload and manifest. Store the snapshot so the provider and reviewers can later see exactly what was confirmed. Never include applicant IDs, private contact details, raw evidence, reviewer notes, risk flags or secrets.

## 4. Canonicalization and hashing

Construct a deterministic allowlisted JSON object:
1. Include only fields explicitly eligible for public display.
2. Sort object keys deterministically and normalize strings consistently (Unicode NFC; trim only where field policy says so).
3. Represent prices as exact decimal strings with currency and unit, not floating-point or locale-formatted text.
4. Sort arrays by stable IDs, never database return order or display labels.
5. Include service/area IDs and exact approved scope, description and price statements.
6. Include evidence labels only where approved, current and within recheck policy; include claim identity, scope, label and relevant dates.
7. Omit contact/image fields until permission/source records exist.
8. Include payload schema and publication policy versions in hash input.
9. Exclude volatile values and internal reviewer notes.

Specify canonical JSON bytes and SHA-256 implementation with shared test vectors. Do not rely on unspecified JSONB textual ordering. CI and the eventual server implementation must reproduce identical digests.

## 5. Snapshot lifecycle

Proposed states (not existing database values): `draft`, `ready_for_provider`, `provider_confirmed`, `under_review`, `approved_for_publication`, `superseded`, `withdrawn`, `rejected`.

Only immutable snapshots in `ready_for_provider` may be confirmed. Any material change creates a new revision; never update a confirmed snapshot in place. Old snapshots and confirmations remain for audit but cannot authorize a different package.

## 6. Invalidation rules

Create a new revision and require fresh provider confirmation when any public or eligibility-relevant source changes:
- business/display name, description, website URL or slug;
- service selection, scope, exclusions, pricing, unit, inclusions or exclusions;
- area selection, provider confirmation or area taxonomy meaning/status;
- evidence claim, source/reference, scope, review decision, public label, checked/recheck dates;
- permission, destination or content reference for public contact/image;
- taxonomy label/active status where it affects the listing;
- publication policy or package schema;
- application/profile eligibility or lifecycle state.

Only explicitly documented internal changes that cannot affect public meaning or eligibility may be exempt. Default to invalidation when uncertain. Policy must also state when stale evidence forces immediate pause/removal of an already published listing.

## 7. Provider confirmation record

A future confirmation must bind package UUID, revision and hash; authenticated provider user; timestamp; confirmation UI/document version; explicit authorization for that exact preview; and any withdrawal timestamp/reason.

The operation authenticates the owner through the private application relationship, locks the package/profile, re-checks source versions and eligibility, and rejects stale snapshots. It must load the stored snapshot and verify its digest; never trust a client-supplied payload/hash. A new package requires new confirmation. The existing profile-version confirmation must not be reinterpreted as consent to a package it never described.

## 8. Reviewer decision binding

Each publication decision records the same package UUID/revision/hash, reviewer identity, publication permission/policy version, decision, timestamp and minimised reason code. Before publication, re-check latest package status, provider confirmation/withdrawal, all required approvals on the identical hash, reviewer active/expiry status, independence/conflicts, evidence and permission validity, and current application/profile eligibility. Any mismatch restarts confirmation and review.

## 9. Concurrency and atomicity

- Lock profile/package rows and source rows in deterministic order.
- Compare expected source versions during build, confirmation and publication.
- Allocate revisions transaction-safely with database constraints/locking.
- Use uniqueness constraints for confirmations and reviewer decisions.
- Make retries idempotent for the same actor/package.
- Ensure concurrent source edits cannot confirm a stale snapshot.
- Any failure leaves package, confirmation and review records consistent. Public publication remains a separate atomic transaction.

## 10. Required synthetic regression tests

Test owner-only confirmation; cross-applicant denial; invalid package states; stale profile/catalogue versions; new hashes for material service/area/price/evidence/policy/contact/image changes; old confirmation invalidation; deterministic hash under reordered rows; hash changes for public-field edits; private-note exclusion; cross-implementation hash vectors; reviewer decisions bound to exact hash; provider withdrawal; concurrent revision allocation; concurrent source edit/confirmation; expired evidence and revoked permissions; exact preview/projection equivalence; private-field exclusion; and rollback without partial records.

## 11. Future implementation sequence

1. Approve public-field schema and source manifest.
2. Define evidence, contact/image permissions and taxonomy invalidation policies.
3. Specify canonical JSON/hash rules and cross-language test vectors.
4. Add immutable snapshot/revision storage and private grants/RLS.
5. Add trusted server-side package builder.
6. Render provider preview from the stored snapshot only.
7. Add authenticated exact-package confirmation and withdrawal.
8. Bind reviewer decisions to package hash and policy version.
9. Integrate with publication only after independent security review.
10. Run disposable PostgreSQL tests, then separate Supabase security and recovery review.

## 12. Current decision

**NO-GO for Supabase implementation or live provider use.** The repository currently has profile and catalogue versions, but not a full immutable public-package snapshot/confirmation workflow. Design proposal only; no live data and no SQL executed in Supabase.
