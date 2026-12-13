# CICAN CONNECT — Business Continuity and Disaster Recovery Plan

**Version:** 1.0  
**Status:** Continuity and recovery design for operational, security and privacy review. Not a tested recovery capability, backup guarantee, service-level agreement or production-readiness certification.

## 1. Purpose and current boundary

This plan defines how CICAN CONNECT should prepare for service disruption, restore trusted operations, protect data integrity and preserve privacy and audit history. It covers the static GitHub Pages website and any future approved backend, database, storage, identity, email, vendor, build/deployment and administrative systems.

It connects the incident response plan, data lifecycle and retention framework, Supabase installation plan, privacy governance and current free-first hosting architecture.

**Current state:** the website is hosted on GitHub Pages. A Free Supabase development project was previously created, but the live backend is not connected and migrations have not been executed. No managed scheduled backups were confirmed for the Free Supabase project. This plan creates no backups, credentials, infrastructure, recovery jobs or paid services. No SQL is run.

**NO-GO for production data until recovery ownership, tested recovery procedures and a viable backup strategy exist.**

## 2. Continuity objectives and service priorities

Define objectives from actual user and business impact before launch. Do not invent recovery time objectives (RTO), recovery point objectives (RPO), uptime percentages or guaranteed restoration times.

Provisional service priority:

1. **P0 — Safety, security and privacy controls:** ability to suspend unsafe publication, revoke compromised access and protect affected people.
2. **P1 — Core public website:** project identity, service-category information, accurate status and safe empty-state behaviour.
3. **P2 — Provider and moderation operations:** only after secure backend activation; includes private applications, review, evidence and publication control.
4. **P3 — Convenience features:** search enhancements, visual refinements and non-critical integrations.

For each service, an approved continuity register must specify:
- business owner and technical custodian;
- criticality and dependencies;
- maximum tolerable disruption, RTO and RPO with rationale;
- data classification and recovery source;
- backup frequency/retention, if applicable;
- recovery sequence and verification;
- fallback mode and user communication;
- legal, privacy and contractual constraints;
- last successful test and next test trigger.

Until values are approved, they remain unresolved—not assumed.

## 3. Scenarios covered

Plan and test for:
- GitHub account loss, compromise or organisation/repository access failure;
- accidental repository deletion, force push or corrupted release;
- failed GitHub Actions build or Pages deployment;
- DNS/domain, certificate or hosting availability issue if a custom domain is later introduced;
- static site defacement, malicious commit or compromised dependency/action;
- Supabase outage, project suspension, accidental deletion or configuration drift if activated;
- database corruption, destructive migration or unauthorised data change;
- lost administrator device, credential compromise or inaccessible MFA/recovery method;
- storage bucket/object loss, permission exposure or deletion error if file storage is activated;
- vendor/email/identity integration outage;
- backup corruption, incomplete restore or restored stale/deleted records;
- loss of a key staff member or unavailable incident decision-maker;
- financial or plan change that threatens free hosting or access.

## 4. Continuity roles and authority

Proposed roles only; none is appointed by this plan:
- **Continuity owner:** maintains service priorities, dependencies, contact tree and exercises.
- **Incident commander:** coordinates disruption response and declares recovery phase.
- **Technical recovery lead:** restores source, build, hosting, database and integrations.
- **Security lead:** verifies compromise containment, credential rotation and trusted recovery source.
- **Privacy lead:** checks personal-data impact, retention/erasure state and communication duties.
- **Data/system owner:** validates recovered records and business correctness.
- **Communications owner:** publishes accurate service-status updates.
- **Independent verifier:** reviews high-impact restore, migration rollback or data-integrity outcome.

No one should approve and independently verify their own high-impact recovery action. If staffing is too small to separate roles, record the limitation and obtain an external/independent check before sensitive service resumes.

## 5. Dependency and asset register

Maintain a controlled register for:
- GitHub account, repository, branch protection, Pages configuration and Actions workflows;
- source code, documentation, static assets and generated release artifacts;
- deployment permissions, action versions, dependency lockfiles and build environment;
- domain registrar/DNS/certificate, only if later used;
- Supabase project identifier, region, plan, database schema/migrations, API exposure and Auth configuration, if activated;
- storage buckets, object permissions and encryption, if activated;
- email, support, identity, monitoring and other processors/vendors, if approved;
- administrative devices, MFA, recovery methods and access owners;
- backup copies, locations, encryption keys, restore instructions and expiry rules;
- legal/privacy notices, policy versions, retention register and incident records.

