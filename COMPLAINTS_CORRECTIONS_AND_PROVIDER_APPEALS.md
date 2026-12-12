# CICAN CONNECT — Complaints, Corrections and Provider Appeals

**Version:** 1.0  
**Status:** Operational design only. No complaint form, inbox, case-management system, appeal workflow or live support operation is implemented. No provider/customer data is collected. No SQL is run in Supabase.

## 1. Purpose and boundaries

This design specifies how a future CICAN CONNECT operation should receive, triage, investigate and close:
- customer reports about a provider profile, service description, price, contact route or evidence label;
- provider requests to correct their own information;
- provider challenges to an evidence decision or publication decision;
- urgent safety, fraud, legal-authorisation, privacy or security concerns;
- requests to pause, suspend or remove a public profile.

A complaint is a report that requires assessment, not proof that misconduct occurred. A provider appeal is a request for an independent review, not an automatic reversal. A correction request does not itself establish that the current public record is wrong. Record the allegation and the outcome separately.

This is not an emergency service, regulator, court, ombudsman or substitute for contacting the appropriate public authority. The future public instructions must tell people to contact emergency services or the relevant authority directly when there is immediate danger or a matter outside CICAN CONNECT's remit. The platform must not promise to investigate or resolve matters it cannot control.

## 2. Core principles

1. **Safety first:** promptly restrict potentially dangerous or materially misleading public claims while assessing credible urgent concerns.
2. **Fairness:** distinguish allegation, evidence, finding and action; give affected providers a fair opportunity to respond where safe and appropriate.
3. **Independence:** the subject of a complaint, original decision-maker or conflicted person must not be the sole investigator or appeal reviewer.
4. **Proportionality:** restrict only the affected claim, service, contact route or profile where that adequately controls the risk.
5. **Privacy:** collect the minimum information needed; keep complainant identity, private documents and investigation notes out of public profiles.
6. **Evidence and provenance:** preserve source, time, scope, actor, decision reason and relevant policy version.
7. **No retaliation:** do not penalise a provider merely for receiving a complaint or a customer for making a good-faith report.
8. **No automatic guilt or clearance:** complaint volume alone is not proof; a provider response alone is not independent verification.
9. **Accessible route:** the future process must be usable without requiring public posting or disclosure of sensitive information.
10. **Honest limits:** publish only the process and response commitments that the team can actually operate.

## 3. Separate case types

| Case type | Submitted by | Question to resolve | Typical route |
|---|---|---|---|
| Customer listing report | Customer or other reporter | Is public information inaccurate, unsafe, misleading, outdated or inappropriate? | Triage, preserve, verify, correct/restrict/close |
| Provider correction | Provider or authorised representative | What exact profile field or source record should be corrected? | Verify authority, compare sources, update private draft, reconfirm material package |
| Evidence decision appeal | Provider | Was the evidence decision made using the correct source, identity, scope, policy and process? | Independent reviewer rechecks the exact claim and decision record |
| Publication decision appeal | Provider | Was the publication gate or exact-package decision applied correctly? | Separate publication reviewer examines gate record and package version |
| Urgent safety/legal report | Any reporter | Is immediate restriction needed while a credible risk is checked? | Priority triage, narrow suppression, specialist escalation |
| Privacy/security report | Any reporter | Is personal data exposed or a security control compromised? | Restricted incident handling, containment and incident process |
| Removal/withdrawal request | Provider or authorised person | Should publication permission or profile visibility be withdrawn? | Verify authority, promptly suppress, assess retention separately |

Do not merge these into one generic complaint status or let an appeal silently overwrite the original evidence decision.

## 4. Intake design and minimum information

A future intake route should ask only for what is needed to identify and assess the issue:
- case type;
- public profile URL or public profile identifier, if relevant;
- affected service, claim, field or image;
- concise description of the concern or requested correction;
- when the issue occurred or was observed, if known;
- source or supporting material, only where relevant and safely accepted;
- safe reply route, optional unless necessary for follow-up;
- whether there is an immediate safety or privacy concern.

