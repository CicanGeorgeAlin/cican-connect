# CICAN CONNECT — Provider Trust and Transparency Framework

**Version:** 1.0  
**Status:** Public-trust policy design only. Not legal advice, not a live verification service, and not approval to collect or publish provider data. No SQL is run in Supabase.

## 1. Promise to customers

CICAN CONNECT should help people understand what a provider says about their business and what CICAN CONNECT has actually checked. It must not imply that a listing, evidence label, platform review or customer comment guarantees safety, quality, availability, insurance cover or a successful job.

The governing rule is:

**Say exactly what was checked, for whom, against which source, within what scope, and on what date — and explain what the check does not establish.**

A provider profile may contain several different kinds of information. They must be visually and semantically separated:
- information supplied by the provider;
- information checked against a named source;
- documents reviewed by CICAN CONNECT;
- customer feedback collected under a stated method;
- publication and moderation status;
- limitations, exclusions and last-confirmed dates.

A profile or service category appearing on the website does not mean CICAN CONNECT has approved a provider in that category. At present, the site has no live provider records.

## 2. Trust is not one score or badge

Do not calculate a single trust score from E0–E5, number of documents, number of labels, complaint volume, provider tenure or payment.

The evidence matrix's E0–E5 levels describe different evidence types, not quality grades:
- **E0 — Provider supplied:** information entered by the provider; not independently checked.
- **E1 — Identity/business record checked:** a defined business or trading-name record was checked against an appropriate source.
- **E2 — Service authorisation checked:** relevant official registration/licence/permit checked for the exact provider, service and status.
- **E3 — Insurance document reviewed:** a current document was reviewed for named insured, dates and stated cover description.
- **E4 — Qualification evidence reviewed:** a named qualification/certification was reviewed for the stated person and scope.
- **E5 — Customer feedback:** feedback collected under a documented method.

These levels are not interchangeable, cumulative or a ranking. E5 feedback is not a professional credential. E3 document review is not a promise that a particular job is covered. E1 identity checking is not proof of competence, solvency, trading activity or authorisation.

## 3. Public information classes and disclosure

Every public profile field should be assigned to a clear class:

| Class | Customer-facing meaning | Minimum disclosure |
|---|---|---|
| Provider supplied | The provider supplied this information; CICAN CONNECT has not independently checked it | Label as provider-supplied; show last provider confirmation where available |
| Source checked | A defined record or status was checked against a named source | Source, date, exact subject and scope, and limits |
| Document reviewed | A document was reviewed for stated fields | Document type, named subject, date/validity and limits; never expose the document |
| Qualification reviewed | A named qualification was reviewed for a named person and scope | Exact qualification, person/scope where appropriate, check date and limits |
| Customer feedback | Feedback collected using a stated process | Method, moderation status and whether the transaction was actually verified |
| Platform decision | A platform decision about a specific profile, service or claim | What decision applies, its scope and date; do not imply government endorsement |
| Not checked / unavailable | CICAN CONNECT has not completed or cannot currently complete the check | Plain statement; no positive badge or implied approval |

Do not use ambiguous labels such as “trusted”, “verified”, “approved”, “safe”, “fully vetted”, “government approved” or “100% checked” without a precise, separately approved meaning. The current policy expressly prohibits blanket claims.

## 4. Explain every positive evidence label

Every positive label must have a nearby plain-language explanation. The explanation must answer:
1. What exact fact was checked?
2. Which person, business, service, vehicle, site or document did it relate to?
3. Which source or document type was used?
4. What date was it checked?
5. What scope, status, geography or validity period was covered?
6. What does the check not prove?
7. When will the label be rechecked or cease to display, under an approved claim-specific rule?

Examples of explanation patterns (illustrative only; a real label may appear only after the actual check and required approvals):

- **Business record checked:** “A named business or trading-name record was compared with the stated source on the displayed date. This does not establish service competence, insurance, trading activity or permission for regulated work.”
- **Registration/permit checked:** “The named registration or permit was checked for the identified provider and stated activity on the displayed date. The result applies only to the recorded scope and status; job-specific permissions may still be required.”
- **Insurance document reviewed:** “A document was reviewed for the named insured, dates and stated cover description. This is not a confirmation that every job, activity, claim or circumstance is covered.”
- **Qualification evidence reviewed:** “Evidence for the named qualification was reviewed for the stated person and scope. It does not establish competence in unrelated work or replace any separate legal authorisation.”
- **Customer feedback:** “Feedback was collected using the method described. It is not described as transaction-verified unless the interaction was actually verified under the published method.”

