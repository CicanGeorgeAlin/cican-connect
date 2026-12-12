# CICAN CONNECT — Provider Evidence Review Workflow Design

**Version:** 1.0  
**Status:** Design only. No evidence-review RPC, reviewer queue, evidence upload or live workflow is implemented. No SQL is run in Supabase.

## 1. Purpose

Define a controlled human workflow for checking one provider evidence claim at a time, recording what the source actually supports, and deciding whether a narrow public label may be proposed. This workflow is separate from application approval and separate from publication approval.

The source of policy is the existing `PROVIDER_EVIDENCE_MATRIX.md` and `PROVIDER_EVIDENCE_PERMISSION_DECISION_RULES.md`. This document specifies process and data handling; it does not independently establish Irish legal requirements.

## 2. Existing schema facts and limitations

Migration 0001 currently defines `private.claim_checks` with:

- `id`, `business_id`, optional `service_offering_id`;
- `claim_type`, `evidence_type`;
- `issuer_or_source`, `evidence_reference_redacted`;
- status: `awaiting_evidence`, `submitted_not_reviewed`, `reviewed_supports_claim`, `unable_to_confirm`, `expired`, `withdrawn`, `rejected`;
- `scope_statement`, `source_checked`, `checked_at`, `reviewer_id`, `recheck_due_at`;
- `public_label`, `public_explanation`, `created_at`.

Important gaps:
- No evidence-review RPC or dedicated evidence reviewer queue currently exists.
- No evidence file upload/storage/scanning workflow exists.
- The evidence table has free-text labels, but no controlled label-template code/version.
- It does not record an explicit entity-match result, legal gate result, official expiry date separately from recheck date, source response outcome, or reviewer decision reason/policy version on the claim row.
- Existing application reviewer roles and second-review controls apply to application decisions; they are not publication roles and do not by themselves prove an evidence reviewer is authorised for every evidence type.
- Existing private `review_events` can record minimised events, but the workflow must not assume every claim change is already audited by a trigger.

No live evidence may be submitted until these gaps are resolved and the backend is independently reviewed.

## 3. Evidence claim lifecycle

Proposed workflow states (not new database enum values):

1. **provider_supplied** — provider has declared a claim and supplied the minimum reference/details. This is not a check.
2. **triage_required** — claim type and required evidence path are being classified.
3. **ready_for_review** — required information is present and an authorised reviewer can begin.
4. **in_review** — reviewer has accepted the case and is checking the authoritative source or document.
5. **supports_claim** — evidence supports only the precise recorded claim/scope as at the check date.
6. **unable_to_confirm** — source unavailable, mismatch unresolved, evidence illegible or result inconclusive.
7. **does_not_support_claim** — source/document contradicts or fails to support the declared claim.
8. **expired_or_stale** — official expiry or platform recheck deadline has passed.
9. **withdrawn** — provider withdrew the claim or permission to rely on the submitted evidence.
10. **superseded** — a newer evidence item or check replaces this record; preserve prior audit history.

Mapping to the current table must be explicit. The existing values do not include all proposed states. Do not silently add values or overload `rejected` to mean source outage, mismatch, expired, or provider withdrawal. A migration proposal must define a backward-compatible mapping and test every existing consumer first.

## 4. Intake and triage

The future provider flow should ask only for what the selected claim type requires:

- exact claim being made and the relevant service;
- person or legal entity the claim relates to;
- issuer/official source and a reference that allows a reviewer to locate the record;
- declared scope, geography and any stated expiry;
- whether the claim is a statutory/legal gate, platform due-diligence item, or job-specific permission;
- minimum document or source details, only where needed.

Do not request identity documents, home addresses, policy numbers or full certificates by default. If a sensitive document is genuinely necessary, a separate secure upload, malware scanning, restricted access, retention and deletion design must exist first. None exists in the current preview.

Triage must:
1. map the claim to the exact row in the service-by-service evidence matrix;
2. identify mandatory legal gates and whether the item is person-, business-, service-, vehicle-, site- or job-specific;
3. check that the claim is not a prohibited or unsupported generic professional claim;
4. identify the correct official source and permitted verification route;
5. set required match fields, scope and freshness rules;
6. reject or return incomplete claims without marking them independently checked.

## 5. Reviewer workbench: minimum case view