Never put passwords, API keys, service-role keys, recovery codes or private personal data in this register, Git repository, CI logs or public issues. Store secrets only in an approved secrets manager with named access and recovery ownership.

## 6. Source control and static website recovery

For the GitHub Pages site:
1. Keep the canonical repository and default branch clearly identified.
2. Require review for high-risk changes and protect deployment workflows from untrusted modifications.
3. Pin or review third-party Actions and dependencies; use least-privilege workflow permissions.
4. Keep release commits, workflow run identifiers and deployment records.
5. Preserve an independently accessible copy of source and essential documentation under an approved, access-controlled arrangement.
6. Verify repository ownership, account recovery and MFA readiness.
7. For a bad deployment, identify the last known-good commit and workflow; review the change before reverting.
8. Re-run static smoke checks and inspect the deployed public pages, metadata, links and not-found behaviour.
9. Confirm no secrets or personal data were introduced into the public artifact.
10. Record the recovery commit, workflow run, verifier and user-facing status.

A successful GitHub Pages deployment proves the artifact was published, not that the application has a functioning backend, that all browsers render correctly or that a disaster-recovery exercise has passed.

## 7. Database recovery readiness — future backend only

Before any real provider/customer data:
- complete independent review and approval of migrations and Supabase-specific security;
- choose a backup/recovery arrangement appropriate to the actual plan and risk;
- document backup method, scope, frequency, retention, location, encryption and access;
- establish who can create, restore and destroy backups;
- verify the backup is complete and restorable, not merely present;
- keep recovery credentials separate and protected;
- define a clean restore environment and network/access restrictions;
- test restore against a disposable environment using synthetic data;
- document data-loss window and recovery time measured during tests;
- verify schema/migration compatibility and application version;
- reconcile deletion/erasure tombstones, restrictions, withdrawn permissions, expired evidence and publication status before reopening access;
- record restore approval, integrity checks and independent verification.

The previously created Free Supabase project had no managed scheduled backups confirmed. Do not assume point-in-time recovery, automatic backup availability or a recoverable export. If the chosen free arrangement cannot meet the approved recovery requirement, do not store live personal data there.

## 8. Backup strategy and protection

For each backup copy, document:
- what is included and excluded;
- backup owner and creation trigger;
- encryption in transit and at rest;
- access roles and MFA;
- storage location and provider/subprocessor;
- retention/rotation and deletion;
- integrity validation and restore test;
- recovery credentials and key management;
- dependency on the original vendor/account;
- treatment of legal holds and deletion requests.

Use the 3-2-1 principle only where it is practical and risk-appropriate: multiple copies, different media or failure domains, and an independently protected copy. It is not a guarantee and must not be used to imply that backups currently exist.

Backups containing personal data remain subject to privacy, security, processor, retention and data-subject-rights controls. Avoid unnecessary duplication. Never keep a backup indefinitely for convenience.

## 9. Restore sequence and integrity gates

A future recovery runbook should use this order, adapting to the incident:
1. Declare the incident and freeze unsafe changes.
2. Confirm incident commander, recovery lead and scope.
3. Contain compromise and preserve relevant evidence.
4. Identify trusted source, last known-good commit/backup and recovery point.
5. Prepare isolated recovery environment with least privilege.
6. Restore code/configuration/database/files in dependency order.
7. Apply reviewed migrations or compatible schema state; never improvise production SQL during an incident.
8. Validate record counts, referential integrity, permissions, RLS, RPC grants and application behaviour.
9. Reapply deletion/restriction tombstones and current permission/consent/evidence status.
10. Verify public directory projection, contact/image permissions, caches and search-facing outputs.
11. Rotate compromised credentials and restore integrations only after verification.
12. Run security, privacy, smoke and business acceptance checks.
13. Obtain independent approval for high-impact systems.
14. Reopen services gradually and monitor for regression.
15. Record outcome, data-loss window, exceptions and follow-up actions.

A database restore must not silently republish withdrawn or removed providers, reinstate revoked contact/image permissions, resurrect erased data into ordinary use or restore expired evidence labels.

## 10. Migration and release failure

Before a schema migration:
- review SQL and its security implications;
- identify backward/forward compatibility;
- confirm a tested recovery path and current backup/export;
- rehearse against disposable PostgreSQL/Supabase-like test environments;
- define stop conditions and expected post-migration checks;
- ensure the migration is idempotent or has a reviewed correction strategy where possible.

If a migration fails:
- stop subsequent migrations;
- preserve logs and database state;
- do not repeatedly rerun unknown partial SQL;
- determine whether the transaction rolled back or partially applied;
- use a reviewed repair/restore plan;
- verify permissions and data integrity before reopening.

