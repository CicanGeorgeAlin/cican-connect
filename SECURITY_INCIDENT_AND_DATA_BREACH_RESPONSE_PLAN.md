# CICAN CONNECT — Security Incident and Personal Data Breach Response Plan

**Version:** 1.0  
**Status:** Incident-response design for security, privacy and Irish/EU legal review. Not an active response service, breach notification decision or compliance certification.

## 1. Purpose and current boundary

This plan defines how CICAN CONNECT should detect, report, triage, contain, investigate, recover from and learn from a suspected security incident or personal data breach. It covers provider/customer data, private evidence, accounts, credentials, reviewer access, public directory output, processors, exports and backups if those systems are ever activated.

It connects the provider privacy framework, data lifecycle and retention framework, data-subject rights workflow, complaints process and privacy governance framework.

**Current state:** CICAN CONNECT remains a static GitHub Pages prototype. No live provider/customer data collection, connected Supabase backend, evidence upload service, operational reviewer workbench or incident-response team is established. This document creates no alerting, monitoring, reporting inbox, incident form or live response mechanism. No SQL is run.

**NO-GO for live personal-data processing** until the incident plan is staffed, tested, legally reviewed and supported by real operational contact routes.

## 2. What counts as an incident

Treat an event as a potential incident when confidentiality, integrity, availability, authenticity or authorised use may have been affected.

Examples include:
- suspected unauthorised access to an account, database, repository, storage bucket or support channel;
- private provider/customer information exposed publicly or sent to the wrong recipient;
- lost/stolen device or export containing restricted information;
- leaked password, API key, service-role key, session token or signing secret;
- malware, ransomware, destructive activity or unexplained system changes;
- evidence file or image accessed, altered, copied or disclosed without authority;
- public profile/contact/evidence label published incorrectly or retained after withdrawal;
- backup restore reintroducing removed, restricted or stale information;
- processor/vendor incident affecting CICAN CONNECT data;
- audit logs disabled, altered or unexpectedly missing;
- denial of service or outage that affects security or the ability to protect data.

A security incident may occur without a personal data breach. A personal data breach may occur through accidental loss, alteration, destruction, unauthorised disclosure or access. Do not decide that an event is harmless solely because no malicious actor is known.

## 3. Response principles

1. **Report quickly through the approved internal route.** Staff must not investigate privately before reporting.
2. **Protect people first.** Prioritise risks of identity theft, fraud, harassment, physical safety, discrimination or other harm.
3. **Contain narrowly.** Disable affected credentials, sessions, endpoints or public fields without destroying evidence or disrupting unrelated services unnecessarily.
4. **Preserve trustworthy evidence.** Record times, system identifiers and actions; protect logs and forensic copies from alteration.
5. **Minimise access.** Incident details are restricted to the response team and advisers who need them.
6. **Separate facts from hypotheses.** Maintain a timeline with confidence, source and unresolved questions.
7. **Assess privacy impact independently.** Not every security incident is a personal data breach; not every breach has the same risk.
8. **Escalate legal decisions.** Notification duties, affected-person communications, law-enforcement contact and regulator engagement require qualified review.
9. **Recover safely.** Do not restore a system until the compromise is understood sufficiently and safeguards are verified.
10. **Learn and correct.** Track root causes, control failures and remediation to closure without blaming reporters for good-faith escalation.

## 4. Severity and triage

Use provisional internal priority labels, not statutory categories:

- **P0 — Critical:** ongoing compromise, exposed credentials with privileged access, confirmed broad disclosure, destructive activity, or credible immediate risk to people.
- **P1 — High:** suspected access to restricted personal data, exposed evidence, compromised reviewer/admin account, or processor incident with material uncertainty.
- **P2 — Moderate:** limited suspected disclosure, integrity issue, isolated lost device/export or misdirected message with containment still required.
- **P3 — Low / near miss:** blocked attempt or policy/control weakness with no evidence of access or impact, but requiring recording and review.

Priority may change as facts emerge. A near miss must not be recorded as a confirmed breach; a lack of proof must not be treated as proof that no breach occurred.

Initial triage records:
- reporter and safe contact route;
- date/time detected and reported, including time zone;
- affected system, asset, account and environment;
- event description and how it was detected;
- data categories and people potentially affected, if known;
- current containment and any ongoing exposure;
- evidence locations and preservation status;
- provisional severity, confidence and unknowns;
- response owner and next review trigger.

Do not collect unnecessary copies of exposed personal data into the incident record.

## 5. Reporting and escalation route

A future operating model must publish one monitored internal incident-reporting route for staff/contractors and a separate public security/privacy contact route only when staffed.

Until those routes exist, do not claim that CICAN CONNECT offers 24/7 incident response or a monitored security inbox. Do not put credentials, tokens, private evidence or full personal-data samples into public GitHub issues, pull requests, social media or ordinary chat.

Any person who suspects an incident should:
1. stop unnecessary access or sharing;
2. preserve the message, alert or system reference without forwarding sensitive content broadly;
3. report through the approved route;
4. state what they know and what they do not know;
5. follow the incident lead's containment instructions.

