# CICAN CONNECT — Evidence Decision Codes and Public Label Catalogue

**Version:** 1.0  
**Status:** Design only. No controlled decision catalogue, label renderer, evidence-review RPC or live reviewer workflow is implemented. No SQL is run in Supabase.

## 1. Purpose and governing rules

This catalogue makes evidence-review outcomes consistent and prevents reviewers from inventing broad public claims. It follows the existing evidence matrix and evidence permission decision rules.

The existing evidence levels E0–E5 are descriptive evidence types, not a score. They must never be added into a rating or used to rank providers. A positive evidence decision applies only to the exact subject, claim, service, scope, source and check date recorded.

This catalogue does not establish new legal requirements, freshness periods or official checking routes. Those remain governed by the service-by-service evidence matrix and must be rechecked before operational use.

## 2. Decision dimensions must remain separate

A reviewer must not collapse these into one generic “verified” outcome:

1. **Source outcome:** source supports, does not support, cannot be checked, or is inconclusive.
2. **Identity match:** exact, partial/unresolved, mismatch, or not applicable.
3. **Scope result:** full, partial, outside scope, or unclear.
4. **Legal gate:** not applicable, required and confirmed, required but not confirmed, or uncertain/escalated.
5. **Freshness:** current under an approved claim-specific rule, expired, stale, or no rule defined.
6. **Permission:** public wording/field permission exists or does not exist.
7. **Publication eligibility:** separate package and publication decision; never set by evidence review alone.

A claim is eligible for a positive evidence label only when all required dimensions for that claim type pass. Any missing mandatory dimension fails closed.

## 3. Controlled decision codes

Proposed stable codes (design labels; not database enum values yet):

| Code | Meaning | Required action | Positive public label? |
|---|---|---|---|
| `SRC_SUPPORTS` | Appropriate source supports the exact declared fact | Record source, method, date, subject match and scope | Only if all other required dimensions pass |
| `SRC_PARTIAL` | Source supports only part of the declaration | Narrow claim/scope; exclude unsupported portion | Only for the narrowed claim after required re-confirmation |
| `SRC_NOT_SUPPORTS` | Source contradicts or does not support the claim | Reject affected claim; assess service eligibility | No |
| `SRC_UNAVAILABLE` | Authoritative source cannot be reached | Record outage and retry/escalation path | No |
| `SRC_INCONCLUSIVE` | Result is ambiguous or cannot establish outcome | Hold for human follow-up | No |
| `MATCH_EXACT` | Relevant person/entity/vehicle/site matches | Record matching fields and source | Necessary where applicable, not sufficient alone |
| `MATCH_PARTIAL` | Some identifiers match but subject identity remains unresolved | Escalate or request clarification | No |
| `MATCH_MISMATCH` | Subject does not match the provider/claim | Reject or investigate possible misrepresentation | No |
| `SCOPE_FULL` | Evidence covers exact declared service/scope | Record boundaries and exclusions | Only with all other gates |
| `SCOPE_PARTIAL` | Evidence covers narrower activity/area/period | Narrow listing and obtain new exact-package confirmation | Only for supported narrow scope |
| `SCOPE_OUTSIDE` | Claim falls outside evidence scope | Exclude claim/service or obtain correct evidence | No |
| `SCOPE_UNCLEAR` | Scope cannot be reliably determined | Escalate; no positive claim | No |
| `LEGAL_NA` | Matrix says this legal gate is not applicable | Record rationale and source-policy version | Does not itself create a label |
| `LEGAL_CONFIRMED` | Required legal authorisation/permit checked for exact subject, activity and status | Record official source, match, scope, status and validity | Narrow E2 label may be considered |
| `LEGAL_NOT_CONFIRMED` | Required legal gate not confirmed | Do not activate affected regulated service | No |
| `LEGAL_ESCALATED` | Legal interpretation or source path uncertain | Hold claim for specialist review | No |
| `FRESH_CURRENT` | Within approved claim-specific freshness rule | Record expiry/recheck due date or policy basis | May be considered |
| `FRESH_EXPIRED` | Official expiry passed | Suppress affected label/service as applicable | No |
| `FRESH_STALE` | Platform recheck due date passed | Suppress label pending recheck | No |
| `FRESH_POLICY_MISSING` | No approved freshness rule exists | Hold claim; define rule before launch | No |
| `PERMISSION_GRANTED` | Exact public field/label use is expressly authorised | Bind permission to exact package revision/hash | Necessary for permitted public content |
| `PERMISSION_MISSING` | No valid field-specific permission | Omit field/label/image | No |
| `PERMISSION_WITHDRAWN` | Permission withdrawn | Suppress affected public content and invalidate package | No |
| `REVIEW_CONFLICT` | Reviewer has actual or declared conflict | Remove assignment and reassign | No |
| `REVIEW_SECOND_REQUIRED` | Policy requires independent second review | Hold until second distinct reviewer completes | No |
| `REVIEW_DISAGREEMENT` | Reviewers reach different material outcomes | Preserve both results and escalate | No |
| `REVIEW_COMPLETE` | All required evidence checks completed | Make claim eligible for package consideration only | Not a publication decision |