The existing PostgreSQL 16 CI workflow uses disposable synthetic databases. It validates migration/test behaviour in that environment, not backup restoration, live Supabase permissions or production rollback capability.

## 11. Account and key-person continuity

Maintain:
- at least two authorised recovery-capable administrators where organisationally appropriate;
- MFA and secure account recovery;
- documented ownership transfer and emergency succession;
- periodic access review and prompt revocation;
- a protected inventory of service accounts and credential rotation responsibilities;
- secure handover for critical tasks and deployment approvals.

Do not share passwords or recovery codes. Do not use a single personal device or mailbox as the only recovery route for critical systems. Test recovery methods without exposing secrets or weakening MFA.

## 12. Communications and fallback mode

During an outage:
- publish only verified status and known impact;
- distinguish website availability from directory/backend availability;
- do not invite users to send sensitive information through unapproved channels;
- provide a safe static fallback where feasible;
- state whether provider discovery, enquiries or submissions are unavailable;
- give a next-update commitment only if a staffed owner can meet it;
- avoid disclosing incident indicators, credentials or exploitable technical details.

For the current static prototype, the safest fallback is a simple static information page with no collection or submission. Do not imply that users can contact providers through CICAN CONNECT when no live enquiry workflow exists.

## 13. Testing and exercises

Test with synthetic data only:
- source repository recovery and rollback to a known-good commit;
- failed build and Pages deployment recovery;
- account/MFA recovery and emergency access;
- database export and full restore into a disposable project;
- schema migration failure and reviewed repair;
- backup integrity and restore verification;
- deletion tombstone and permission-state reconciliation after restore;
- public cache and static artifact correction;
- processor/vendor outage and alternative operating mode;
- key-person absence and communications handover.

Record scenario, expected outcome, actual result, duration, data-loss window, defects, owner and retest. A tabletop discussion is not a technical restore test. A successful CI migration test is not a disaster-recovery exercise.

## 14. Required synthetic tests

1. Every critical service has a named owner and documented dependencies.
2. RTO/RPO values remain unset until approved from impact analysis.
3. GitHub source can be recovered from a protected independent copy.
4. A bad static deployment can be rolled back to a known-good commit.
5. Deployment smoke checks run before republishing.
6. Public artifacts are scanned for secrets and unintended personal data.
7. Repository/account recovery does not require sharing passwords or recovery codes.
8. Loss of one administrator does not permanently lock out the organisation.
9. Supabase backup availability is verified rather than assumed.
10. A backup copy can be restored in an isolated disposable environment.
11. Restore test verifies schema, constraints, permissions and application behaviour.
12. Migration failure stops later changes and triggers a reviewed repair path.
13. Restored data is checked for integrity and completeness.
14. Deletion tombstones are reapplied before restored records become active.
15. Withdrawn contact/image permissions remain withdrawn after restore.
16. Removed/suspended profiles do not reappear in the public directory.
17. Expired evidence labels are not reactivated by restore.
18. Compromised credentials are rotated before service reopening.
19. Vendor outage triggers the approved fallback and communications route.
20. Static fallback collects no personal data.
21. Recovery evidence is retained under approved lifecycle rules.
22. Independent verification is required for high-impact restoration.
23. Recovery test records measured RTO/RPO without converting them into guarantees.
24. No production data is activated until recovery capability is tested and approved.

## 15. Approval and implementation gates

**NO-GO until all applicable gates pass:**

1. Complete business impact and dependency analysis.
2. Assign continuity, technical recovery, security, privacy and communications owners.
3. Approve RTO/RPO and service priorities for each real service.
4. Confirm GitHub ownership, MFA, recovery and independent source-copy strategy.
5. Select and verify a backup arrangement that meets actual data and legal requirements.
6. Document and test database/file backup and restore, if a backend is activated.
7. Approve migration failure, rollback and repair procedures.
8. Implement deletion/permission reconciliation for restored data.
9. Complete account-succession and vendor-continuity plans.
10. Run technical restore tests and tabletop exercises with synthetic data.
11. Obtain independent review and close critical findings.
12. Record explicit founder approval for the specific production scope.

## 16. Current implementation boundary

This plan creates no backup, export, recovery account, monitoring, secondary hosting, paid service, database migration, restoration job or continuity guarantee. It does not claim the existing Free Supabase project has recoverable backups.

**Current decision: NO-GO for production data.** Keep CICAN CONNECT free-first and static until a viable, tested recovery path exists for every system that will hold personal data.
