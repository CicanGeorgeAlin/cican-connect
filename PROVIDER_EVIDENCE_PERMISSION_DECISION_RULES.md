# CICAN CONNECT — Evidence, Permission and Publication Decision Rules

**Version:** 1.0  
**Status:** Design policy for review only. Not legal advice, not a live operational procedure, and not approval to collect or publish provider data.

## 1. Purpose and authority

This document resolves implementation decisions that the existing evidence matrix, publication policy, checklist and package designs leave open. It does not replace the service-by-service evidence matrix. If a legal gate or official source is uncertain, the claim stays unpublished until specialist review.

The policy uses the existing evidence levels E0–E5 and the existing claim statuses. It does not turn evidence levels into a score or general quality rating.

## 2. Evidence record contract

The current `private.claim_checks` schema already includes claim type, evidence type, issuer/source, redacted reference, status, scope, source checked, checked date, reviewer, recheck due date, public label and explanation. The future package builder may use a claim only if all required fields for that claim type are present and coherent.

Minimum rules:

- A claim must be linked to the business and, where relevant, the exact service offering.
- A claim must identify what person/entity was checked, and what activity, geography, date range and limitations the result covers.
- `reviewed_supports_claim` is necessary but not sufficient: the reviewer must have checked the appropriate source and recorded scope and dates.
- `awaiting_evidence`, `submitted_not_reviewed`, `unable_to_confirm`, `expired`, `withdrawn` and `rejected` never support a positive public evidence label.
- A null `checked_at`, missing source, ambiguous match, missing scope or missing reviewer means no public label.
- A redacted evidence reference is for internal traceability only; it is never a public link or public payload field.
- A public label must be generated from an approved controlled wording template, not free text supplied by a provider.
- The explanation must say what the check establishes and what it does not establish.

The schema's current free-text `public_label` and `public_explanation` are not, by themselves, a controlled wording system. A future implementation needs a policy/template identifier and version, plus an allowlisted label code.

## 3. Freshness and expiry decision rules

Do not invent one universal evidence lifetime. Each claim type needs a documented recheck rule based on the source's update behaviour, the legal/official expiry, the claim's risk and the platform's actual ability to recheck it.

For each claim type define:
- authoritative source and allowed checking method;
- whether an official expiry date exists;
- whether a periodic recheck is required even without expiry;
- event triggers (complaint, mismatch, source status change, provider notice);
- maximum period the public label may remain visible without recheck;
- action on missed recheck and named operational owner.

Enforcement rules:

1. If an official credential/permit has an expiry date, do not display a current label beyond that date.
2. If the source status becomes revoked, suspended, withdrawn or cannot be confirmed, suppress the affected label promptly.
3. If a recheck deadline passes, mark the claim stale and suppress the label until rechecked. A scheduled job is not yet implemented; without reliable monitoring, the label cannot be launched.
4. A source outage or inconclusive result is not proof of invalidity, but it is also not a current positive check. Suppress the positive label and record the inconclusive state for human review.
5. Provider-reported renewal is not independent confirmation.
6. A claim's scope narrowing or widening requires review; never preserve a broad old label when only a narrower scope remains supported.
7. Evidence expiry does not necessarily mean the entire business profile must be removed. Suppress the affected claim/service and assess whether remaining public content is still accurate and safe.

## 4. Public wording catalogue rules

Allowed labels must be narrow, source-specific and dated. Use the existing examples in `PROVIDER_EVIDENCE_MATRIX.md` only after the actual check is completed. Examples include:

- “Business record checked — CRO/CORE — [date]”
- “Safe Electric registration checked — [date]”
- “RGI registration checked — [date]”
- “PSRA licence checked — [category] — [date]”
- “Waste collection permit checked — [waste types/areas] — [date]”
- “Insurance document reviewed — [date]”
- “Qualification evidence reviewed — [qualification/scope] — [date]”

Do not use “verified provider”, “fully vetted”, “licensed professional”, “fully insured”, “approved by CICAN”, “government approved” or any blanket quality/safety claim. Never convert E1 into competence, E3 into guaranteed job cover, E4 into broad professional authorisation or E5 into verified transaction feedback.

Every label requires a nearby plain-language explanation, for example: a business-register check confirms the record match on the date checked; it does not establish competence, insurance, trading activity or authorisation for regulated work.

## 5. Public contact permission model

No public contact details should be copied from an application or assumed from a website, register or email correspondence.

Before a future contact field can be considered, the private source record must capture:
- contact channel and exact value/reference;
- whether it is business/public or personal/private;
- person/business with authority to grant permission;
- explicit permission for CICAN CONNECT to display that exact channel/value publicly;
- exact package revision/hash the provider reviewed;
- purpose and presentation context;
- permission wording/version, actor, timestamp and method;
- withdrawal timestamp/reason and audit event.

Permission is field-specific and purpose-specific. Consent to display a business website does not imply consent to display a personal mobile number or email. A provider may select a public contact form or business website instead of publishing a phone/email address. Do not expose private review contacts.

No such permission table or UI exists today. Until it is implemented, reviewed and tested, omit public contact data from package snapshots and keep the public directory empty.

