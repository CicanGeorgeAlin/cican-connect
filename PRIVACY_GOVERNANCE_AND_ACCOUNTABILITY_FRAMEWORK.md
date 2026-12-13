# CICAN CONNECT — Privacy Governance and Accountability Framework

**Version:** 1.0  
**Status:** Governance design for founder, operational, security and Irish/EU privacy review. Not a legal appointment, statutory role designation, or certification.

## 1. Purpose and current boundary

This framework defines how CICAN CONNECT should assign responsibility for personal-data decisions, maintain accountability evidence, separate incompatible duties, approve privacy policy changes, and communicate transparently.

It connects the existing provider privacy framework, data lifecycle and retention framework, data-subject rights workflow, evidence-policy governance, reviewer permissions and complaints/appeals process.

**Current state:** CICAN CONNECT is a static GitHub Pages prototype. No live provider/customer data collection, privacy request channel, production backend, operational reviewer team or formal privacy office is established. This document appoints nobody, grants no access, creates no live policy system and makes no GDPR compliance claim. No SQL is run.

**NO-GO for live personal-data processing** until the applicable governance, legal, security and operational gates are approved and implemented.

## 2. Accountability principles

1. **Responsibility follows actual processing.** Determine the controller, joint-controller and processor roles for each real data flow; do not assume one label covers the entire platform.
2. **One accountable owner per decision.** Every policy, dataset, system, request and incident must have a named accountable role before activation.
3. **Separation of duties.** A person must not unilaterally propose, approve, implement and audit a high-impact change affecting their own access or decision.
4. **Least privilege.** Access is granted by task, scope and duration, reviewed and revoked when no longer needed.
5. **Evidence over assertion.** Maintain versioned records of decisions, reviews, tests, incidents and corrective actions.
6. **Independent challenge.** High-risk decisions, conflicts and appeals receive an independent reviewer where required by the approved policy.
7. **Privacy by default.** Public transparency must never expose private case details, provider evidence or requester identities.
8. **No invented legal roles.** A DPO, representative, controller or processor role is appointed or described only after legal applicability and organisational facts are assessed.
9. **Proportionate governance.** Controls match actual processing risk and complexity; documentation does not substitute for functioning safeguards.
10. **Stop authority.** A designated accountable security/privacy owner must be able to pause unsafe processing or publication pending review.

## 3. Governance roles — proposed, not appointed

| Role | Core accountability | Boundary |
|---|---|---|
| Founder / accountable executive | Approves business purpose, resources, risk acceptance and launch gates | Cannot override legal obligations or independently approve their own conflicted case |
| Privacy lead | Coordinates privacy inventory, notices, rights cases, retention review and privacy risk escalation | Not automatically a statutory DPO; role and independence must be assessed |
| Data/system owner | Maintains accurate data map, access list, retention implementation and system controls | Cannot decide legal exceptions outside delegated authority |
| Security lead | Access security, incident triage, technical safeguards, restore and breach evidence | Does not decide all privacy/legal questions alone |
| Evidence policy owner | Maintains evidence-source rules, templates and policy version history | Cannot self-approve material policy changes |
| Evidence reviewer | Reviews assigned claims within granted scope | Cannot approve own evidence, bypass conflicts or publish profiles |
| Publication reviewer/approver | Makes separate package publication decisions under approved authority | Existing application reviewer/senior moderator roles do not automatically grant this authority |
| Privacy/legal adviser | Provides qualified advice on rights, lawful bases, exceptions, contracts and statutory obligations | Advisory scope and independence must be documented |
| Independent auditor/reviewer | Tests controls and challenges high-impact decisions | Must not audit work they materially designed or operate without safeguards |

The organisation must assess whether a statutory Data Protection Officer is required for its actual activities. If not required, it may still appoint a privacy lead, but must not represent that person as a DPO. If a DPO is required, independence, access to senior management, resources, conflict rules and direct reporting must be implemented and documented.

## 4. Decision-rights matrix

Before a workflow goes live, a controlled matrix must name who proposes, reviews, approves, implements and verifies each action.