The reviewer should see a private, least-privilege case view containing:

- internal claim and business IDs;
- exact service offering ID and service taxonomy label;
- provider's claim wording and declared scope;
- evidence type and source/reference;
- whether this is a legal gate, due diligence or job-specific permission;
- previous checks and current status;
- source-specific checklist, freshness rule and approved public wording template;
- conflict declaration and reviewer permission state.

The reviewer must not see unrelated applicant documents, private contact information, other providers' data or unrestricted account data. The workbench must not expose raw private evidence to a reviewer who does not need it.

## 6. Check procedure and evidence record

For each claim, reviewer records a structured outcome:

### A. Source and method
- source name and official URL/reference;
- access method (official register, issuer confirmation, original document, or other policy-approved route);
- date/time checked;
- whether source is authoritative for the claim;
- source result/reference sufficient for later audit without storing unnecessary personal data.

### B. Identity match
- subject type: business/entity, named individual, vehicle, site/job or other defined subject;
- fields matched and outcome;
- match confidence: exact, partial/unresolved, mismatch;
- how any trading-name/legal-entity/individual relationship was established.

A partial match must not be presented as an exact match. A provider-uploaded image of a card or certificate is not an official register check.

### C. Scope
- exact service/activity;
- permitted/qualified scope;
- geographic, waste-type, vehicle, site or job constraints as relevant;
- exclusions and limitations;
- whether the record supports all, part, or none of the provider's claim.

### D. Validity and freshness
- official start/effective date where available;
- official expiry date where available;
- next recheck due date under the approved claim-specific policy;
- source outage or inability to confirm;
- event-driven recheck triggers.

Do not invent expiry dates or recheck intervals. If no approved freshness rule exists for the claim type, do not publish a current evidence label.

### E. Decision and public wording
- outcome: supports, partially supports, unable to confirm, does not support, expired/stale, withdrawn;
- reason code and short internal rationale;
- exact approved claim scope;
- controlled public label code/template version, if one exists;
- public explanation and its limits;
- reviewer identity, permission/policy version and timestamp.

If the system cannot express a narrow accurate label, omit the label rather than writing a broader one.

## 7. Two-person review and escalation

Not every low-risk identity check necessarily needs two reviewers, but mandatory legal gates and higher-risk claims must follow an approved risk-based policy. The policy must be written before live review begins.

Minimum safeguards:
- reviewer must have active evidence-review authority for the claim type;
- reviewer cannot review a business they own, applied for, materially control or have a declared conflict with;
- a reviewer cannot approve their own evidence submission;
- mandatory legal-gate checks, material mismatches, disputed documents, high-risk claims and exceptions are escalated for independent second review;
- second reviewer independently repeats or validates the critical source/match/scope decision;
- two reviewer identities must be distinct and non-conflicted;
- if the required independent reviewer is unavailable, the claim remains unpublished;
- senior-moderator authority over application decisions is not automatically evidence-review authority.

No publication permission is created by an evidence review decision. A successful evidence check is one input to the separate exact-package and publication workflow.

## 8. Claim-specific rules from the current evidence matrix

The workflow must use the matrix, not a generic upload checklist:

- **CRO/CORE:** identity/registry match only; never infer competence, insurance, trading activity, solvency or regulatory authorisation.
- **Waste collection:** E2 legal gate; match permit holder, status, waste types and geographic collection area. Do not publish the waste-collection service if the applicable permit is not confirmed.
- **Gas work:** E2 legal gate; check current RGI status through the official scheme and match installer/business and relevant scope.
- **Electrical contracting:** E2 legal gate; check Safe Electric registration. If absent from public search, follow the scheme's stated verification route; absence from search is not proof of non-registration.
- **Property services:** E2 legal gate; check current PSRA licence category/status for the relevant service and provider.
- **SPSV passenger transport:** check the relevant vehicle and driver licensing routes; do not expose unnecessary personal details.
- **Tree felling:** distinguish a job/land permission from a contractor qualification; identify the licensee and confirm the actual operation is covered before any job-specific claim.
- **Insurance:** platform due diligence unless a separate legal/contractual requirement applies; document review does not guarantee a customer job is covered.
- **Qualifications:** state exact named qualification and scope; do not infer broader professional authorisation.
- **Customer feedback:** only label the actual method. Do not call it transaction-verified unless the interaction was actually verified.
- **Regulated professional services without a dedicated approved policy:** keep those claims out of the launch directory.

