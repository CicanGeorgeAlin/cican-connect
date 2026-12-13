# CICAN CONNECT — Data Subject Rights and Privacy Operations Workflow

**Version:** 1.0  
**Status:** Operational design for Irish/EU legal and privacy review. Not a privacy notice, legal opinion, or live rights-request service.

## 1. Purpose and current boundary

This document designs a controlled process for receiving, verifying, assessing, responding to and closing privacy-rights requests concerning CICAN CONNECT. It connects the privacy principles, data classification, retention schedule and complaint/correction safeguards into one accountable workflow.

It covers requests relating to access, rectification, erasure, restriction, objection, portability where applicable, consent withdrawal where consent is the relevant basis, and complaints about personal-data handling.

**Current state:** CICAN CONNECT remains a static GitHub Pages prototype. There is no live provider application, customer enquiry, complaint intake, privacy request portal, connected Supabase backend or operational privacy inbox. This document creates no form, inbox, account, database object, upload or data collection. No SQL is run.

**NO-GO for accepting live privacy requests through CICAN CONNECT** until the launch gates in section 14 are met and a real monitored contact route is published.

## 2. Operating principles

1. **Rights are assessed individually.** A request is not automatically granted or refused merely because it uses a particular label.
2. **No unnecessary identity collection.** Verify the requester proportionately, using information already held where possible.
3. **Purpose-by-purpose assessment.** Map each record to its purpose, lawful basis, retention rule and controller/processor role.
4. **Separate public suppression from private erasure.** Removing a public listing/contact field is not the same operation as deleting every internal record.
5. **No blanket retention or deletion.** A hold affecting one record does not justify retaining unrelated data; a deletion request does not automatically erase records that must lawfully be retained.
6. **Protect third parties.** Access responses must not disclose another person's rights, confidential information or personal data without a proper assessment.
7. **Human accountability.** A trained, authorised person owns the decision; automation may assist discovery but must not silently decide complex rights or exceptions.
8. **Traceable but minimised audit.** Record the request, decision and actions without duplicating the sensitive content being requested.
9. **Clear communication.** Explain what was searched, what was done, what could not be done and why, in plain language.
10. **No unsupported promises.** Publish only response channels, roles and time commitments that CICAN can actually operate.

## 3. Rights and request types

| Request type | What the person is asking | Required assessment |
|---|---|---|
| Access | Confirmation of processing and access to their personal data and relevant processing information | Identify controller-held data, purposes, categories, recipients, sources, retention information and applicable copy/access scope |
| Rectification | Correction of inaccurate or incomplete personal data | Identify the exact data, verify the correction, preserve necessary decision history and propagate corrected values |
| Erasure | Deletion of personal data | Assess each purpose, legal obligation, applicable exception, active dispute/hold and linked copy |
| Restriction | Limit use of data in circumstances where restriction applies | Flag the affected records, prevent incompatible use, and permit only authorised handling while restricted |
| Objection | Object to processing where the right applies, including relevant legitimate-interest or direct-marketing processing | Identify the purpose and basis, assess the grounds and applicable overriding reasons; stop direct marketing where required |
| Portability | Receive or transmit qualifying data in a structured, commonly used, machine-readable format where applicable | Assess legal scope, data supplied by the person, processing basis and technical feasibility |
| Consent withdrawal | Withdraw consent where consent is the basis for the particular processing | Stop the consent-based activity prospectively as required; assess other purposes/bases separately without retrospectively relabelling the basis |
| Complaint about privacy handling | Raise a concern about collection, use, access, disclosure, security or response | Route to privacy lead; assess internally and explain the route to the relevant supervisory authority |

This table is an operational classification, not a determination that every right applies to every data type or processing activity. Applicability, conditions, exceptions and response obligations require qualified Irish/EU privacy review.

## 4. Intake: minimum request information

A future channel should request only:
- the requester's name or account/business reference sufficient to locate the relevant record;
- a safe reply route;
- the right or outcome requested, if the person knows it;
- enough context to identify the relevant relationship, record, event or approximate period;
- an optional preferred format or accessibility adjustment.