| Decision/action | Proposal | Required approval | Implementation | Independent check |
|---|---|---|---|---|
| New purpose or personal-data field | Product/data owner | Founder plus privacy/legal review | System owner | Privacy/security review |
| Lawful basis, notice or rights wording | Privacy lead/adviser | Accountable executive after legal review | Product/system owner | Legal/privacy sign-off |
| Retention period or hold rule | Data owner/privacy lead | Legal/privacy approval and accountable owner | System owner | Test and sample audit |
| New processor/vendor | System owner | Founder plus privacy/security/legal review | Vendor/system owner | Contract and transfer review |
| Staff/reviewer access grant | Manager/data owner | Authorised access administrator | Access administrator | Separate access audit |
| High-risk evidence policy change | Policy owner | Independent policy approver | Policy administrator | Regression and impact review |
| Privacy-rights decision with exception | Privacy case owner | Privacy/legal reviewer | System/data custodian | Quality review |
| Security/privacy incident response | Security lead | Incident commander under approved plan | Security/system owners | Post-incident review |
| Public provider publication | Publication reviewer | Separate publication approver where policy requires | Publication service | Public-output verification |
| Deletion/erasure exception | Privacy case owner | Qualified legal/privacy reviewer | Data custodian | Completion verification |

No matrix row is operational until named role-holders, delegation limits, backup coverage and conflict handling are recorded.

## 5. Conflicts of interest and independence

Declare and assess conflicts before assignment and again when circumstances change. Relevant relationships include:
- ownership, employment, financial interest or close personal/family connection;
- prior involvement in the disputed application, evidence check or decision;
- direct benefit from a policy or publication outcome;
- complaint or appeal involving the reviewer's own conduct;
- access to information beyond the reviewer's authorised scope.

A conflicted person must not access case material beyond what is necessary to declare and manage the conflict, decide the case, or approve an exception. Reassign the case to an unconflicted reviewer. If no independent reviewer is available, pause the decision rather than waive independence.

Founder involvement in a provider profile or disputed matter requires an independent decision-maker. A founder's general executive accountability does not make the founder a suitable reviewer of their own case.

## 6. Policy and control register

Maintain a controlled register for each policy/control with:
- stable policy ID, title, owner and scope;
- version, status (draft, approved, active, superseded, withdrawn);
- effective date and review trigger;
- legal/privacy/security source and approval references;
- affected data classes, systems, roles and user journeys;
- change classification and impact assessment;
- proposer, reviewers, approvers and implementer;
- training/communication requirements;
- linked tests, results, exceptions and remediation;
- prior version and transition treatment.

A policy is not active merely because a Markdown file was committed or a website deployed. Approval, operational implementation, testing and effective date must be separately recorded.

## 7. Change control and policy review

Classify changes before approval:
- **Editorial:** clarifies wording without changing rights, risk, authority or outcomes.
- **Operational:** changes a procedure, owner, system or workflow without altering the underlying legal basis or rights.
- **Material:** changes purposes, data categories, lawful basis, public labels, evidence thresholds, retention, access, rights handling, vendor/transfer arrangements or decision authority.
- **Emergency:** temporary action needed to contain immediate security, privacy, safety or legal risk.

Material changes require documented impact analysis, qualified review where relevant, independent approval, migration/transition plan, regression tests and user-facing notice updates where needed. The proposer cannot solely approve their own material change.

Emergency restrictions may be applied only by a pre-authorised role under a documented incident policy. They must be narrow, time-bounded, audited and promptly reviewed; emergency action is not a route to permanently bypass ordinary approval.

Every policy must have an accountable review trigger. Do not invent a universal review interval: set a risk-based interval and event triggers in the approved register. Triggers include legal change, new purpose, new data category, new vendor, incident, complaint trend, failed test, material architecture change or repeated exception.

## 8. Accountability evidence and records

Maintain evidence proportionate to the processing:
- processing activity/data-flow inventory;
- purpose and lawful-basis decisions;
- privacy notices and terms version history;
- retention schedule and hold register;
- access grants, reviews, revocations and conflict declarations;
- rights-request decisions and action proofs;
- processor contracts, instructions and deletion confirmations;
- security assessments, incident records and remediation;
- DPIA screening and any required DPIA;
- policy change proposals, approvals and impact assessments;
- training and role-competence records;
- synthetic test plans/results and independent review findings;
- public transparency statements and correction history.

Evidence records must themselves have purposes, access controls and retention rules. Do not retain full identity documents, evidence payloads or personal case narratives merely to prove that a control operated. Keep minimal references, outcomes, dates, responsible role and policy version where justified.

## 9. Training and operational readiness

Before access is granted, each role-holder must receive role-specific instruction covering:
- privacy principles and data minimisation;
- permitted systems, purpose and access scope;
- identity verification and safe communication;
- confidentiality and third-party rights;
- evidence handling, source provenance and conflicts;
- incident reporting and preservation;
- rights-request escalation;
- retention, deletion and secure export;
- prohibition on using personal devices, public repositories or unmanaged channels for sensitive records.