Do not request passwords, full payment-card details, unnecessary identity documents, medical details, criminal-history information, or unrelated sensitive personal data. Do not invite people to upload evidence until secure storage, access control, malware scanning, retention and deletion are implemented and reviewed. Do not ask a reporter to investigate, confront a provider or obtain documents unlawfully.

For anonymous reports, assess the information supplied. Do not promise an individual response if there is no reply route. A missing reply address must not automatically discard a credible urgent safety report.

### Acknowledgement and expectations

The future service must define and publish realistic acknowledgement and update targets only after an operational owner and monitored channel exist. This design deliberately sets no response-time promise. If a target is missed, the case must remain visible in an internal overdue queue and be escalated; silence must not close a case.

## 5. Triage and priority

A trained triage person should classify the report:

- **P0 — Immediate safety/privacy/security concern:** credible imminent danger, active exposure of sensitive information, or serious ongoing security issue. Use the incident/emergency escalation path immediately; suppress the smallest adequate public scope.
- **P1 — Material risk or legal-authorisation concern:** credible indication that a required authorisation is absent/expired, a serious misrepresentation exists, or a public claim may cause significant harm. Restrict affected claim/service promptly pending review.
- **P2 — Material accuracy or permission issue:** incorrect identity, service scope, price, contact permission, image rights or evidence label. Preserve the current record and assess a targeted correction/pause.
- **P3 — Routine correction or service complaint:** non-urgent description, coverage, formatting or customer-experience concern. Route to ordinary review.
- **P4 — General feedback or out-of-scope matter:** record only if useful and proportionate; explain limits or signpost appropriately.

Priority reflects urgency and potential harm, not the truth of the allegation. A high-priority case is not a finding against a provider.

Triage must record:
- priority and reason;
- case type and affected public fields;
- immediate containment decision and actor;
- conflict check;
- assigned owner and required specialist;
- whether provider notification should be delayed to protect a reporter, investigation or safety;
- next review point under the future approved operating procedure.

## 6. Immediate restriction and preservation

Where a credible concern could make a public claim unsafe or materially misleading:
1. Preserve the exact public package, relevant evidence-decision records and audit references.
2. Restrict the affected label, service, contact route, image or profile as narrowly as practicable.
3. Record what was hidden, when, by whom, why and under which authority.
4. Do not delete the underlying evidence or rewrite the historical decision.
5. Notify the appropriate policy owner and specialist reviewer.
6. Consider provider notice when safe and appropriate; record reasons for any delay.
7. Restore visibility only after the applicable gates are rechecked and an authorised independent decision is recorded.

A precautionary pause is not a final finding of wrongdoing. Do not publicly label a provider as fraudulent, unsafe or non-compliant merely because a report was received.

## 7. Investigation workflow

### Step 1 — Validate and scope
- Confirm the profile/case reference and affected claim.
- Identify the relevant policy, evidence matrix, package hash and decision versions.
- Separate first-hand observations, documents, official-source results, opinion and hearsay.
- Identify missing information without pressuring the reporter to disclose unnecessary personal data.

### Step 2 — Conflict and independence check
- Check whether the investigator, reviewer or approver is the provider, complainant, original decision-maker, family-connected, financially connected or otherwise conflicted.
- Reassign if independence is not credible.
- Material evidence/publication appeals require a reviewer independent of the original decision and any conflicted party.

### Step 3 — Obtain provider response where appropriate
- Explain the specific issue and the information needed to respond.
- Provide a reasonable response opportunity under a separately approved service standard.
- Do not disclose complainant identity or private evidence unless there is a lawful and necessary reason.
- Do not delay urgent protective action while awaiting a response.
- Record non-response as non-response, not as admission.

### Step 4 — Recheck evidence
- Use the source and method permitted by the relevant service-specific policy.
- Confirm subject identity, scope, geography, dates, status and source limitations.
- Record the check method and result; distinguish source unavailable from source contradicting the claim.
- Do not expand a claim beyond what the evidence supports.
- If legal interpretation is uncertain, hold the claim and refer to a qualified specialist; do not improvise a legal conclusion.

