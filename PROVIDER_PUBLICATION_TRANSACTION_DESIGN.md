# CICAN CONNECT — Provider Publication Transaction Design

**Status:** Design proposal only. No publication RPC, migration, trigger, live endpoint or pilot is created by this document.

## 1. Purpose and non-negotiable boundary

Define a future, moderator-controlled operation that copies one exact, provider-confirmed and independently reviewed profile version into `public.provider_directory` as a deliberately constructed public projection.

The operation must be deny-by-default and atomic. Application approval, provider confirmation, profile editing, service declarations and area declarations are separate steps; none is publication permission by itself.

This design is not legal approval, a security certification or permission to accept real applications.

## 2. Existing schema facts

The current migrations establish these relevant structures:

- `private.provider_applications`: applicant identity, application status and decision metadata.
- `private.business_profiles`: application link, business/display names, description, HTTPS website URL, profile status, publication timestamps, provider-confirmation timestamp, `profile_version` and `catalogue_version`.
- `private.provider_publication_confirmations`: one immutable confirmation per business/profile version, including provider user and timestamp.
- `private.service_offerings`: service taxonomy ID, provider description/exclusions, EUR price fields and moderation fields (`approval_status`, `approved_scope`, `reviewer_id`, `decision_at`).
- `private.service_areas`: controlled area ID/type, provider confirmation and moderation status.
- `private.claim_checks`: claim/evidence source, scope, status, reviewer, check/recheck dates and possible public label/explanation.
- `private.reviewer_roles`: reviewer/senior-moderator role, active/suspended state and optional expiry.
- `private.reviewer_conflicts`: declared application-level conflicts.
- `private.review_events`: workflow audit events and minimised metadata.
- `public.provider_directory`: public projection with slug, display name, description, approved services/areas, public contact, price information, evidence labels and publication timestamps.

The provider profile version trigger currently increments `profile_version` only when business name, display name, description or website URL changes. Provider service and area edits increment `catalogue_version`. The current confirmation table binds only `profile_version`, not `catalogue_version`.

Existing reviewer RPCs distinguish ordinary reviewers from senior moderators. Ordinary reviewers handle triage; senior moderators make final application decisions. Reviewer access is checked for active status and expiry. The current reviewer conflict table is application-scoped.

## 3. Critical design gaps to resolve before implementation

1. **Confirmation does not bind the full public package.** A confirmation for profile version N does not, by itself, prove that the current service catalogue, service areas, evidence claims, prices, contact routes or image assets are the same package the provider saw. A future confirmation must bind a canonical package version/hash covering every proposed public field and its source versions.
2. **Publication-level reviewer authority is not implemented.** Existing senior-moderator authority concerns application decisions. It must not be silently reused as publication permission. Define a distinct publication permission, reviewer training/policy and independent second-review rule.
3. **Conflict checks are application-level.** A publication decision needs a fresh conflict check against the application/business and any relevant provider relationship; the current schema may need a publication-case conflict record.
4. **No complete public contact/image workflow exists.** The current projection has JSON fields for contact and prices, but the inspected provider profile schema does not establish a verified, permissioned public contact/image source model. Do not populate these fields until that model exists.
5. **Evidence claim suitability needs policy.** `claim_checks` has review states and public label fields, but a precise allowed claim vocabulary, expiry behaviour, and publication approval state must be defined before claims are projected.
6. **Public projection identity/lifecycle mapping is incomplete.** `provider_directory.provider_id` is a generated public identifier, with no declared unique link to `business_profiles.id`. A safe, explicit internal-to-public mapping and idempotent upsert/removal strategy must be designed.
7. **Append-only guarantees must be verified.** Do not assume every row in `private.review_events` is immutable or that a generic event row alone is a sufficient publication decision record. Verify trigger/privilege enforcement and design a dedicated publication decision/audit record if needed.
8. **Profile lifecycle semantics need a state machine.** Existing profile states include unpublished, published, paused, suspended and removed, but transition authority, reinstatement, expiry and public-row deletion/retention semantics are not yet implemented as a publication workflow.

No implementation should proceed until these gaps are resolved against the actual migrations and reviewed policy.

## 4. Proposed publication state machine

The following are proposed publication-case states, not existing database values:

- `draft_review`: package assembled; no public write.
- `awaiting_provider_confirmation`: exact package preview presented to provider.
- `ready_for_independent_review`: valid package confirmation received.
- `awaiting_second_review`: first reviewer recommends publication; no public write.
- `approved_to_publish`: required independent reviewers approve the same package hash.
- `published`: atomic public projection and audit commit succeeded.
- `paused`, `suspended`, `withdrawn`, `removed`: public visibility is disabled or removed under a recorded decision.

Only an explicit publication transaction may transition `approved_to_publish` to `published`. Any material package change returns the case to provider confirmation and review. Failure at any gate leaves the public projection unchanged.

## 5. Required gates

The transaction must re-check, inside the same transaction and under row locks:

1. Business/profile/application exist and are internally linked.
2. Application is in the approved-limited state.
3. Profile is eligible for first publication (not published, suspended or removed).
4. The exact current profile version and catalogue version match the reviewed package.
5. A provider confirmation exists for the exact canonical package hash and is attributable to the owning applicant.
6. Every proposed service is active in the controlled taxonomy and individually approved for the exact scope being published.
7. Every proposed area is active in the controlled area taxonomy, explicitly provider-confirmed and individually approved.
8. Every public evidence label has a current, supported claim check, reviewer, source, scope and non-expired recheck date where applicable.
9. Every price statement has a valid type, EUR amount/unit rules and current provider confirmation.
10. Each public contact route and image has a documented permission/source record. If absent, omit it.
11. The publication reviewer(s) have active, unexpired roles, are not the applicant, have no relevant conflict, and have not participated in a prohibited prior review.
12. The required distinct second reviewer has approved the same package hash where policy requires it.
13. The active publication policy version matches the version supplied by the reviewers.
14. The public slug is valid, unique and not derived from private applicant identifiers.