The incident lead must acknowledge, assign an owner and escalate P0/P1 immediately under the approved on-call plan. Response times and coverage must be defined from actual staffing and legal requirements, not invented in this design.

## 6. Roles and decision authority

Proposed roles only; none is appointed by this document.

- **Incident commander:** coordinates response, severity, decisions, timeline and status.
- **Security lead:** directs technical containment, investigation, evidence preservation and recovery.
- **Privacy lead:** assesses personal-data impact, affected people, rights and notification analysis.
- **Legal/privacy adviser:** advises on statutory duties, privilege, regulator engagement, contracts and law enforcement.
- **System/data owner:** supplies system knowledge, access and recovery evidence.
- **Communications owner:** approves accurate internal, provider, customer and public communications.
- **Independent reviewer:** challenges high-impact decisions and verifies closure where appropriate.
- **Founder/accountable executive:** provides resources and approves business-level decisions, without overriding legal duties or altering evidence.

One person may hold more than one role in a small organisation only after conflict, capacity and independent-review risks are assessed. The person responsible for a suspected control failure should not be the sole investigator or closure approver.

## 7. Immediate containment

Choose the smallest effective containment action and record who authorised it, when and why.

Possible actions, only where the relevant system exists:
- revoke or rotate compromised credentials and tokens;
- invalidate active sessions and refresh tokens;
- suspend a compromised account or reviewer role;
- temporarily disable an affected endpoint, integration or upload path;
- restrict a private storage object or remove public access;
- pause affected public profile, contact field, image or evidence label;
- block a malicious request pattern or isolate an affected host;
- suspend a vendor integration pending confirmation;
- preserve relevant logs and snapshots before destructive remediation where safe;
- notify the system owner and incident commander.

Do not paste secrets into the incident ticket or chat. Do not rotate or delete evidence blindly if doing so could destroy forensic context; use a documented sequence with the security lead. If an exposed credential is actively exploitable, immediate revocation may take priority while preserving available metadata.

## 8. Evidence preservation and investigation

Maintain a controlled evidence register. For each item record:
- unique evidence reference;
- source system and exact location;
- collector and authority;
- acquisition date/time and time zone;
- method/tool and relevant version;
- integrity hash where technically appropriate;
- original/copy status and storage access restrictions;
- chain-of-custody transfers;
- retention/hold reference and review trigger.

Preserve relevant authentication, access, database, application, hosting, vendor and deployment logs. Record clock/time-zone uncertainty. Prefer read-only exports and verified copies. Avoid modifying the affected system during evidence capture unless containment requires it.

Investigation should establish:
1. event sequence and initial access vector, if known;
2. systems, accounts, records and data categories involved;
3. whether access, disclosure, alteration, loss or destruction occurred;
4. whether the activity was authorised;
5. time window and persistence;
6. affected individuals and likely consequences;
7. safeguards that operated or failed;
8. current exposure and residual risk;
9. evidence gaps and confidence level.

Do not attribute an incident to a person or vendor without adequate evidence. Do not expose private evidence in broad status updates.

## 9. Personal data breach assessment

The privacy lead and qualified adviser must determine whether the event is a personal data breach and assess risk to the rights and freedoms of individuals.

Assessment should consider:
- nature, sensitivity and volume of personal data;
- identifiability and number of affected people;
- confidentiality, integrity and availability impact;
- ease of misuse and likely recipient;
- possible identity theft, fraud, financial loss, discrimination, reputational damage, loss of confidentiality or physical harm;
- whether data was encrypted or otherwise unintelligible to unauthorised persons, and whether keys were also compromised;
- containment, recovery and other mitigating measures;
- whether impact may continue or recur.

Record the decision, facts, assumptions, uncertainty, adviser input and reassessment trigger. A decision that notification is not required must still have a reasoned record.

## 10. Notification and communication assessment

Do not invent or promise statutory deadlines. Qualified Irish/EU privacy counsel must assess the applicable legal requirements, trigger point, recipient, content and timing for the actual controller/processor role and event.

The assessment must separately consider:
- supervisory-authority notification, including whether the Irish Data Protection Commission is the relevant authority;
- communication to affected individuals where legally required;
- controller notification where CICAN CONNECT acts as processor;
- contractual notice to customers/providers and other recipients;
- law-enforcement or other authority engagement where appropriate;
- public statements where necessary to prevent harm or correct misinformation.

A processor must follow the approved contract and notify the relevant controller without undue delay under the applicable instructions and legal requirements. Do not assume CICAN CONNECT is controller for every data flow.

Communications must be factual, accessible and consistent. Explain what happened, what information may be affected, what CICAN CONNECT has done, what people can do and where to obtain updates. Do not speculate, minimise, blame, disclose other people's data or claim containment is complete before verification.

## 11. Recovery and safe restoration