### Step 5 — Decide and record
Possible outcomes:
- `SUBSTANTIATED_CORRECTION` — the reported factual error is supported and corrected.
- `PARTIALLY_SUBSTANTIATED` — only part of the concern is supported; specify the part.
- `NOT_SUBSTANTIATED` — available evidence does not support the report; this is not proof the report was malicious.
- `INCONCLUSIVE` — evidence is insufficient, unavailable or ambiguous; keep restrictions where necessary.
- `OUT_OF_SCOPE` — the matter is outside platform remit; provide a suitable signpost where known.
- `WITHDRAWN` — reporter withdraws the report; independent safety concerns may still require action.
- `DUPLICATE_LINKED` — link to an existing case without discarding new evidence.
- `NO_ACTION_REQUIRED` — reasoned decision that no correction/restriction is required.

These are proposed case outcomes, not current database enums. A case may result in multiple actions affecting different fields.

## 8. Provider correction workflow

1. Verify that the requester controls or is authorised to represent the relevant provider profile.
2. Identify the exact field and source of truth; do not accept a correction that would conceal a relevant legal or evidence issue.
3. Keep the requested change private and unpublished while assessed.
4. For simple typographical changes with no effect on meaning, record the correction and independent check under the future Class A/B policy.
5. For material changes to identity, service scope, areas, price, evidence wording, contact routes or images, rebuild the complete immutable package.
6. Obtain provider confirmation of the exact new package revision/hash where publication policy requires it.
7. Repeat affected evidence and independent publication reviews.
8. Preserve the prior public package and decision history; do not mutate history.
9. Publish only through a separately approved and tested publication transaction. No such transaction currently exists.

## 9. Provider appeal workflow

A provider may challenge:
- a source/identity/scope result;
- a freshness or expiry decision;
- a controlled label or explanation;
- a service-specific evidence gate;
- a reviewer conflict or procedural failure;
- a publication checklist outcome;
- a pause, suspension or removal decision.

Appeal requirements:
1. Identify the exact original decision, claim, policy version and package revision.
2. State the disputed finding or process issue and provide relevant grounds.
3. Assign an independent reviewer who did not make the original decision and has the required scope/authority.
4. Preserve the original decision while marking it as under appeal; keep any precautionary restriction if risk remains.
5. Recheck the underlying source and evidence rather than merely reviewing the original reviewer's conclusion.
6. Permit a second independent review where the evidence remains disputed, a legal gate is material, or the applicable policy requires it.
7. Record one outcome: `UPHELD`, `VARIED`, `OVERTURNED`, `REMANDED_FOR_REVIEW` or `INADMISSIBLE`, with reasons and policy version.
8. If varied or overturned, create a new decision record; never edit or erase the original.
9. Rebuild and re-confirm the public package if public content changes.
10. Communicate the outcome and any further internal review route that actually exists.

An appeal does not guarantee reinstatement or publication. If no independent reviewer is available, the appeal remains pending and the affected claim stays unpublished or appropriately restricted.

## 10. Customer communication and provider fairness

Communications should:
- acknowledge receipt where a reply route exists;
- identify the case reference and general process stage;
- avoid sharing private reviewer notes, complainant identity or confidential evidence;
- explain whether the case is within platform scope;
- distinguish temporary restriction from a final finding;
- explain the outcome in plain language and identify what changed;
- avoid promising compensation, refunds, legal outcomes or action by third parties.

Where a customer reports a service dispute between customer and provider, CICAN CONNECT may assess accuracy of its own listing and platform conduct, but must not represent itself as deciding contractual liability or guaranteeing a remedy.

## 11. Privacy, security and retention