Record completion and refresh training when duties, systems or policy materially change. Training does not itself grant system access.

## 10. Monitoring, assurance and corrective action

Use privacy-safe aggregate indicators, such as:
- overdue policy reviews and unresolved approval gaps;
- access grants overdue for review;
- conflict declarations and reassignment outcomes;
- rights requests by type, status and delay category;
- deletion and processor-action failures;
- incidents, near misses and remediation age;
- failed synthetic tests and unresolved security findings;
- staff training completion;
- public corrections, suppressions and stale-cache incidents.

Avoid public or broad internal dashboards that expose provider/customer identities. Define thresholds and escalation routes only after baseline volumes and operational capacity are known. A failed critical control triggers a documented stop/containment assessment, not merely a dashboard warning.

Independent assurance should test design and operation, sample evidence, report limitations and track remediation to closure. A successful CI test or static smoke check is not an independent audit or a legal compliance opinion.

## 11. Public transparency and accountability reporting

A future public methodology page may explain:
- what CICAN CONNECT does and does not check;
- categories of evidence and limitations;
- how provider information is sourced and kept current;
- how corrections, privacy concerns and complaints can be raised;
- how publication can be paused or removed;
- high-level governance and review principles.

Public reporting should use aggregate, non-identifying information and clearly describe the reporting period, denominator, exclusions and limitations. Do not publish case narratives, reviewer identities, private evidence, complainant details or security-sensitive information.

Do not claim “GDPR compliant”, “fully verified”, “independently audited” or similar without a defined scope, valid evidence and qualified review. Distinguish policies written, controls implemented, controls tested and controls independently assured.

## 12. Records, retention and accountability conflicts

Governance records are not exempt from privacy requirements. Map them to the approved retention schedule, restrict access and minimise personal detail. A reviewer access log, conflict declaration or rights-case decision can itself contain personal data.

If a deletion request concerns an accountability record, assess the underlying purpose and any applicable legal obligation or exception. Retain only the minimum justified record; do not preserve full deleted content as audit evidence.

## 13. Required synthetic tests

1. Every active processing purpose has an accountable owner and approved basis.
2. No role is described as statutory DPO without a documented applicability and appointment decision.
3. A DPO, if required, has documented independence, resources and reporting access.
4. Each governance decision has proposer, approver, implementer and verifier fields.
5. A person cannot solely approve their own material policy change.
6. Founder-connected provider cases are assigned to an independent reviewer.
7. Conflict declaration blocks case access/decision beyond the permitted conflict-management scope.
8. No reviewer role automatically inherits publication or evidence-policy authority.
9. Access grants are scoped, time-limited where appropriate, reviewed and revocable.
10. Policy status cannot become active without recorded approval and effective date.
11. Material changes trigger impact analysis and regression testing.
12. Emergency changes are narrow, time-bounded and independently reviewed.
13. Policy supersession preserves historical decision provenance.
14. Accountability records contain no unnecessary evidence payload or identity documents.
15. Processor contracts and deletion routes are verified before data sharing.
16. Staff training is completed before sensitive access is granted.
17. Critical control failure triggers containment/escalation.
18. Public reporting is aggregate and does not expose case identities.
19. Compliance claims require scope-specific evidence and qualified approval.
20. A CI pass cannot be represented as independent audit or production security certification.
21. Governance evidence is covered by the retention schedule.
22. No live processing is activated while required owners, roles, policies or controls remain unapproved.

## 14. Approval and implementation gates

**NO-GO until all applicable gates pass:**

1. Map real processing activities and determine controller/joint-controller/processor roles.
2. Obtain qualified advice on whether a statutory DPO is required.
3. Name accountable executive, privacy lead, security lead, system owners and independent reviewers; confirm competence and availability.
4. Approve a decision-rights matrix and conflict-of-interest procedure.
5. Approve the policy/control register and change-control process.
6. Approve processing inventory, lawful-basis register, notices, retention schedule and processor register.
7. Implement least-privilege access, audit, rights-case and incident workflows.
8. Train all role-holders and verify readiness.
9. Complete synthetic tests, security review and independent assurance appropriate to risk.
10. Publish accurate transparency information and monitored contact routes.
11. Record explicit founder approval for the specific launch scope.

## 15. Current implementation boundary

This framework appoints no one, creates no DPO role, provisions no permissions, starts no audit programme, changes no privacy notice and activates no personal-data processing. It does not certify legal compliance.

**Current decision: NO-GO for live personal-data processing.** Governance must be staffed, legally reviewed, implemented and tested before any live collection or publication.