Any missing, ambiguous, stale or failed gate means no publication.

## 6. Reviewer and independence model

- Define a dedicated publication decision permission. Do not assume `senior_moderator` automatically confers it.
- Re-check reviewer active/suspended/expiry status at decision time.
- Exclude the applicant and any reviewer with a declared or detected conflict.
- A founder-owned, family-connected, financially connected or otherwise conflicted case requires two genuinely independent reviewers; neither may be the applicant.
- First reviewer may recommend only. Second reviewer must be a distinct eligible person and must decide the identical package hash.
- If the required second reviewer is unavailable, the case remains unpublished.
- Record authenticated `auth.uid()`; never infer a human actor from a database-owner session or a mutable `assigned_by` value.
- Define who can pause, suspend, remove and reinstate a listing separately from who can publish it.

## 7. Public projection allowlist

Construct a new JSON/object payload from named approved fields. Never copy a private row or use `to_jsonb(profile)`.

Potential fields, only when specifically approved:

- random public provider ID and reviewed public slug;
- provider-approved display name and description;
- approved service names and narrow approved scopes;
- approved service areas;
- accurate price statement, unit, conditions and last-confirmed date;
- narrow evidence labels with scope and check date;
- permissioned public contact routes;
- permissioned image references;
- publication and last-confirmed timestamps.

Never include applicant/user IDs, application IDs, private email/phone/address, authentication data, raw evidence, storage keys, reviewer identities/notes, conflicts, risk flags, complaint data or internal audit payloads.

The projection schema and API response must be tested field-by-field. A hidden frontend field is not a security boundary.

## 8. Atomic transaction outline

A future server-side function should:

1. Authenticate the caller and establish publication permission.
2. Lock the publication case, business profile and relevant service/area/claim rows in a documented deterministic order.
3. Re-read all gate inputs and compare the current canonical package hash with provider confirmation and every reviewer decision.
4. Reject stale profile/catalogue versions, stale evidence, expired roles, conflicts, duplicate decisions or slug collisions.
5. Build the public allowlist payload explicitly.
6. Insert/update the public directory projection and update private lifecycle state in the same transaction.
7. Append a dedicated immutable publication decision event containing package hash, decision/policy versions, reviewer identities, gate outcomes, public projection ID and transaction timestamp. Keep private details out of the public row.
8. Return a minimal result identifier only.

Any exception must roll back both public and private writes. The function must be inaccessible to anon and ordinary authenticated users; only a narrowly authorised server-side publication workflow may invoke it. Do not expose a generic service-role key to the browser. The precise Supabase execution model, function owner, grants, RLS behaviour and trigger semantics require independent review before implementation.

## 9. Pause, suspension, removal and expiry

- A credible urgent safety, fraud or legal-authorisation concern should trigger a narrowly authorised immediate visibility pause, followed by documented review.
- Expired/withdrawn evidence labels must be removed or the affected listing paused according to policy; stale claims must never remain visible by default.
- Provider withdrawal of publication permission should disable visibility promptly, subject to a reviewed legal retention obligation.
- Material corrections require a new package hash, provider confirmation and renewed review of affected gates.
- Removal should delete or deactivate the public projection while retaining only the minimum private decision/audit data under an approved retention schedule.
- Reinstatement requires a new explicit decision; never silently republish.
- Define service-level targets, monitored ownership and incident escalation before a pilot.

## 10. Required synthetic regression tests before a migration

A disposable PostgreSQL suite must test at least:

- valid publication by an authorised independent reviewer set;
- applicant, ordinary reviewer, anonymous and service-role denial;
- inactive, suspended and expired reviewer denial;
- self-review, declared conflict and detected conflict denial;
- missing or stale provider confirmation;
- changed profile version, catalogue version or package hash;
- changed service, area, price, claim, contact or image after confirmation;
- unapproved, restricted, withdrawn or inactive service/area denial;
- expired, unsupported or withdrawn evidence denial;
- missing public-contact/image permission (field omitted or transaction denied according to policy);
- missing second review, same reviewer twice, or second reviewer on a different package hash;
- duplicate slug and concurrent publication attempts;
- rollback leaves neither partial directory row nor partial private decision;
- public projection contains only allowlisted fields;
- pause, suspension, withdrawal, removal and reinstatement;
- append-only decision/audit enforcement and actor attribution;
- public read access works while all private records remain inaccessible.

Run tests against disposable PostgreSQL first. Then separately assess Supabase-specific Auth, RLS, SECURITY DEFINER ownership, grants, exposed schemas, API behaviour, backup/restore and rollback. Synthetic CI does not establish production security.

## 11. Release gates

No publication migration or live pilot until:

- this design is reviewed against every current migration and updated for exact schema;
- the canonical public-package version/hash and provider re-confirmation flow are implemented;
- publication-specific reviewer roles, conflict handling and independent approval are approved;
- public contact/image permissions and evidence claim policy are defined;
- public projection identity/lifecycle and audit immutability are implemented;
- complete synthetic allow/deny/concurrency/rollback tests pass;
- Supabase-specific security review and recovery plan are complete;
- privacy/legal and operational procedures are approved;
- the founder gives explicit approval for any live pilot.

**Current decision: NO-GO. No publication code is implemented. No SQL has been run in Supabase.**