## 9. Audit and change history

Each state transition and review decision must append a minimised private audit event containing:
- claim ID and business ID;
- event/decision type and previous/new state;
- actor identity and source of identity;
- reviewer permission/policy version;
- reason code;
- timestamp;
- source reference identifier and limited metadata necessary to explain the decision.

Do not store raw documents, full register extracts, personal contact data, reviewer free-form sensitive notes or secrets in audit metadata. Do not permit browser roles or service_role to directly read/write private review tables. Append-only enforcement, SECURITY DEFINER ownership/search_path, grants and RLS must be explicitly tested against the actual Supabase role model.

A claim correction must create a new auditable decision/revision or superseding record. Do not erase a prior outcome. Define a privacy/legal retention schedule before retaining any evidence references or documents operationally.

## 10. Decision effects

| Evidence decision | Service/public effect |
|---|---|
| Supports exact claim and all other service gates pass | Claim may be proposed for package snapshot; not published automatically |
| Partially supports claim | Narrow scope; unsupported portion excluded; new provider package confirmation required if public content changes |
| Unable to confirm | No positive label; keep private and allow follow-up/recheck if policy permits |
| Does not support claim | Reject or remove affected claim; assess whether the service itself must be excluded |
| Expired/stale | Suppress public label and affected legally gated service as appropriate until rechecked |
| Withdrawn | Stop relying on evidence; assess service eligibility and invalidate package |
| Source status revoked/suspended | Promptly suppress affected claim/service and escalate; evaluate wider profile pause |
| Mismatch or conflict | Escalate; no positive label while unresolved |

No evidence outcome can set a provider profile to published, write the public directory or bypass package confirmation.

## 11. Synthetic test plan

Before implementation, add tests for:

1. All current claim status values and proposed mapping.
2. Claim belongs to the correct business and optional service offering.
3. Cross-business service-offering reference rejected.
4. Missing source, checked date, scope, reviewer or identity match blocks positive decision.
5. E2 legal gate cannot pass using provider-supplied evidence alone where official source check is required.
6. CRO match never emits competence/insurance/authorisation label.
7. Each regulated service maps to the correct official check path and scope.
8. Source outage and inconclusive results are not treated as invalidity or positive verification.
9. Exact match versus partial match versus mismatch.
10. Expiry and recheck due dates suppress labels at the correct boundary.
11. Revoked/suspended source status triggers prompt suppression and audit.
12. Provider withdrawal invalidates any pending package confirmation.
13. Reviewer role missing, expired, suspended or wrong scope is denied.
14. Self-review, applicant review and declared conflict are denied.
15. Mandatory second review requires two distinct reviewers.
16. Reviewer decision is immutable/audited and attributed to the authenticated actor.
17. Public label code/template version is allowlisted; provider free text cannot create a label.
18. No raw evidence reference/document URL/private note enters package payload or public directory.
19. Evidence change after package confirmation invalidates the package.
20. All error paths roll back decision and audit writes atomically.
21. Public directory remains empty during evidence workflow tests.
22. RLS, function owner, SECURITY DEFINER search_path, grants and Supabase API exposure are tested against actual Supabase roles.

## 12. Implementation sequence and current boundary

1. Approve a claim-type rule catalogue for all 73 service taxonomy entries, using the existing evidence matrix.
2. Define evidence reviewer permissions, conflict rules and risk-based second-review triggers.
3. Decide whether to extend `claim_checks` or introduce immutable claim-review records; preserve existing status compatibility.
4. Define controlled public-label templates and versioning.
5. Design secure document handling only if a real use case requires uploads.
6. Implement reviewer queue and trusted source-check workflow only after independent SQL/security review.
7. Add synthetic allow/deny, scope, expiry, concurrency and audit tests.
8. Separately integrate eligible evidence into immutable provider package snapshots.
9. Keep publication disabled until all publication and Supabase gates are met.

**Current decision: NO-GO for implementation, live evidence collection or Supabase installation.** This is a workflow design only. No provider evidence is held, no reviewer workbench exists, no evidence-review RPC exists and no SQL is run in Supabase.