### Reason-code rules

- Every terminal or escalated outcome requires a controlled reason code.
- Codes describe the decision, not a personal judgement about the provider.
- Free-text rationale is private, concise and minimised; never render it as a public label.
- A reviewer cannot choose `SRC_SUPPORTS` if identity, scope, legal gate or freshness is unresolved.
- `REVIEW_COMPLETE` cannot be used to bypass a required second review.
- No code can set `profile_status='published'` or write `public.provider_directory`.

## 4. Controlled public label catalogue

The label is selected from a versioned template, never authored freely by the provider or reviewer. Placeholders are populated only from validated structured fields.

| Label code | Template | Minimum conditions |
|---|---|---|
| `LBL_PROVIDER_SUPPLIED` | “Provider information supplied” | E0 only; visually distinguish from independent checks |
| `LBL_BUSINESS_RECORD` | “Business record checked — {source} — {checked_date}” | E1; exact business/trading-name match; explanatory limitation nearby |
| `LBL_AUTHORISATION` | “{authorisation_name} registration checked — {checked_date}” | E2; current official check, exact provider/person/service/scope and legal gate confirmed |
| `LBL_WASTE_PERMIT` | “Waste collection permit checked — {waste_types_and_areas} — {checked_date}” | E2; permit holder, status, waste types and geographic collection area matched |
| `LBL_INSURANCE_DOCUMENT` | “Insurance document reviewed — {checked_date}” | E3; named insured, policy period and stated activity reviewed; no guarantee of job cover |
| `LBL_QUALIFICATION` | “Qualification evidence reviewed — {qualification_and_scope} — {checked_date}” | E4; named qualification, subject and exact scope established |
| `LBL_FEEDBACK_METHOD` | “Customer feedback — {method}” | E5; documented collection method and accurate description; not called transaction-verified unless verified |

The matrix's examples remain the source for exact service-specific wording. The templates above are catalogue identifiers, not permission to display a label for every provider.

### Required explanation pairings

- **Business record:** confirms a registry record match on the date checked; it does not establish competence, insurance, trading activity or authorisation.
- **Authorisation:** confirms the specific registration/licence/permit status and scope checked; it does not guarantee work quality or authorise activities outside that scope.
- **Waste permit:** confirms only the matched permit holder, waste types, geographic area and status at the check date; it is not a general quality rating.
- **Insurance document:** records that a document was reviewed; it does not guarantee that a particular job is covered or a claim will be paid.
- **Qualification:** identifies the exact qualification and scope reviewed; it does not imply broader professional authorisation or competence.
- **Customer feedback:** explains how feedback was collected; it does not imply a verified transaction unless the interaction was actually verified.
- **Provider supplied:** identifies unverified provider-entered information and must not be visually confused with independent checks.

## 5. Template rendering and validation

A future renderer must:
1. Resolve the label code against an active, immutable template version.
2. Verify all required fields exist and are valid for that template.
3. Verify claim status, source outcome, identity match, scope, legal gate, freshness and permissions.
4. Verify the claim is linked to the exact business and service offering where required.
5. Render only allowlisted placeholders; no arbitrary HTML, Markdown or provider-supplied label text.
6. Attach the required plain-language limitation/explanation.
7. Record the template ID/version in the exact provider package snapshot.
8. Exclude internal source references, reviewer IDs, private rationale and raw evidence from the public payload.
9. Fail closed if a placeholder, policy version, source, permission or freshness check is missing.
10. Invalidate and require new provider package confirmation when a material label or explanation changes.

