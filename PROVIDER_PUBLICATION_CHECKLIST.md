# CICAN CONNECT — Controlled Publication Checklist

**Status:** Operational design only. This checklist does not publish records, create an endpoint, accept applications or authorise a live provider pilot.

Use one completed checklist for each exact public profile version. A missing, ambiguous, expired or failed gate means **do not publish**. Never treat application approval, a provider's service declaration or a profile-confirmation receipt as publication approval.

## 1. Case identity and scope

Record privately:

- Internal application and business identifiers.
- Random public profile identifier proposed for the projection.
- Exact profile version and immutable content hash (or equivalent canonical version record).
- Date the review began and the policy/checklist version used.
- Reviewer identity, role, authentication context and any declared conflict.
- Whether this is a first publication, material change, correction, pause review or reinstatement.

Do not place applicant personal details in public identifiers, URLs or public audit metadata.

## 2. Gate-by-gate review

For every gate record **pass / fail / not applicable**, the evidence reference, source, scope, check date, reviewer and reason. A not-applicable result must include a reason.

| Gate | Required decision before publication |
|---|---|
| Authority | Proportionately check that the applicant is authorised to represent the named business. Record what was checked; do not expose identity documents. |
| Business identity | Check the legal/business identity and trading name against appropriate reliable sources. Resolve material mismatches before proceeding. |
| Service scope | Review each service separately against the current Provider Evidence Matrix. Record precise scope, exclusions and any service-specific legal/authorisation gate. |
| Service area | Confirm the provider explicitly selected each area and that the area declaration is current and accepted for this exact version. Never infer coverage from an address or neighbouring area. |
| Evidence claims | Tie each proposed public claim to a specific source, claim, scope, outcome, reviewer, check date and any expiry/recheck date. Omit unsupported, expired, disputed or ambiguous claims. |
| Price | Check price type, EUR amount where applicable, unit, conditions, inclusions, exclusions and last-confirmed date. Omit a price that cannot be represented accurately. |
| Contact and images | Confirm permission for each public contact route and each image, including the intended public use. Do not expose private contact details or image source files. |
| Provider sign-off | Obtain affirmative provider approval of the complete exact profile version, including every public field, service, area, price, evidence label, contact route and image. Record actor, timestamp, consent wording/version and method. |
| Independent publication review | An authorised reviewer who is not the applicant and has no unresolved conflict checks the complete package. Founder-owned, family-connected or otherwise conflicted cases require a second independent reviewer. |
| Public projection | Preview the exact allowlisted output. Verify that no private fields, evidence files, reviewer notes, internal flags or unnecessary personal data are present. |
| Operations readiness | Confirm the correction, complaint, pause, suspension, expiry and removal routes have a named owner and are actually monitored. If not, do not publish. |

Application approval is a separate workflow. A second reviewer on an application decision does not automatically satisfy the independent publication review gate.

## 3. Exact-version rule

Before the final decision:

1. Re-read the current profile version and compare it with the version the provider approved.
2. Confirm no material field changed after provider sign-off.
3. Treat changes to business identity/display name, service scope or exclusions, service areas, price, evidence wording, contact routes or images as material.
4. If any material change occurred, return the profile for fresh provider sign-off and repeat the affected reviews.
5. Reject stale, missing or mismatched confirmation. Do not infer consent from silence or a prior generic application checkbox.

## 4. Public projection allowlist

Build the public record from an explicit field allowlist, never by copying a private application or profile row.

Potential public fields, only when individually approved:

- random public profile identifier and public slug;
- provider-approved trading/display name and description;
- approved service names, scopes and exclusions;
- explicitly confirmed and accepted service areas;
- approved price statement, unit/conditions and last-confirmed date;
- narrow evidence labels with scope and check date;
- expressly approved public contact route;
- approved image assets with permission record;
- public publication state and last profile confirmation date.

Never publish by default:

- applicant legal name, personal email, personal phone, home address or identity details;
- application/account/authentication identifiers;
- raw evidence documents, document URLs, storage keys or unredacted register extracts;
- reviewer notes, internal comments, risk flags, complaint details or private audit payloads;
- unpublished services, areas, prices, claims, contact routes or images;
- customer or complainant information.

A field hidden in the interface is not protected. Enforce the allowlist in the server/database boundary and test the actual API response.

## 5. Final decision record

A future publication mechanism must atomically record, at minimum:

- internal business/profile reference and exact version;
- provider confirmation reference and timestamp;
- each gate outcome and evidence reference;
- reviewer identity, role, decision, reason code and policy version;
- second reviewer identity and decision where required;
- allowlisted public fields actually written;
- publication state and timestamp;
- append-only audit event linked to the transaction.

The transaction must reject unresolved conflicts, stale versions, incomplete gates and concurrent conflicting decisions. A failed transaction must leave no partial public record. Browser clients must not write directly to the public projection.

## 6. Pause, correction, suspension and removal playbook

| Trigger | Immediate handling | Re-publication condition |
|---|---|---|
| Credible safety, fraud, legal-authorisation or serious trust concern | Suppress the affected profile/claim while triaged; restrict internal access to case details. | Documented resolution and fresh independent review of affected gates. |
| Expired or withdrawn evidence | Suppress the affected evidence label; do not leave stale wording visible. | Current evidence checked and recorded, then re-approved. |
| Material provider correction | Keep changed content unpublished; preserve the prior approved version for audit. | Provider re-confirms the new exact version and reviewer approves it. |
| Provider withdraws publication permission | Suppress the public projection promptly, subject to applicable legal obligations. | New explicit provider permission and full review. |
| Removal decision | Remove public projection; retain only the minimum private audit record under an approved retention schedule. | New application/review only if policy permits; never silently restore. |

For every event, record the trigger, time received, triage owner, affected fields, action taken, decision reason, provider communication where appropriate, reviewer and closure time. Do not expose complainant identity or internal investigation notes.

Retention and deletion periods must come from an approved privacy/legal assessment. This checklist does not invent a retention period or determine legal obligations.

## 7. Pre-pilot release gate

A live pilot remains **NO-GO** until all are true:

- The Provider Evidence Matrix and relevant Irish legal requirements have been independently reviewed and updated.
- Privacy notice, provider terms, lawful basis, retention/deletion schedule and data-subject request handling are approved.
- A monitored support/complaint route and named operational owner exist.
- Independent publication reviewers and conflict handling are available.
- The publication transaction, allowlist and pause/removal controls are implemented server-side.
- Synthetic tests cover every required allow/deny case in the publication policy against the selected backend and real authentication/API configuration.
- Backup, restore, rollback, incident and deletion procedures have been tested.
- The founder explicitly approves the live provider pilot.

## 8. Current implementation boundary

As of this document:

- No publication endpoint or publication RPC exists.
- No live provider data or public provider inventory exists.
- The Supabase migrations remain committed to GitHub only and have not been executed in Supabase.
- Existing PostgreSQL CI tests validate application/reviewer workflows and provider-side no-auto-publication boundaries; they do not validate a publication transaction.
- This checklist is not proof of legal compliance, evidence verification or production security.

**Default decision: unpublished.**
