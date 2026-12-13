# CICAN CONNECT — Data Lifecycle and Retention Schedule Framework

**Version:** 1.0  
**Status:** Operational design for legal/privacy review. Not an approved retention schedule, legal hold policy, or authority to collect data.

## 1. Purpose and current boundary

This framework turns the privacy framework's storage-limitation requirement into a record-by-record lifecycle model. It defines what event starts a retention review, what must be considered before deletion, which copies must be covered, and what evidence of deletion may be retained.

It deliberately sets **no numeric retention periods**. Those periods depend on the final purposes, lawful bases, contractual/legal obligations, dispute risks, controller/processor roles, and the actual storage/backup architecture. They must be approved by qualified Irish/EU privacy and legal expertise before collection begins.

Current state remains unchanged: static previews only; no live applications, customer enquiries, uploads, complaint intake, connected Supabase backend or operational deletion jobs. No personal data is collected by this document and no SQL is run.

**NO-GO for live collection until the schedule is completed, approved and technically testable.**

## 2. Lifecycle rules

Every data class must pass these controls:

1. **Create only for an approved purpose.** A field without an owner, purpose, lawful-basis decision and notice wording cannot be collected.
2. **Record the lifecycle event.** Capture the minimum timestamp and status needed to calculate review eligibility; do not infer dates from unrelated activity.
3. **Separate active use from retention.** When a purpose ends, stop ordinary operational access even if a restricted record must temporarily be retained.
4. **Review holds before deletion.** A hold must identify the legal/operational reason, scope, decision-maker, start date and review trigger. A hold is not a blanket indefinite freeze.
5. **Delete or irreversibly anonymise when authorised.** Remove active records, linked copies, derived data, exports and processor copies covered by the approved schedule.
6. **Handle backups honestly.** Apply the approved backup expiry/rotation design; prevent deleted/restricted records from silently returning to active use after restoration.
7. **Keep minimal deletion proof.** Retain only a random record reference, deletion event, timestamp, actor/process, policy version and outcome where justified. Do not retain the deleted content as “proof”.
8. **Audit exceptions.** Every hold, extension, failed deletion, restoration and exception requires a reason, authorised owner and next review.
9. **No activity-based reset by default.** A login, page view or unrelated edit must not silently restart retention.
10. **No indefinite retention by convenience.** “Might be useful later” is not a retention purpose.

## 3. Record-by-record lifecycle matrix

The trigger and deletion action below are design requirements. The retention period and legal basis remain unresolved until formally approved.