## 6. Image permission and rights model

An image may be published only when both the right to use it and the permission for the intended display are documented. Provider upload alone is not proof of ownership or licence.

A future private image-asset record must capture:
- asset UUID, storage reference and cryptographic checksum;
- creator/rights holder and who supplied it;
- source/original URL where relevant;
- rights basis (creator-owned, written licence, commissioned work, or other reviewed basis);
- exact permitted uses, channels, territory and duration;
- whether people, customers, homes, workplaces, number plates or other identifying details appear;
- any required model/property permission or redaction assessment;
- provider's approval of the exact crop/thumbnail/public presentation;
- permission evidence reference, reviewer, check date and withdrawal/expiry state.

Do not publish images copied from Google, social media, competitor websites or customer reviews without a documented rights basis. Do not assume a business logo is free to reuse. If a person or private property is identifiable, conduct a separate privacy/permission assessment. Keep originals and permission documents private; expose only a processed approved derivative.

No image upload, storage, scanning, consent or takedown workflow exists. Therefore image fields must remain omitted from the public package.

## 7. Independent publication authority

Existing application reviewer and senior-moderator permissions are not publication permissions. A separate capability must be created and reviewed; no existing role should implicitly gain it.

Proposed capability names (design labels only):
- `publication_reviewer`: can inspect a package and record a recommendation/decision within assigned scope.
- `publication_approver`: can authorise publication only after all required gates and independent review are complete.
- `publication_role_admin`: founder-controlled assignment/revocation of publication capabilities.

Required controls:
- role grants are server-managed, time-bounded where appropriate, audited and revocable;
- publication reviewer cannot approve their own business, their own application, a business they control, or a declared conflict;
- applicant, provider owner and anyone materially involved in preparing the package cannot be its final approver;
- founder-owned, family-connected or other conflicted cases require two independent people, neither conflicted; if unavailable, do not publish;
- one person cannot satisfy both required reviewer identities;
- role suspension, expiry or revocation blocks new decisions and must be rechecked at publication time;
- existing senior-moderator authority over application decisions is not sufficient;
- AI may assist with extraction/checklist preparation but cannot decide evidence validity, approve or publish.

The final publication authority and conflict policy require founder and independent legal/security review before implementation.

## 8. Decision table for package eligibility

| Condition | Package outcome |
|---|---|
| All source records complete, current and allowlisted; no contact/images proposed | May proceed to provider preview after trusted snapshot creation |
| Provider service declaration is pending | Exclude that service; do not imply approval |
| Area not explicitly provider-confirmed and approved | Exclude that area |
| Mandatory legal gate not confirmed | Exclude the regulated service; do not publish a generic label that masks it |
| Evidence is missing, stale, withdrawn, disputed or mismatched | Exclude its public label; escalate where the underlying service legality depends on it |
| Contact permission absent | Omit contact field |
| Image rights/permission absent | Omit image |
| Provider confirmation absent or hash differs | Do not review/publish |
| Publication reviewer absent, conflicted, suspended or expired | Do not approve |
| Independent second reviewer required but unavailable | Do not publish |
| Monitoring/complaint/removal operations not staffed | Do not publish |
| Source or policy changed after confirmation | Invalidate package and require fresh snapshot/confirmation/review |

## 9. Lifecycle and operational triggers

- **Stale evidence:** suppress the affected label; create a private review task.
- **Credential revoked or legal gate fails:** suppress the affected service immediately and assess whether wider profile pause is required.
- **Contact permission withdrawn:** remove that contact field from public display; if it is the only contact route, the profile may remain non-contactable or be paused under a documented policy.
- **Image permission withdrawn or rights challenged:** suppress the image immediately pending review; retain only minimal audit evidence under the approved retention schedule.
- **Material profile/service/price/area/evidence change:** new package revision and new provider confirmation.
- **Publication role revoked:** block pending decisions and reassess any active publication if the decision was compromised.
- **Complaint or credible safety concern:** triage, preserve necessary private records, suppress affected claims while assessed, and record the outcome.

Every operational trigger needs a monitored owner and response-time policy before go-live. This document does not set legal retention periods or service-level promises.

## 10. Explicit no-go list

Until separately designed and tested, do not:
- accept live provider applications or evidence uploads;
- collect public contact permissions or image permissions through the preview;
- display real providers, service coverage, evidence labels, ratings or prices;
- use existing application reviewer roles to publish;
- run automatic evidence rechecks or claim a scheduled monitoring system exists;
- build public contact/image fields into the immutable package;
- execute migrations in Supabase.

## 11. Required tests before implementation

Add tests for: every claim status; missing reviewer/source/scope/date; official expiry and missed recheck; revocation and inconclusive source; controlled label template/version; contact permission per field/value/package; permission withdrawal; image rights/source/use/crop/withdrawal; identifiable people/property review; publication-role separation; self-review and conflict rejection; two distinct reviewers; role expiry/revocation; package invalidation on policy/permission/source changes; suppression and audit; and no public projection while any required operational owner is absent.

**Current decision: NO-GO.** Policy design only. No live data, collection, upload, publication or Supabase SQL execution.
