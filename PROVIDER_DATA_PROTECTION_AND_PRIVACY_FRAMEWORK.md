# CICAN CONNECT — Provider Data Protection and Privacy Framework

**Version:** 1.0  
**Status:** Design framework for review. Not a privacy notice, legal opinion, DPIA, or authority to collect personal data.

## 1. Purpose and current boundary

This framework defines the privacy and security conditions for any future provider, applicant, reviewer, customer or complainant data handled by CICAN CONNECT. It is designed to sit alongside the provider data model, package-confirmation, evidence, publication and complaints designs.

The current public website and provider previews are static demonstrations. They do not accept provider applications, customer enquiries, evidence uploads or complaints; the previews do not transmit or persist draft data. The Supabase project has not been connected to the application and migrations remain unapplied. This document creates no form, account, database object, upload, analytics event or data collection.

**NO-GO for live personal-data collection** until the launch gates in section 15 are completed and approved.

## 2. Privacy principles

Apply these principles to every proposed data field and processing activity:

1. Purpose limitation: document a specific, legitimate operational purpose before collecting a field.
2. Data minimisation: collect only what is necessary for that purpose; prefer a less identifying alternative.
3. Accuracy: provide a way to correct inaccurate provider-supplied and platform-generated information.
4. Storage limitation: define and approve a justified retention/deletion rule before collection.
5. Integrity and confidentiality: use least privilege, secure transport, protected storage, audit and incident response.
6. Accountability: record the decision owner, policy version, risk assessment and evidence supporting each control.
7. Privacy by design/default: private by default; public disclosure requires a separate field-specific decision and authority.
8. Transparency and fairness: explain purposes, recipients, rights, consequences and limits in clear language before collection.
9. No secondary use by assumption: do not repurpose data for marketing, profiling, AI training, unrelated analytics or sale without a separate assessment and valid basis.

## 3. Data subject and information classes

Classify records by both the person concerned and the sensitivity of the content.

| Class | Examples | Default handling |
|---|---|---|
| Public-approved | Approved business display name, approved service description, approved service area, approved price statement | Publish only from a reviewed, allowlisted package |
| Provider-supplied private | Applicant name, business contact, website, declarations, draft services/areas, correspondence | Restricted to authorised workflow roles; never public by default |
| Identity/authority evidence | Identity match material, representative authority, company identifiers where linked to a person | Highly restricted; prefer source-check result over retaining document copies |
| Credential/evidence material | Permit or registration references, insurance/qualification evidence, source extracts | Restricted; retain the minimum traceable result and source reference |
| Contact and image permissions | Exact phone/email/contact route, permission wording, image rights records | Private, field-specific and package-bound; public only when explicitly approved |
| Customer/complaint data | Enquiry details, report narrative, correspondence, attachments | Not currently collected; future case-specific restricted access |
| Security/audit data | Actor IDs, access events, decision history, security logs | Restricted; minimise personal content and never expose secrets |
| Special-category/criminal-offence data | Any such information if encountered in documents or narratives | Do not solicit; quarantine and escalate for necessity/lawful-basis/legal review |

A company record may still identify a sole trader, director, employee or contact person. Do not assume business-related data is never personal data.

## 4. Provider information: proposed minimum and optional fields

The following is a planning inventory, not a live form specification. Each field must be justified against the actual task and applicable law before activation.

### Potentially necessary for a provider application
- Business or trading name and the display name proposed for public use.
- Applicant's name and their relationship/authority to represent the business, where needed to authenticate the application.
- One private reply route needed to manage the application.
- Selected controlled service IDs, concise service scope/exclusions and proposed service areas.
- Price type and price statement only where the provider chooses to supply it.
- Required declaration/confirmation and the exact notice/terms versions acknowledged.
- Minimal decision and audit metadata needed to operate the review process.

### Conditional or optional
- Business website, where the provider has one and wants it considered.
- Public phone, email or contact form: optional and separately permissioned for the exact value and purpose.
- Public image/logo: optional and separately rights-checked; provider upload is not proof of ownership.
- Evidence document copy: avoid where an official source check or redacted reference is sufficient. If a copy is strictly necessary, a specific secure intake and deletion plan is required first.
- Additional service descriptions, qualifications or context: request only when relevant to the selected service and review gate.