| Record class | Lifecycle start / trigger | End-of-purpose or review trigger | Required disposition |
|---|---|---|---|
| Unsubmitted application draft | Draft creation | Abandonment, account closure or draft expiry event under an approved rule | Delete draft and associated temporary data; retain only minimal deletion proof if justified |
| Submitted provider application | Submission timestamp | Withdrawal, final decline, supersession, provider relationship ending, or application purpose ending | Restrict ordinary access; assess appeal/legal hold; delete or anonymise application fields when permitted |
| Applicant identity/authority details | First necessary collection | Authority check completed, application closed, or dispute/obligation ends | Prefer retaining check outcome over source documents; delete excessive copies as soon as safely permitted |
| Private reply contact | Collection for application/review | Case closure, contact replacement, withdrawal or purpose ending | Remove from active contact use; delete or anonymise after approved follow-up/hold window |
| Business profile source fields | Creation or provider edit | Superseded, provider withdrawal, removal or relationship ending | Keep private only while needed for active review, correction, appeal or justified recordkeeping; remove public projection separately |
| Service and area declarations | Provider declaration/version timestamp | Withdrawn, superseded, rejected, or profile relationship ending | Stop publication/use immediately when no longer authorised; retain limited history only for an approved purpose |
| Price declarations | Provider confirmation/version timestamp | Provider changes price, confirmation becomes stale, service withdrawn or profile removed | Remove stale public price promptly; preserve a minimised historical record only where justified |
| Evidence metadata and source-check result | Receipt or independent check timestamp | Claim expires, is withdrawn/rejected, service ends, or recheck purpose ends | Retain minimum result/provenance only for approved dispute/accountability period; suppress public label when no longer current |
| Raw evidence document/image | Secure receipt, if upload is ever approved | Check completed, claim closed, permission withdrawn, expiry or dispute resolved | Delete promptly under a specific evidence schedule; never retain merely because metadata remains |
| Public contact permission | Permission event for exact value/package | Permission withdrawal, value change, purpose change or package supersession | Remove field from public output promptly; retain only minimal permission/withdrawal proof for approved period |
| Image rights/permission record | Rights review and package confirmation | Permission expiry/withdrawal, image removal, rights challenge or package supersession | Suppress image; retain minimal rights/decision history only as justified; delete original/derivatives per approved asset schedule |
| Immutable provider package snapshot | Package revision creation | Superseded, withdrawn, rejected, profile removal or publication purpose ending | Preserve only while needed for exact confirmation, decision, appeal or justified audit; then delete/anonymise under approved schedule |
| Provider confirmation and publication decisions | Exact package confirmation/decision timestamp | Package superseded, appeal concluded, publication ends or recordkeeping purpose ends | Keep minimal decision/hash/actor/policy provenance for approved period; never preserve private payload unnecessarily |
| Public directory projection/cache | Publication timestamp | Pause, suspension, removal, permission withdrawal or material invalidation | Remove/suppress from live pages, search indexes, caches and feeds under a tested propagation procedure |
| Complaint/correction/appeal case | Case receipt/open timestamp | Case closed, appeal concluded, safety/legal purpose ends | Restrict after closure; delete or anonymise narrative/attachments when approved; preserve only justified case outcome/audit |
| Customer enquiry and response | Enquiry receipt, if future feature approved | Enquiry closed, service follow-up ends, dispute/claim hold ends | Delete message content and contact details under a purpose-specific schedule; retain aggregate non-identifying metrics only if justified |
| Reviewer assignment/conflict/access record | Grant, declaration or access event | Role revoked/expired, case closed or access purpose ends | Remove operational access; retain minimal audit history for an approved accountability period |
| Security/access logs | Log event timestamp | Security purpose ends or log review/incident window closes | Delete/aggregate under a separately approved security-log schedule; never log secrets or full evidence content |
| Data-subject request record | Request receipt | Request completed and any challenge/obligation ends | Retain minimal proof of handling and decision only as justified; delete excess identity-verification material |
| Deletion/erasure audit record | Approved deletion action | Audit/accountability purpose ends | Keep minimal non-content proof only for approved period; no copy of deleted payload |
| Temporary exports/support copies | Export or copy creation | Task completion, expiry or support case closure | Delete from endpoint, shared folders, email and support tools; verify processor/recipient deletion where required |
| Backups and disaster-recovery copies | Backup creation | Backup rotation/expiry or approved destruction event | Expire under documented lifecycle; isolate restores and reapply deletion/erasure tombstones before normal access |

This matrix does not authorise retention of any record. It is a checklist for the schedule owner to complete and approve.

## 4. Retention schedule register — mandatory fields

Create one controlled row per data class and purpose, with at least:

- stable record-class ID and human-readable name;
- data subjects and fields included;
- purpose ID and user-facing explanation;
- lawful basis and any special condition, with approval reference;
- source and collection method;
- record owner and operational custodian;
- sensitivity/access class and authorised roles;
- start event and exact timestamp field/source;
- end-of-purpose trigger;
- approved retention duration or event-based rule, with legal/privacy rationale;
- review cadence and accountable reviewer;
- legal-hold criteria, approver, scope and review date;
- disposition: deletion, irreversible anonymisation, aggregation or justified archive;
- linked/derived copies, exports, processors and storage locations;
- backup rotation and restoration treatment;
- deletion method and verification method;
- minimal deletion-proof fields;
- notice/policy version and approval date;
- exception process, owner and next review date.

A register row is not approved if any mandatory field is blank, marked “TBD”, or supported only by an informal assumption.

## 5. Holds, disputes and exceptions

A legal or operational hold must be exceptional and narrowly scoped.