Before enabling intake, complete and approve:
- purpose and lawful-basis assessment for each case type;
- privacy notice and clear controller/processor responsibilities;
- data minimisation and optional/required field rationale;
- secure authenticated staff access and least privilege;
- safe document intake, malware scanning, encryption and access logging if uploads are ever introduced;
- retention schedule by case type and legal hold rules;
- access, correction, export and deletion request procedure;
- incident response and breach escalation;
- processor/vendor review and data-location assessment.

Keep complainant contact details separate from the case narrative where practicable. Restrict sensitive attachments and identity details to named authorised reviewers. Do not put personal data in public URLs, analytics events, GitHub issues or public audit logs.

Do not invent a retention period. Preserve only what is justified by an approved legal/privacy assessment, and delete or anonymise when the approved period expires unless a documented legal hold applies.

## 12. Audit record and metrics

A future append-only case event record should capture:
- random case ID and case type;
- received/created timestamps and channel;
- priority, triage rationale and affected public package/claim;
- reporter identity/contact only in a separately protected field, where supplied and necessary;
- assigned owner and conflict declarations;
- provider notice and response events;
- evidence sources, methods, scope and check dates;
- pause/correction/suspension/removal actions and actor;
- original and appeal decisions, reasons and policy versions;
- communications sent and closure reason;
- retention/deletion review date and any legal hold reference.

Operational metrics should be aggregated and privacy-preserving:
- cases by type and priority;
- acknowledgement and resolution times once measured;
- upheld/varied/overturned appeal rates;
- repeat issue categories;
- overdue case count;
- time to suppress urgent claims;
- correction and removal frequency.

Do not publish provider-level complaint counts, rankings or performance claims without a separately approved, fair methodology and appropriate privacy review. Complaint volume alone must not be used as a provider quality score.

## 13. Required synthetic tests

1. Anonymous urgent safety report can be triaged without a reply address.
2. Missing required case reference routes to clarification, not automatic adverse finding.
3. Duplicate reports link to an existing case while preserving new evidence.
4. P0/P1 reports trigger the correct restricted triage path.
5. A precautionary pause is not rendered as a public misconduct finding.
6. Only the smallest adequate public scope is suppressed.
7. Reporter identity and private notes never enter the public projection.
8. Provider cannot edit or close a complaint about themselves.
9. Conflicted investigator/reviewer is blocked or reassigned.
10. Original decision-maker cannot be sole appeal reviewer.
11. Appeal cannot erase or overwrite original decision history.
12. Provider non-response is not treated as admission.
13. Source unavailable/inconclusive is distinct from source contradiction.
14. Legal uncertainty blocks positive public wording pending specialist review.
15. Material correction invalidates prior package confirmation.
16. Re-publication requires exact provider confirmation and independent review.
17. Removal request promptly suppresses publication while retention is assessed separately.
18. Retention expiry deletes/anonymises eligible case data but preserves only approved minimum audit.
19. Staff permissions prevent unauthorised access to complainant identity and attachments.
20. Logs, notifications and errors do not leak personal data or secrets.
21. Customer dispute is not represented as a platform adjudication of contractual liability.
22. No case outcome directly writes the public directory without the separate publication transaction.
23. Emergency restriction and restoration are fully audited.
24. Metrics are aggregate and do not rank providers by raw complaint volume.

## 14. Current implementation boundary and go/no-go

**NO-GO for live complaint intake or provider appeals.** This document creates no form, inbox, upload, storage, notification, staff role, case table, appeal RPC or publication endpoint. It collects no data and executes no SQL in Supabase.

Before activation:
1. Approve an operational owner and independent escalation coverage.
2. Approve privacy notice, lawful basis, retention and security controls.
3. Define response targets that the team can actually meet.
4. Confirm service-specific legal escalation contacts and emergency signposting.
5. Implement private case storage, access controls, append-only events and tested deletion.
6. Implement conflict-aware assignment and independent appeal review.
7. Integrate narrow suppression with the separately reviewed publication system.
8. Complete synthetic tests, independent security review and founder approval.

Until these gates pass, CICAN CONNECT must not invite customers or providers to submit complaints through a non-existent or unmonitored channel.