### Do not request by default
- Home address or personal location where a business correspondence route is sufficient.
- Personal mobile number or personal email for public display.
- Full identity-document scans, full bank details, payment-card details, passwords, security answers or account credentials.
- Date of birth, medical information, family details, ethnicity, religion, political opinions, trade-union membership, sexual-life information or unrelated criminal-history information.
- Customer lists, private messages, unrelated invoices or documents about third parties.
- Precise live location or continuous location history.

If an official/legal check unexpectedly exposes sensitive or excessive information, do not copy it into the platform. Record only the minimum relevant outcome, restrict access and obtain privacy/legal advice where required.

## 5. Purpose register and lawful-basis decisions

Before each processing activity is activated, maintain a register containing:
- purpose and user-facing explanation;
- data subjects and categories of personal data;
- exact fields and why each is necessary;
- proposed lawful basis and documented reasoning;
- any special-category or criminal-offence condition, if applicable;
- source of data and whether it is provided directly or obtained elsewhere;
- recipients, processors, transfers and access roles;
- retention trigger, period and deletion/anonymisation method;
- rights handling and contact route;
- security controls and risk assessment;
- owner, approval date and policy/notice version.

Potential purposes to assess separately include application administration, owner authentication, provider declaration management, evidence review, publication permission, complaints/corrections, platform security and customer enquiries. A lawful basis must be selected and justified per purpose. Do not assume consent is the correct basis for every activity, or that contract, legitimate interests or legal obligation automatically applies. No lawful basis is selected by this design.

Do not collect personal data until the purpose register and privacy information have been reviewed by a qualified Irish/EU privacy professional.

## 6. Public, private and internal data flow

Future flow, subject to separate implementation/security approval:

1. Provider supplies only justified application fields through an authenticated, secure channel.
2. Intake validates the fields and records notice/terms versions and required acknowledgements.
3. Private application data is visible only to the provider for their own record and authorised staff with a task-specific role.
4. Evidence checks retain the minimum source/method/result/scope/date information; raw documents are avoided or tightly restricted.
5. An immutable package builder selects only public-eligible fields and records a private source manifest.
6. Provider reviews and confirms the exact package revision/hash, not the underlying private application.
7. Independent reviewers decide against the same package and policy version.
8. A separate publication transaction exposes only the approved allowlist.
9. Corrections, withdrawals, complaints, access requests and retention events are processed through controlled private workflows.

The public projection must never include applicant identity, private email/phone, personal address, raw evidence, redacted references, reviewer notes, complaint narratives, internal risk flags, access tokens, security logs or private source IDs. The exact public schema still requires independent review.

## 7. Access control and operational separation

- Deny access by default; grant named, scoped and time-limited permissions.
- Separate provider ownership, application review, evidence review, publication approval, privacy administration, security administration and database administration.
- Existing application reviewer/senior-moderator roles do not automatically confer evidence, publication or privacy-administration authority.
- Providers may access only their own application and private records through verified ownership checks.
- Reviewers see only cases assigned to them and the minimum evidence required for their task.
- Sensitive identity/evidence attachments, if ever permitted, require a narrower access group than ordinary profile fields.
- Log access to sensitive records and privileged actions without copying sensitive content into logs.
- Review access grants periodically; suspend promptly when role, employment, contract or need ends.
- Shared administrator sessions must not be represented as attributable to an individual human.
- Never put service-role keys, database passwords or other secrets in browser code, GitHub Pages, source control, public issues or chat.

## 8. Provider and customer rights workflows

Before collection, design and test a private route to receive and manage applicable data-protection requests. It must support, as appropriate:
- access to personal data and processing information;
- correction of inaccurate or incomplete information;
- erasure requests;
- restriction or objection requests;
- data portability where applicable;
- withdrawal of consent where consent is the relevant basis;
- complaints to the appropriate supervisory authority.

Verify requester identity proportionately; do not demand excessive identity documents. Record request scope, receipt, verification, decision, response and any lawful reason for limitation/refusal. Preserve a restricted audit of the request without retaining unnecessary copies of identity evidence.