Templates must be versioned. Never edit a template version already used in a provider-confirmed package; create a new version and trigger package review/confirmation where the rendered public content changes.

## 6. Disagreement and escalation protocol

1. Preserve the first review as an immutable result.
2. A second reviewer records their own source, match, scope, legal-gate and freshness findings.
3. If both agree, record the independent review completion and its policy/template versions.
4. If they disagree on a material field, set the case to an unresolved escalation state; do not average outcomes or automatically choose the more permissive result.
5. A third specialist or designated policy owner may resolve the issue only if qualified and non-conflicted under an approved policy.
6. The resolution must state which evidence/source facts changed the outcome, who decided, why, and when.
7. If no eligible resolver is available, retain the more restrictive public state: no positive label and no affected regulated service activation.
8. A later source update or new evidence creates a new review/revision; it does not erase the earlier disagreement.

The catalogue does not define who is legally qualified to resolve a particular issue. Specialist escalation rules must be approved per claim type before live use.

## 7. Mapping to current schema: explicit gap

Current `private.claim_checks.status` values are:
- `awaiting_evidence`
- `submitted_not_reviewed`
- `reviewed_supports_claim`
- `unable_to_confirm`
- `expired`
- `withdrawn`
- `rejected`

These values cannot safely represent every decision dimension above. In particular, the current row does not independently store match outcome, scope outcome, legal-gate result, source outage versus inconclusive, official expiry versus platform staleness, permission state, second-review disagreement, reason code or template version.

Do not cram all dimensions into the existing status column or free-text `public_label`. Before implementation, choose either:
- separate immutable claim-review decision records plus controlled catalogue tables; or
- a carefully reviewed extension with explicit columns and versioned event history.

The choice requires a migration design, compatibility review of every existing RPC/test, RLS/grant analysis, and synthetic PostgreSQL tests. No schema change is made by this document.

## 8. Required synthetic tests

1. Each decision code is accepted only in the permitted lifecycle state.
2. Positive source outcome without exact identity match is denied.
3. Positive source outcome without adequate scope is denied.
4. Legal-gate-required service cannot pass with `LEGAL_NA`.
5. Legal uncertainty, source outage and inconclusive results cannot emit positive labels.
6. E0 cannot render an independent-check label.
7. E1 business record label cannot imply competence, insurance or authorisation.
8. E2 label requires official source, exact match, scope and current status.
9. Waste permit label requires matched holder, waste types and geographic area.
10. E3 wording cannot claim a job is guaranteed covered.
11. E4 wording cannot imply broader authorisation.
12. E5 wording cannot claim transaction verification without verification.
13. Missing or expired freshness policy blocks positive label.
14. Expired/stale/revoked/withdrawn evidence suppresses label.
15. Missing/withdrawn field permission suppresses label and invalidates package.
16. Reviewer free text and provider free text cannot create a label.
17. Unknown label code/template version fails closed.
18. Template version used by a confirmed package cannot be mutated.
19. Material template update requires package revision and new provider confirmation.
20. First/second reviewer disagreement remains visible and blocks positive completion.
21. Conflicted reviewer cannot decide or resolve escalation.
22. Only an authorised, non-conflicted specialist can resolve escalated disagreement.
23. Evidence review cannot publish or write the public directory.
24. Public output excludes source references, reviewer IDs, private rationale and raw evidence.
25. Decision and audit event are atomic; failures roll back both.
26. Current schema status compatibility is preserved until an approved migration replaces it.
27. All permissions, RLS, function ownership/search_path and API exposure are tested against the actual Supabase configuration.

## 9. Current decision

**NO-GO for implementation and live evidence operations.** This is a decision/wording design only. It creates no database objects, permission grants, reviewer queue, renderer or publication endpoint. No provider data is collected, no evidence is uploaded, no public listing is created and no SQL is run in Supabase.