Do not require the requester to use legal terminology or identify every system where their data may exist. Do not ask for a full identity-document scan by default. If more information is genuinely necessary to identify the person or locate records, explain why and request the minimum additional detail.

Accept requests in accessible plain language. The process must not require a public social-media post or public disclosure of sensitive facts. Anonymous information may be assessed as a security/privacy report, but a personal-rights response may not be possible where the person cannot be identified or safely contacted.

## 5. Identity and authority verification

Before disclosing personal data or making a change:
1. Check whether the request can be matched to an authenticated account or an existing reliable contact/record reference.
2. Use information already held and a proportionate verification challenge where needed.
3. If an agent, solicitor, parent, guardian or other representative acts for the person, verify authority to the extent necessary.
4. Avoid collecting new identity evidence if a lower-intrusion method is adequate.
5. Restrict any verification material to the privacy case and delete it under the approved schedule when no longer necessary.
6. Record the method and outcome, not unnecessary identity-document contents.

Do not disclose whether a named person has an account or provider application until identity and authority are sufficiently established. If verification is inadequate, explain what minimum information is needed and keep the request restricted.

## 6. Case lifecycle and responsibilities

Proposed states (design labels, not database enums):

- `RECEIVED` — request arrived through a monitored, approved channel.
- `IDENTITY_CHECK` — proportionate identity/authority assessment.
- `SCOPE_REVIEW` — clarify request and identify relevant purposes/systems.
- `SEARCH_IN_PROGRESS` — authorised custodians locate relevant records.
- `LEGAL_PRIVACY_REVIEW` — complex right, exception, third-party or hold question escalated.
- `ACTION_APPROVED` — decision and scope authorised.
- `ACTION_IN_PROGRESS` — correction, restriction, export, suppression or deletion being performed.
- `QUALITY_CHECK` — verify all relevant systems/copies and response content.
- `RESPONDED` — response sent through a verified safe route.
- `CLOSED` — actions, reasons and any follow-up are recorded.
- `REOPENED` — new information or challenge requires reassessment.

### Accountabilities

- **Privacy request owner:** accountable for case tracking, scope and communication.
- **System/data custodians:** search only the systems they administer and report results securely.
- **Privacy/legal reviewer:** assesses rights, exceptions, third-party disclosure, holds and complex issues.
- **Security lead:** supports access/log discovery and incident escalation where needed.
- **Independent reviewer:** checks a disputed or high-impact decision where practical and required by the approved policy.

No person should approve their own access to unrelated private data merely because they are handling a request. Staff access remains least-privilege and case-scoped.

## 7. Search and data mapping

The request owner creates a scoped search plan using the approved data inventory and retention register. Potential locations include:
- provider application and private contact records;
- business profile source fields and service/area declarations;
- evidence metadata and any separately approved private object store;
- package confirmations, reviewer decisions and audit events;
- complaints, corrections, appeals and correspondence;
- customer enquiries, only if a future feature is approved;
- support/email systems, exports and processor-held copies;
- security logs and backups, subject to their separate access and retention controls.

Search only identifiers and time ranges necessary for the request. Record systems searched, custodian, search date, scope and outcome. Do not copy entire databases into the case file. Do not search GitHub issues, public repositories or unrelated personal accounts as a substitute for an approved data inventory.

Where CICAN CONNECT acts only as a processor for a particular operation, follow the approved contract and controller instructions; do not independently decide the controller's request unless the agreed role and law require it. Roles must be determined per actual data flow, not assumed globally.

## 8. Decision framework by right

### 8.1 Access

- Confirm whether personal data about the requester is processed.
- Compile relevant personal data and required supplementary information from authorised systems.
- Check third-party rights, confidentiality, security and applicable limits before disclosure.
- Provide the response in a secure, accessible format.
- Do not expose reviewer credentials, other providers' data, complainant identity or unrelated third-party content.
- Explain any withheld or redacted material and the basis at an appropriate level, subject to legal review.

### 8.2 Rectification