Provider correction and withdrawal of public permission are not identical to erasure of every private record. Assess each request under the applicable law, purpose, legal obligations, claims/defence needs and approved retention schedule. Do not promise absolute deletion where a lawful exception may apply, and do not use exceptions as a blanket reason to retain data.

Customer enquiries and complaints are not live features. If introduced, explain which provider receives the enquiry, what information is shared, whether CICAN CONNECT acts as controller or processor for each operation, and how the customer can exercise rights. Do not silently forward customer data to providers.

## 9. Retention, deletion and backups

No retention periods are set by this framework. A documented schedule must be approved per record class and purpose before collection.

For every class, define:
- start event and retention trigger;
- operational period and justification;
- legal hold conditions and authorised decision-maker;
- deletion/anonymisation procedure and verification;
- treatment of derived copies, exports, email, logs and support tickets;
- backup expiry/rotation and restoration safeguards;
- proof of completion without retaining the deleted content.

Do not keep provider applications indefinitely “just in case”. Do not promise immediate deletion from backups unless the architecture supports it. Backups must be protected to the same standard as production data, have a defined lifecycle, and must not silently restore erased or restricted records into active use. The current Free Supabase project does not include managed scheduled backups; a recovery and backup design is still required before live use.

## 10. Evidence documents, images and third-party data

No upload feature may be enabled until all of the following are independently reviewed and implemented:
- authenticated upload and strict per-case access;
- allowlisted file types and size limits;
- malware scanning/quarantine and safe processing;
- encryption in transit and at rest;
- private object storage with no public bucket or guessable URL;
- access/download audit and short-lived authorised access;
- metadata stripping and redaction where appropriate;
- rights/permission checks for images and identifiable people/property;
- retention, deletion, backup and incident procedures;
- protection against malicious files, path traversal, parser vulnerabilities and data leakage.

Do not request documents containing third-party personal data unless strictly necessary and appropriately assessed. Provider permission does not automatically authorise processing another person's personal data or publishing a photograph of them.

## 11. Processors, vendors and international transfers

Before connecting a hosting, analytics, email, identity, file-storage, AI or support vendor, document:
- vendor legal entity and service purpose;
- controller/processor or other role for each operation;
- data categories, access and subprocessors;
- hosting and support-access locations;
- international transfer mechanism and assessment where required;
- contract/data-processing terms and security commitments;
- retention/deletion, breach notification and audit rights;
- exit/export/deletion plan and cost/lock-in implications.

Do not assume a vendor's region selection alone resolves every international transfer or support-access issue. Do not add analytics, advertising pixels, session replay or third-party fonts/scripts without a separate necessity, privacy and security review. Keep the product free-first, but never trade away required safeguards to avoid a small hosting cost.

## 12. Security, logging and incident response

A future incident plan must assign an accountable lead and backup, define severity and escalation, and cover:
1. detect and record the suspected incident;
2. contain access or exposure without destroying evidence;
3. preserve minimal forensic facts securely;
4. assess affected data, people, systems, recipients and likely consequences;
5. obtain legal/privacy/security advice;
6. determine whether supervisory-authority or individual notification duties apply and meet applicable deadlines;
7. communicate accurately without speculation;
8. remediate, test, document lessons and review controls.

Do not invent a universal notification deadline in product copy. Legal notification thresholds and time limits must be assessed against the actual incident and applicable law. Logs must not contain passwords, tokens, full documents, unnecessary personal data or complete request bodies. Security monitoring must be proportionate, access-controlled and retention-limited.

## 13. Privacy impact and high-risk processing

Screen each new feature or material change for privacy risk. A formal Data Protection Impact Assessment may be required where processing is likely to result in high risk. The screening must consider scale, sensitivity, systematic monitoring, vulnerable people, matching/profiling, location, automated decisions, evidence documents and consequences of disclosure.

No DPIA conclusion is made here. A qualified privacy professional must decide whether a DPIA is required, define its scope and approve mitigations before high-risk processing begins. Do not introduce automated eligibility, evidence or publication decisions that materially affect people without separate legal, fairness and human-review assessment.

## 14. Irish/EU legal review required