Before restoring normal operations:
1. identify and close or mitigate the initial access path;
2. rebuild or clean affected systems from trusted sources where appropriate;
3. rotate credentials and verify least privilege;
4. patch and harden affected components;
5. review account, role and integration changes;
6. restore data only from a verified clean source;
7. reapply deletion/restriction tombstones and current permissions;
8. verify public profiles, contact fields, images and evidence labels have not reappeared incorrectly;
9. test logging, alerting, backups and recovery controls;
10. obtain system-owner and security-lead approval, with independent review for high-severity events.

Do not reconnect a compromised integration or restore a backup merely because the service starts. Validate integrity, permissions, data lifecycle state and public output.

## 12. Vendor and processor incidents

Maintain an approved processor/vendor contact and escalation register before any data is shared. Contracts and operating procedures should define:
- incident reporting route and required cooperation;
- relevant data, systems and subprocessors;
- preservation and access to evidence;
- containment and remediation responsibilities;
- controller instructions and notification support;
- affected-person communications;
- return/deletion and post-incident verification.

On a vendor incident, identify the affected processing and data, request verified facts through an authenticated channel, preserve CICAN's own records, assess controller instructions and monitor remediation. Do not rely solely on a vendor's statement that an incident is resolved.

## 13. Incident closure and lessons learned

An incident may close only when:
- containment is verified;
- investigation scope and unresolved uncertainties are recorded;
- personal-data breach and notification assessments are approved;
- required communications have been completed or tracked;
- systems are safely restored or intentionally remain suspended;
- affected credentials/access paths are remediated;
- evidence is secured under an approved retention/hold rule;
- corrective actions have owners, due dates and verification criteria;
- an independent review is completed where required.

Conduct a proportionate post-incident review covering detection, response, decision quality, communication, control gaps and recurrence prevention. Record near misses and lessons learned. Do not close unresolved critical actions by changing their status without evidence.

## 14. Incident records and privacy

Incident records may contain sensitive personal, security and legal information. Apply:
- case-scoped access and role separation;
- encrypted storage and secure communications;
- minimised identifiers and redaction;
- no secrets in logs or tickets;
- controlled evidence copies and integrity checks;
- retention and legal-hold rules from the approved lifecycle schedule;
- secure deletion of temporary exports and duplicate material;
- access audit and independent review.

Do not put incident narratives, credentials, customer/provider data or forensic files in public repositories, static website assets, analytics, screenshots or ordinary CI artifacts.

## 15. Required synthetic tests

1. Staff can report a suspected incident without first proving a breach.
2. P0/P1 events trigger the approved escalation route.
3. A security incident is not automatically classified as a personal data breach.
4. A suspected breach is not dismissed solely because malicious intent is unknown.
5. Severity changes are recorded with reasons and timestamps.
6. Reporter is protected from unnecessary exposure or retaliation.
7. Compromised credentials can be revoked without disclosing secrets in tickets.
8. Containment actions record authority, time, scope and outcome.
9. Evidence copies preserve source, hash, collector and chain-of-custody where appropriate.
10. Logs are preserved without broad unnecessary access.
11. Investigation separates facts, hypotheses and unknowns.
12. Personal-data impact assessment considers confidentiality, integrity and availability.
13. Notification decision is documented even where notification is not required.
14. Legal deadline and recipient are determined from approved advice, not a hard-coded invented value.
15. Processor incident triggers controller escalation under the approved agreement.
16. Affected-person communication is accurate and avoids third-party disclosure.
17. Recovery does not restore deleted or restricted records to active/public use.
18. Compromised integrations remain disabled until verified safe.
19. Incident evidence follows retention and hold controls.
20. A person implicated in the suspected failure is not sole investigator/closure approver.
21. Critical remediation cannot be marked complete without verification evidence.
22. Public status updates do not reveal sensitive security details.
23. Near misses are recorded without mislabelling them as confirmed breaches.
24. No live incident intake, monitoring or notification claim exists before staffing and launch approval.

## 16. Approval and implementation gates

**NO-GO until all applicable gates pass:**

1. Confirm real processing activities, controller/processor roles and applicable legal obligations.
2. Appoint and train incident commander, security lead, privacy lead, system owners and backups.
3. Establish monitored internal and public reporting routes with tested access and escalation.
4. Approve severity, on-call coverage, containment authority and decision records.
5. Inventory systems, credentials, data flows, processors, logs and backup locations.
6. Implement secure evidence preservation, time synchronisation and access audit.
7. Approve breach-risk and notification decision procedures with qualified Irish/EU counsel.
8. Implement secure communications and affected-person response templates.
9. Test credential revocation, isolation, recovery, backup restore and deletion-tombstone controls.
10. Run tabletop exercises and technical simulations using synthetic data only.
11. Complete independent security/privacy review and remediate critical findings.
12. Record explicit founder approval for the specific operational scope.

## 17. Current implementation boundary

This plan creates no live alerting, monitoring, incident form, mailbox, on-call rota, security tooling or notification service. It does not determine whether a specific event is a breach or whether a notification is legally required. It does not set statutory deadlines or certify compliance.

**Current decision: NO-GO for live incident-response claims or personal-data processing.** Establish the real response capability before collecting personal data.