- Identify the exact field and the alleged inaccuracy/incompleteness.
- Verify the corrected value proportionately, particularly for identity, authority, legal status or public claims.
- Correct the authoritative source and propagate to public projections, caches and processors where required.
- Preserve a minimal history of the correction and decision where justified; do not leave stale public data active.
- Distinguish correction of factual personal data from a disagreement with a professional opinion or historical decision. Escalate contested cases rather than silently rewriting history.

### 8.3 Erasure

- Map the data to every purpose and retention-register row.
- Identify any applicable legal obligation, exception, narrowly scoped hold or unresolved claim.
- Separate public removal from private deletion and backup expiry.
- Delete or irreversibly anonymise eligible data and linked copies under the approved lifecycle procedure.
- If some data cannot be erased, restrict it to the permitted purpose and explain the reason where legally appropriate.
- Never use one held item as a reason to retain an entire application or unrelated customer record.

### 8.4 Restriction

- Identify the exact data and processing affected.
- Apply a technical restriction that prevents ordinary use and downstream disclosure.
- Permit only the handling allowed by the applicable law and approved procedure.
- Notify relevant recipients/processors where required.
- Record when restriction starts, its scope, review trigger and how it may be lifted.

### 8.5 Objection

- Identify the processing purpose, lawful basis and specific objection.
- Escalate where the right depends on a balancing assessment or particular statutory conditions.
- Stop the relevant activity where required while the objection is assessed.
- Do not use data for direct marketing after a valid objection where the law requires cessation.
- Record the decision, reasons and any restriction/stop action.

### 8.6 Portability

- Confirm that the relevant processing and data fall within the legal conditions for portability.
- Export only the in-scope data in a structured, commonly used, machine-readable format where required.
- Protect the export with a secure delivery method and verify the recipient.
- Do not include inferred scores, reviewer notes or unrelated third-party data merely because they are stored beside the person's data.

### 8.7 Consent withdrawal

- Identify the exact processing operation that relied on consent.
- Record the withdrawal and stop that consent-based operation as required.
- Remove any public contact/image field whose permission is withdrawn, independently of other retention questions.
- Assess separate purposes and lawful bases individually; do not retrospectively change the basis for past processing.
- Do not make access to an unrelated service conditional on consent that is not necessary for it.

## 9. Third-party recipients and processors

For each approved action, determine whether recipients/processors must be informed of rectification, erasure or restriction. The request owner must:
- identify recipients from the data-flow/vendor register;
- send only the minimum instruction needed;
- use an authenticated channel;
- record recipient, instruction, date and acknowledgement/failure;
- escalate a failed or disputed action;
- assess whether the requester must be told about recipients or any limitation.

Do not claim every internet cache, search engine or independent third party can be erased directly by CICAN CONNECT. Take the actions within CICAN's control, document them, and explain limits accurately.

## 10. Response and legal timing

The workflow must use the applicable statutory response periods and extension rules determined by qualified Irish/EU privacy counsel for the actual request and circumstances. This design deliberately does not invent a deadline or service-level promise.

At intake, record the legally relevant receipt date and any permitted clock adjustment only after review. The case system should calculate reminders from the approved rule, alert the owner before a due date, and escalate overdue cases. A request must not be closed merely because a target date was missed.

A response should state:
- the request understood and scope assessed;
- whether the request was granted, partly granted, refused or not applicable;
- actions taken and relevant categories/systems searched, at an appropriate level;
- any limitation or refusal reason that may lawfully be explained;
- any remaining action, processor dependency or review route;
- how to raise a concern with the relevant supervisory authority, including the Irish Data Protection Commission where appropriate.

Do not publish response-time promises until the operational channel is staffed and the legal rules are confirmed.

## 11. Audit, security and record minimisation

A future privacy case record should contain only:
- random case reference;
- received date/time and approved channel;
- right/request type and scoped purpose;
- identity/authority verification method and result;
- relevant subject/account references;
- systems searched and custodians;
- decision, reason code, policy/legal review reference;
- actions, recipients and completion/failure;
- response date, delivery route and closure status;
- retention review trigger and any authorised hold reference.