This is an engineering and governance design, not a determination of compliance. Before launch, qualified counsel/privacy expertise must assess at least:
- GDPR and applicable Irish Data Protection Act requirements;
- controller, joint-controller and processor roles for each data flow;
- lawful bases, transparency and notices;
- special-category/criminal-offence data restrictions;
- data-subject rights and response procedures;
- retention, legal holds and erasure;
- processor agreements, subprocessors and international transfers;
- cookies, analytics and electronic-communications rules where relevant;
- security and personal-data-breach obligations;
- DPIA requirements and consultation, if applicable;
- consumer, marketplace and sector-specific obligations that affect provider/customer data.

Do not publish “GDPR compliant”, “fully compliant” or equivalent claims based on this document or a passing software test.

## 15. Launch gates — all mandatory

**NO-GO until every applicable gate is evidenced and approved:**

1. Complete a field-by-field data inventory and purpose register.
2. Decide and document controller/processor roles and lawful basis per purpose.
3. Have the privacy notice, provider terms and customer-facing explanations reviewed by qualified Irish/EU counsel/privacy expertise.
4. Approve minimisation, optional/required fields and public/private classification.
5. Approve a retention/deletion schedule, legal-hold process and backup lifecycle.
6. Implement and independently test authentication, least privilege, RLS/grants, secrets management, encryption and audit access.
7. Complete processor/vendor, subprocessor, data-location and transfer assessment.
8. Build and test data-subject request handling.
9. Complete privacy-risk screening and any required DPIA.
10. Implement incident response and test escalation/notification decision-making.
11. Implement secure document/image intake only if necessary and after all section 10 controls pass.
12. Complete independent security review and synthetic access/deletion tests.
13. Confirm operational owners, staff training, monitored contact routes and ongoing review.
14. Obtain explicit founder approval for the specific production activation after all reviews; this does not replace legal/security approval.

## 16. Required synthetic tests before implementation

1. Provider can read only their own application and private profile.
2. Provider cannot read another provider's contact, evidence or audit data.
3. Application reviewers cannot access raw identity documents without a separate grant.
4. Evidence reviewers cannot access unrelated complaint/customer records.
5. Publication roles cannot read private fields beyond package-review necessity.
6. Public projection contains only allowlisted fields.
7. Private email, phone and home address never appear in public HTML, JSON, logs or metadata.
8. Provider contact permission is exact-value, purpose and package-version bound.
9. Permission withdrawal removes the public field and is audited.
10. Missing purpose/lawful-basis approval blocks collection activation.
11. Missing notice version or acknowledgement blocks the relevant intake.
12. Stale notice/terms versions are rejected.
13. Provider correction updates only authorised fields and preserves audit history.
14. Access request returns only the verified subject's data.
15. Erasure request invokes the approved schedule and legal-hold decision, not ad hoc deletion.
16. Expired retention deletes/anonymises eligible records and derived copies.
17. Backup restore does not silently reactivate erased/restricted data.
18. Logs redact tokens, passwords, documents and unnecessary personal data.
19. Uploads are rejected/quarantined until scanning and file policy pass.
20. Public object storage and guessable evidence URLs are denied.
21. Vendor/transfer register is required before a new processor is enabled.
22. Incident workflow records containment and notification assessment without exposing personal data.
23. Special-category/criminal-offence data is not solicited and is escalated if unexpectedly received.
24. No analytics or tracking runs before its separate approval.
25. No customer enquiry is forwarded without a transparent purpose and recipient notice.
26. Privileged access is attributable, reviewed and revocable.
27. A privacy-policy change triggers impact assessment and appropriate notice/version handling.
28. No live collection/publication is possible while a mandatory launch gate is incomplete.

## 17. Current implementation boundary

This framework creates no database schema, privacy notice, consent form, request portal, upload route, analytics, cookie banner, incident channel or automated deletion job. It does not choose lawful bases, retention periods, controller/processor status or certify GDPR compliance. No personal data is collected by this document and no SQL is run in Supabase.

**Current decision: NO-GO for live provider/customer data collection.** Continue with static previews and synthetic tests only until the launch gates are independently reviewed and approved.