Do not display a positive label if its source, identity match, scope, date, freshness rule, reviewer, permission or controlled template is missing or unresolved.

## 5. Status language and visual hierarchy

Keep these statuses separate in wording and design:

- **Provider information supplied** — source is the provider.
- **Checked against [source]** — independent source check actually completed.
- **Document reviewed** — document review, not a guarantee of cover or outcome.
- **Not checked** — no independent check completed.
- **Check unavailable / inconclusive** — a check could not establish a current result; this is not proof of invalidity.
- **Expired / recheck due** — no longer present as a current positive label.
- **Under review / temporarily paused** — a process state, not a finding of wrongdoing.
- **Removed / withdrawn** — public content is no longer displayed; it does not automatically explain the reason or establish misconduct.

Do not use colour alone to communicate status. Pair text with accessible iconography, sufficient contrast and screen-reader labels. Do not make a positive evidence badge visually stronger than the actual scope and limitations explanation. Do not place all evidence types in one row of identical “verified” ticks.

## 6. Freshness, source outages and changed circumstances

There is no universal evidence expiry period. Each claim type needs an approved, service-specific recheck rule based on source behaviour, official expiry, risk and operational capacity.

- If an official credential/permit has an expiry date, do not show a current label beyond that date.
- If a source reports revocation, suspension or withdrawal, suppress the affected positive label promptly.
- If a required recheck deadline passes, mark stale and suppress until rechecked.
- If the source is unavailable or inconclusive, do not describe the result as invalid; also do not continue to present it as a current positive check.
- Provider-reported renewal is not independent confirmation.
- Narrowed scope requires a narrower label and package review.
- A claim expiry does not automatically mean every other part of the business profile is invalid.

If reliable monitoring and a named operational owner do not exist, time-sensitive positive labels cannot be launched.

## 7. Service-specific boundaries

The Provider Evidence Matrix remains the authority for service-specific gates and examples. The public interface must preserve its distinctions:

- Legal gate: a requirement that applies to an activity or particular job.
- Platform due diligence: a proportionate platform check, not a statutory requirement.
- Job-specific permission: permission or licence that may relate to a landowner, client, operator or particular project rather than a generic provider credential.

Examples already stated in the matrix:
- CRO/CORE record checking is an identity/registry check, not proof of competence, insurance or authorisation.
- A broad handyman listing must not imply electrical or gas work is approved.
- Routine garden maintenance must not imply arborist qualification, pesticide authorisation or tree-felling permission.
- A tree-felling licence relates to the relevant land/operation and is not a generic contractor licence.
- Waste collection for business requires the relevant permit check before the waste-collection service is published.
- RGI wording must not be used unless current RGI status has been checked for the relevant scope.
- A removals listing does not itself authorise waste collection.

Do not generalise one service's check to another service or infer legal status from a provider's category selection.

## 8. Provider profile transparency requirements

A future real profile should show, where applicable and approved:
- provider-approved trading/display name and description;
- exact services, inclusions, exclusions and limitations;
- provider-confirmed service areas;
- price type, amount where supplied, unit, conditions, inclusions/exclusions, VAT treatment where known, and last-confirmed date;
- evidence labels with source, date, scope and explanation;
- contact route expressly approved for public display;
- image provenance/permission assurance where an image is displayed;
- profile information last confirmed date;
- a correction/report route only when that route is monitored and operational.

Do not publish:
- private applicant identity/contact details;
- home addresses or private contact routes;
- evidence files, document URLs, storage keys or unredacted source extracts;
- private reviewer notes, complaint details or internal risk flags;
- unapproved services, areas, prices, contact routes or images.

The public directory must be a curated allowlisted projection, not a direct view of application data.

## 9. Provider and customer rights

Providers should be able to:
- see what information is attributed to them;
- correct inaccurate provider-supplied details;
- understand the scope and reason for evidence decisions;
- challenge a decision through an independent appeal route once operational;
- withdraw public permission for a field or image, subject to applicable obligations;
- request profile pause or removal.

Customers should be able to:
- distinguish provider statements from platform checks;
- understand the limits of each evidence label;
- report inaccurate, outdated, misleading or unsafe public information;
- understand whether a profile or claim is temporarily paused without being told an unproven allegation is fact.