The hold record must state:
- record classes and exact record references covered;
- purpose and reason, including the legal advice or obligation relied upon where appropriate;
- authorised decision-maker and date;
- access restrictions during the hold;
- start date, review date and event that ends the hold;
- whether only a subset can be retained while the remainder is deleted;
- secure release and deletion action when the hold ends.

Rules:
- A complaint does not automatically justify retaining every provider/customer record.
- A provider appeal does not justify retaining unrelated identity or customer data.
- A litigation or regulatory hold must be assessed by qualified counsel; do not invent one.
- Holds must be reviewed and released when no longer necessary.
- No staff member may create an indefinite hold for convenience.
- A deletion request must be assessed against each purpose and applicable exception, not rejected wholesale because one record is held.

## 6. Deletion and anonymisation execution model

A future deletion service should operate from an approved, versioned schedule and produce a controlled deletion manifest.

### Required sequence
1. Identify eligible records using explicit purpose-ending/retention events.
2. Exclude only records covered by a current, authorised, narrowly scoped hold.
3. Re-check current ownership, dependencies and legal/privacy approval.
4. Remove public projection, caches, feeds and search-facing copies where publication is no longer authorised.
5. Delete or irreversibly anonymise source records and linked child records in dependency-safe order.
6. Delete raw files and derivatives, temporary exports and processor copies as applicable.
7. Record completion/failure per storage location without copying deleted content.
8. Retry or escalate failures; do not mark a partially completed deletion as complete.
9. Update the deletion manifest and schedule audit record.
10. Ensure backups expire according to policy and restoration controls prevent reactivation.

Anonymisation must be assessed for re-identification risk. Removing a name while retaining a unique business/contact combination may not anonymise the record. Pseudonymised data remains personal data where re-identification remains possible.

## 7. Public removal and cache propagation

Public visibility has its own lifecycle and must not wait for private-record deletion.

For pause, removal, expired evidence, withdrawn contact permission or image-rights challenge:
- suppress the affected public field/service/profile at the authoritative source;
- invalidate static/API caches and generated search indexes;
- remove public image derivatives and feeds where applicable;
- ensure CDN/browser cache headers and purge procedures are tested;
- avoid returning stale data from fallback endpoints;
- record the action and verify the public result independently.

A public removal does not automatically require immediate deletion of every restricted private decision record. Conversely, a private retention hold does not authorise continued public display.

## 8. Backups, restores and disaster recovery

Before live data:
- document each backup type, location, encryption, access role and retention/rotation rule;
- define who can create, restore and destroy backups;
- test recovery without broadening access;
- maintain a deletion/erasure tombstone or equivalent control for records removed after a backup was created;
- after restore, reconcile tombstones and current permission/status before the restored system is exposed;
- prevent restored removed profiles, withdrawn contact permissions or expired evidence labels from becoming public;
- record restore event, approver, scope, time and post-restore checks.

The current Free Supabase project has no managed scheduled backups confirmed in the project notes. This design does not add backups or claim recovery capability. A viable recovery strategy is a precondition to production activation.

## 9. Processors, email, exports and endpoint copies

The retention register must include data outside the primary database:
- transactional email and support inboxes;
- file/object storage and image processing;
- analytics or monitoring vendors, if separately approved;
- staff downloads, local devices and shared folders;
- GitHub issues, pull requests and CI logs (personal data must not be placed there);
- vendor backups and subprocessors;
- customer/provider exports and printed copies.

Every processor/recipient needs a documented deletion instruction, confirmation route where appropriate, and escalation for failed deletion. Staff procedures must prohibit downloading sensitive evidence to unmanaged devices. Email is not a substitute for a designed case-management store.

## 10. User rights and deletion requests

A future request workflow must:
1. verify identity proportionately;
2. locate data by reliable subject/account references without excessive collection;
3. map records to purposes and retention-register rows;
4. identify applicable rights and any lawful limitation/hold;
5. separate public suppression from private erasure;
6. execute correction, restriction, export, deletion or anonymisation as approved;
7. coordinate processors and backups;
8. send a clear response through an approved channel;
9. retain only minimal handling proof and the decision rationale;
10. allow review/escalation where the requester disputes the outcome.