Keep identity evidence, request narrative and data exports in separate restricted locations where practicable. Never place personal data, attachments, access tokens or sensitive case narratives in public GitHub issues, repository files, CI logs, URLs or analytics events. Encrypt exports and restrict download access. Use an append-only event history for important actions, without logging full personal-data payloads.

## 12. Escalation and complaints

Escalate to qualified privacy/legal review when:
- identity or representative authority cannot be resolved proportionately;
- the request involves special-category or criminal-offence data;
- a legal hold, statutory exception or third-party rights may limit the response;
- controller/processor responsibilities are unclear;
- a request covers multiple systems/vendors or international transfers;
- a disclosure could expose another person or compromise safety/security;
- the requester disputes a refusal or the completeness of a search;
- a suspected breach or unauthorised disclosure is identified.

A rights request that reveals a possible data breach must also enter the restricted incident-response process. Do not merge the privacy request with a public provider complaint or disclose the requester's identity to a provider without a lawful, necessary reason.

## 13. Required synthetic tests

1. Request can be received in plain language without naming a legal right.
2. No live request channel is advertised until an accountable owner and monitored route exist.
3. Requester identity is checked proportionately using existing account/contact data where possible.
4. Inadequate authority blocks disclosure to an agent or representative.
5. Requester cannot receive another provider's or complainant's personal data.
6. Search plan covers only systems in the approved data inventory.
7. Each searched system and custodian is recorded without copying entire datasets.
8. Access response includes only the verified subject's in-scope data and required information.
9. Third-party information is reviewed/redacted before disclosure.
10. Rectification updates the authoritative source and required public projections/caches.
11. Contested opinion or historical decision is escalated, not silently rewritten.
12. Erasure is assessed separately for each purpose and retention row.
13. A narrow legal hold does not block unrelated deletion.
14. Public suppression occurs promptly even if a private record remains under a valid hold.
15. Restriction blocks ordinary downstream use and is audited.
16. Objection routes to the correct purpose/basis assessment.
17. Consent withdrawal stops only the relevant consent-based processing and public permission.
18. Portability is offered only where the legal conditions apply.
19. Processor instructions are sent securely and failures are escalated.
20. No invented deadline or response promise appears in user-facing content.
21. Applicable legal clock and extension rule are versioned and reviewed.
22. Missed target does not silently close a request.
23. Export is securely delivered to a verified recipient.
24. Request and deletion audit records contain no unnecessary payload or identity documents.
25. A suspected breach triggers incident escalation.
26. Requester receives a clear explanation and appropriate supervisory-authority signposting.
27. Rights case access is restricted to authorised assigned staff.
28. Retention expiry is applied to request records and verification material.
29. A decision challenge can be independently reviewed.
30. No live data collection, request intake or backend action occurs while mandatory launch gates remain open.

## 14. Launch gates

**NO-GO until all applicable gates pass:**

1. Confirm controller/joint-controller/processor roles for each actual processing activity.
2. Complete lawful-basis, rights-applicability and exception analysis with qualified Irish/EU privacy counsel.
3. Approve privacy notice and public instructions that identify the real controller/contact route.
4. Approve the data inventory, retention schedule, legal-hold and processor register.
5. Appoint a trained privacy request owner and backup, with independent escalation.
6. Implement a monitored, secure, accessible request channel and identity/authority verification.
7. Implement least-privilege search access and case-scoped audit.
8. Implement correction, restriction, export, public suppression and deletion workflows.
9. Test processor notification, backup/restore and cache propagation.
10. Approve response-period calculations and extension rules; configure reminders only from reviewed rules.
11. Complete synthetic rights tests and independent security/privacy review.
12. Publish the channel only after operational readiness and explicit founder approval.

## 15. Current implementation boundary

This document creates no privacy request portal, email address, form, case table, automated decision, deletion job, export endpoint, upload or notice. It does not choose lawful bases, determine the applicability of a right in a particular case, set statutory deadlines or certify GDPR compliance.

**Current decision: NO-GO for live privacy-rights intake.** Continue static previews and synthetic-only tests until the launch gates are completed and approved.