These rights are design requirements only. The complaint, correction and appeal channels are not implemented or monitored.

## 10. CICAN CONNECT's own accountability

CICAN CONNECT should publish a clear platform-methodology page before real listings appear. It should explain:
- what the platform checks and does not check;
- the E0–E5 evidence definitions;
- how service-specific legal gates are determined and reviewed;
- how freshness and source outages are handled;
- how reviewers are authorised and conflicts managed;
- how provider consent and public fields are controlled;
- how complaints, corrections, appeals and urgent restrictions work;
- how policy versions and material changes are communicated;
- how customers can distinguish a platform check from a government/regulator decision;
- the limits of the platform and the fact that customers must make their own service-provider decisions.

Maintain a public change log for material methodology changes. Do not disclose private reviewer identities, security-sensitive details, provider documents, complainant identities or internal deliberations.

CICAN CONNECT must not sell evidence labels, verification outcomes, review scores or publication approval. Payment must never change a trust decision. Any future sponsored placement must be visibly separate from organic relevance and evidence status.

## 11. Required consistency checks

Before a profile is approved for public display, confirm:
1. Every public claim has an identified source type and exact scope.
2. Provider-supplied statements are not presented as independently checked.
3. Every positive evidence label has a controlled template and explanation.
4. Every date and expiry/recheck status is grounded in recorded data.
5. The displayed wording does not exceed the actual evidence.
6. No E0–E5 level is treated as a quality score or ranking.
7. No identity check implies competence, insurance or authorisation.
8. No document review implies guaranteed insurance coverage.
9. No qualification check implies unrelated competence.
10. No customer feedback is called transaction-verified without the documented verification method.
11. Legal gate, platform due diligence and job-specific permission are clearly distinguished.
12. Private data and internal review records are absent from the public projection.
13. Material changes have exact provider reconfirmation and independent review.
14. A live correction/complaint route and named owner are operational.
15. Source freshness can actually be monitored; otherwise the label is not displayed.

## 12. Required synthetic tests

1. E0 appears as provider-supplied, never independently checked.
2. E1 cannot imply competence, insurance or trading activity.
3. E2 label is limited to exact provider, service, status and scope.
4. E3 never renders “fully insured” or guaranteed job cover.
5. E4 renders only the named qualification and checked scope.
6. E5 states the feedback method and transaction-verification limitation.
7. No combined E0–E5 score or provider trust ranking is generated.
8. Missing source/date/reviewer/scope prevents a positive label.
9. Expired/stale/withdrawn claims suppress positive wording.
10. Source outage/inconclusive is distinct from invalid/contradicted.
11. No universal expiry is applied where none is approved.
12. CRO/CORE wording does not imply competence or regulatory authorisation.
13. Handyman category does not bypass electrical/gas gates.
14. Tree-felling permission is not rendered as a generic contractor licence.
15. Waste permit is matched to applicable waste types and areas.
16. Insurance document review carries a scope limitation.
17. Private contact, evidence files and reviewer notes never enter public output.
18. A material profile change invalidates prior confirmation.
19. A temporary pause is not displayed as a finding of wrongdoing.
20. A report/appeal cannot automatically set a positive evidence label.
21. Sponsored placement cannot alter evidence status or organic ranking.
22. Public methodology and change log contain no private case information.
23. Missing monitored complaint route blocks publication.
24. Every rendered claim can be traced to an immutable package and policy version.

## 13. Current state and release decision

**NO-GO for live trust labels or provider publication.** This framework creates no badge renderer, trust score, provider review, complaint form, policy admin, public methodology page, publication endpoint or database change. No provider/customer data is collected. No SQL is run in Supabase.

Before activation:
1. Review and approve the evidence matrix, decision catalogue, permission rules and policy governance as one consistent policy set.
2. Obtain qualified review for service-specific legal gates and public claims.
3. Define claim-specific freshness rules and named monitoring owners.
4. Implement controlled label templates and exact package provenance.
5. Complete independent privacy/security review of the public projection.
6. Implement and monitor complaint, correction, pause, removal and appeal routes.
7. Pass synthetic tests against the actual selected backend and public output.
8. Obtain explicit founder approval for a live pilot.

Until then, the current static website remains a discovery prototype with no live provider listings or platform verification.