Do not promise that every item can always be erased immediately. Do not use a single held record to retain all unrelated data.

## 11. Monitoring and accountability

Future operational reporting should measure:
- records past their review trigger;
- deletion jobs due, completed, failed and retried;
- holds currently active and overdue for review;
- public removals and cache-propagation failures;
- processor deletion confirmations outstanding;
- backup age and restore-test outcomes;
- access to restricted records;
- requests received and completed;
- exceptions by reason and approving role.

Use aggregate counts wherever possible. Do not expose provider/customer identities in dashboards or operational reports unless necessary and authorised.

A named owner must review the register and controls periodically and after material changes to purposes, systems, vendors, law, incidents or data categories.

## 12. Required synthetic tests

1. Unsubmitted draft reaches its approved event trigger and becomes eligible for deletion.
2. Unrelated login/activity does not reset retention.
3. Submitted, declined and withdrawn applications follow distinct approved rules.
4. Identity evidence copy is removed while a minimal check outcome may remain if approved.
5. Raw evidence file and all derivatives are removed after the applicable trigger.
6. Expired/withdrawn evidence label is suppressed before private record deletion.
7. Public contact permission withdrawal removes the field promptly.
8. Image permission withdrawal removes public image derivatives and feeds.
9. Material package supersession prevents old confirmation from authorising the new package.
10. A hold blocks only the specified records and does not freeze unrelated data.
11. Expired hold is reviewed and released.
12. Deletion failure is visible and cannot be marked successful.
13. Child records, exports, emails and processor copies are included in deletion scope.
14. Backup expiry follows the approved rotation rule.
15. Restored backups reapply deletion tombstones before public access.
16. Restored public profiles do not reappear after removal.
17. Public caches and search-facing copies are invalidated.
18. Pseudonymised but re-identifiable data is not incorrectly marked anonymous.
19. Deletion proof contains no deleted payload or unnecessary personal data.
20. Access request returns only the verified subject's records.
21. Erasure request assesses each purpose and hold independently.
22. Processor deletion failure triggers escalation.
23. Retention schedule version change records impact and approval.
24. No collection activation is possible while any mandatory schedule row remains unapproved.

## 13. Approval and implementation gates

**NO-GO until all applicable gates pass:**

1. Map every actual database field, file, log, export and vendor copy to a record class and purpose.
2. Complete the schedule register with legal/privacy-approved periods or event-based rules.
3. Approve lawful basis, notice wording and controller/processor responsibilities per purpose.
4. Approve hold criteria, scope, authority and review process.
5. Document actual backup, recovery, rotation and restore architecture.
6. Implement dependency-aware deletion, public suppression and cache invalidation.
7. Implement processor deletion and endpoint-copy procedures.
8. Implement rights-request workflow and minimal proof records.
9. Test deletion, failure, retry, hold release and backup restoration in synthetic environments.
10. Independently review access control, audit immutability and deletion coverage.
11. Assign operational owners and monitor overdue actions.
12. Obtain explicit founder approval for the specific production activation after legal/privacy/security approval.

## 14. Decisions deliberately left open

This framework does not decide:
- numeric retention periods or universal expiry rules;
- lawful basis or legal hold grounds;
- controller, joint-controller or processor status;
- whether any particular record must be retained for tax, contract, legal claim or regulatory reasons;
- backup product, frequency, region, rotation or recovery objective;
- whether a data class should be deleted or anonymised in a particular legal scenario;
- operational response targets.

These decisions require the actual system design, documented purposes and qualified Irish/EU legal/privacy review.

## 15. Current implementation boundary

No retention schedule values are activated. No deletion job, tombstone table, backup, erasure portal, cache purge, form or data collection is created by this document. It does not certify GDPR compliance or authorise Supabase SQL.

**Current decision: NO-GO for live provider/customer data.** Continue static previews and synthetic-only testing until the register, legal decisions, recovery design and deletion controls are approved and independently verified.
