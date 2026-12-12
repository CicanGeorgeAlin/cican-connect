# CICAN CONNECT — Evidence Policy Governance and Change Control

**Version:** 1.0  
**Status:** Governance design only. No policy-management system, approval workflow, change notification service or live evidence-review operation is implemented. No SQL is run in Supabase.

## 1. Purpose and source hierarchy

This document defines how CICAN CONNECT should propose, review, approve, version, publish and retire evidence-policy changes.

The governing source documents remain:
1. `PROVIDER_EVIDENCE_MATRIX.md` — service-specific legal gates, evidence levels, proportionate checks and public wording.
2. `PROVIDER_EVIDENCE_PERMISSION_DECISION_RULES.md` — freshness, public labels, contact/image permissions and separate publication authority.
3. `PROVIDER_EVIDENCE_DECISION_CATALOGUE.md` — structured decision codes and label templates.
4. `PROVIDER_EVIDENCE_REVIEW_WORKFLOW_DESIGN.md` — evidence case lifecycle and review procedure.
5. `EVIDENCE_REVIEWER_PERMISSION_WORKBENCH_DESIGN.md` — proposed reviewer capabilities and access boundaries.
6. Publication policy and package designs — exact provider consent and independent publication decision.

If documents conflict, do not silently choose the most permissive interpretation. Suspend the affected claim/label, record the conflict, and route it to the designated policy owner for resolution. A legal-gate uncertainty requires specialist review; this governance design does not itself settle legal questions.

## 2. Policy objects and version boundaries

Version each object independently:
- evidence matrix and service-specific rule;
- official source and permitted checking method;
- evidence freshness/recheck rule;
- decision-code catalogue;
- public label template and explanation;
- reviewer capability/scope policy;
- conflict and second-review trigger policy;
- retention and evidence-handling policy;
- publication policy and public package schema.

Each approved version must have:
- immutable version identifier;
- effective-from date/time and, where relevant, retirement date;
- owner and approving authority;
- concise change summary and reason;
- affected service IDs, claim types, labels and workflow stages;
- source/legal review references where applicable;
- compatibility/migration note;
- test evidence and decision record;
- prior version identifier and supersession relationship.

Do not edit an approved version in place. Create a new version. Drafts must be visibly marked as drafts and must never be used by a live reviewer workflow.

## 3. Roles and separation of duties

Proposed governance responsibilities (not existing permissions):

| Role | Responsibility | Must not do |
|---|---|---|
| Policy proposer | Raise a documented change request and supporting evidence | Approve own proposal or activate it |
| Evidence policy owner | Maintain matrix consistency and coordinate review | Override specialist legal conclusions |
| Service specialist/legal reviewer | Assess service-specific legal gate, source and wording where qualified | Grant themselves system permissions |
| Security/privacy reviewer | Assess access, data minimisation, retention and technical implications | Approve a legal claim outside competence |
| Test/release reviewer | Confirm required tests and migration compatibility | Approve a change they authored without independent review |
| Policy approver | Approve material policy version after required reviews | Approve own proposal or bypass missing sign-offs |
| Release operator | Activate the approved version and record deployment | Rewrite the approved content during release |

A person may hold more than one operational responsibility only where the risk policy permits it; for material legal, security, permission or publication changes, independent approval is mandatory. The same person must not propose and solely approve a change. The founder remains accountable for project direction, but founder status does not replace specialist legal review or independent security review.

No role described here is currently provisioned by this document.

## 4. Change classification

### Class A — Editorial clarification
Typos, formatting or wording changes that do not alter a requirement, evidence meaning, label strength, source, permission or reviewer action.

- Record a diff and confirm no semantic change.
- One independent editorial check.
- No historical decision is re-opened unless the clarification reveals an ambiguity that affected prior outcomes.

### Class B — Operational procedure change
Changes to reviewer instructions, source access method, evidence capture fields, queue handling or recheck operations without changing the underlying legal gate.

- Evidence policy owner review.
- Security/privacy review if data or access changes.
- Synthetic regression tests for affected workflow paths.
- Effective date and reviewer notice before activation.

### Class C — Evidence meaning or public wording change
Changes to E0–E5 interpretation, claim scope, source authority, freshness rule, decision code, label template, explanation or permission conditions.

- Evidence policy owner plus independent service specialist/legal review where the claim is regulated or legally material.
- Privacy/security review where data or exposure changes.
- Full impact analysis of existing claims and provider-confirmed packages.
- Versioned templates and tests for old/new versions.
- No activation until affected claims and public content are safely migrated or suppressed.

### Class D — Legal gate, access control or publication change
Changes to required authorisation, who may review/approve, conflict controls, RLS/grants, SECURITY DEFINER RPCs, public projection, publication authority or retention/deletion obligations.

- Specialist legal review for legal gates.
- Independent security review and privacy review as relevant.
- Migration threat model and rollback/recovery plan.
- Synthetic allow/deny and regression tests against actual schema/roles.
- Explicit founder approval before any live installation or operational activation.
- No release if any required reviewer or test is missing.

## 5. Change request and approval record

Every proposal must include:
1. Change ID and proposer identity.
2. Exact affected document, section, rule, code, template or permission.
3. Current wording/behaviour and proposed wording/behaviour.
4. Why change is needed and evidence/source supporting it.
5. Classification A–D and rationale.
6. Affected service taxonomy IDs, claim types, providers/packages and historical decisions.
7. Legal, privacy, security, operational and customer-impact assessment.
8. Compatibility and migration plan.
9. Tests required, results and known limitations.
10. Reviewer identities, conflicts, comments and decisions.
11. Approval outcome, conditions, effective date and approver.
12. Release commit/version and post-release verification.

Approval states: `draft`, `submitted`, `in_review`, `changes_requested`, `approved`, `rejected`, `scheduled`, `active`, `retired`, `rolled_back`.

These are governance design states, not current database enums. A proposal with unresolved material disagreement remains `in_review` or `changes_requested`; it cannot be activated by timeout or silence.

## 6. Impact analysis when a policy changes

Before approval, create an impact matrix:

| Change | Required impact review |
|---|---|
| Official source URL/method changes | Revalidate source authority, access method, evidence provenance and affected claim checks |
| Legal gate added/removed/changed | Reassess every affected service/claim; obtain specialist legal review |
| Scope or identity-match standard changes | Identify claims that no longer meet the new standard |
| Freshness/expiry rule changes | Recalculate current/stale status using reliable check timestamps; do not invent missing dates |
| Decision code changes | Map every old code and preserve historical meaning |
| Label/explanation changes | Identify every package using old template and decide whether content/meaning changed materially |
| Reviewer capability/scope changes | Re-evaluate assignments, active permissions and decisions made under affected authority |
| Second-review trigger changes | Identify cases requiring re-review; preserve prior reviewer results |
| Privacy/retention change | Review existing data, notices, lawful basis, deletion and backup implications |
| Publication schema/allowlist change | Rebuild exact package, obtain provider reconfirmation where public content changes, and independently review again |

Do not assume that a more permissive rule can retroactively validate old claims. Do not silently downgrade an adverse historical decision. Preserve the old decision, record the new policy version and perform a new check where required.

## 7. Transition rules for existing decisions and public packages

1. Every decision is permanently associated with the policy, source/checklist and label-template versions used at the time.
2. A policy change does not rewrite the historical record.
3. If a new rule is stricter and an existing claim cannot be shown to comply, suppress the affected positive label and/or service until rechecked.
4. If a new rule is less strict, do not automatically upgrade an old claim; require review under the new rule before changing public wording.
5. If a source is discontinued, unavailable or materially changed, suspend new positive decisions under the old source method and assess existing claims.
6. If a label's meaning changes, treat it as a material public-content change: create a new package revision and obtain fresh provider confirmation where required.
7. If a reviewer loses authority or a conflict is discovered, assess decisions made during the affected period; preserve history and arrange independent re-review.
8. If an access-control flaw is discovered, pause affected workflow, preserve evidence and audit, assess exposure and follow the incident process.
9. When a policy version is retired, keep it read-only for historical interpretation; never delete or reuse its version identifier.

No automatic bulk approval is permitted during migration.

## 8. Emergency changes and urgent suppression

Urgent action may be needed when an official source reports suspension/revocation, a credible safety concern appears, a serious privacy/security flaw is found, or a label is materially misleading.

Emergency procedure:
1. Suppress the affected label/service/profile as narrowly and promptly as possible; do not wait for a routine policy meeting.
2. Record the trigger, source, actor, time, affected claims/packages and reason.
3. Notify the policy owner and appropriate legal/security/privacy specialist.
4. Keep the prior decision and package snapshot immutable.
5. Conduct an independent review as soon as practicable.
6. Issue a versioned corrective policy or incident decision.
7. Notify affected providers and customers where appropriate under an approved communications/incident policy.
8. Restore visibility only after the current rule is satisfied and any required provider confirmation and independent review are complete.

Emergency suppression is not a finding of wrongdoing. A source outage or inability to confirm is not automatically proof that a credential is invalid; it does mean the platform must not continue presenting a positive current check when it cannot support that statement.

## 9. Publication, change log and public communication

Maintain two views:

### Internal policy register
Contains full change request, review comments, conflicts, legal/security references, test results, approval and release evidence. Access is least-privilege.

### Public change log
Contains plain-language information that helps providers and customers understand material changes:
- version/effective date;
- affected service or label category;
- what changed and why at a high level;
- whether provider action or re-confirmation is required;
- whether an existing label/service was paused or rechecked;
- contact route for questions or correction requests.

Do not publish private reviewer names, security-sensitive details, source credentials, provider evidence references, complainant identity or internal deliberations. Do not claim a policy is legally certified merely because it was reviewed internally.

No public change-log page or notification service is currently implemented.

## 10. Monitoring and scheduled review

Each active rule needs a named operational owner and an achievable review cadence or event trigger. The owner must be able to check the source and suppress stale labels; otherwise the label is not operationally supportable and must remain unavailable.

A policy review schedule is not the same as a credential recheck schedule. Do not invent a periodic interval where the official source or operating capacity does not support one. Review triggers include:
- official source/register changes or notices;
- legislation/regulatory guidance change identified by qualified review;
- provider or customer correction/complaint;
- source outage or mismatch trend;
- privacy/security incident;
- evidence expiry/recheck backlog;
- material change to the service taxonomy or platform functionality.

No scheduled monitoring job is implemented. Until reliable monitoring and a named owner exist, time-sensitive positive labels cannot be launched.

## 11. Required governance tests

1. Draft policy versions cannot be used for decisions.
2. Approved versions are immutable and uniquely versioned.
3. Proposer cannot solely approve own material proposal.
4. Conflicted reviewer cannot approve a change.
5. Class C changes require source/wording impact review and relevant specialist approval.
6. Class D legal-gate changes require legal review; security changes require independent security review.
7. Missing mandatory sign-off blocks activation.
8. Every change records prior/new version, actor, reason, timestamp and effective date.
9. A source/method change identifies affected claims and triggers recheck/suppression as required.
10. Stricter policy change suppresses non-compliant labels until rechecked.
11. Less strict policy change never auto-upgrades old claims.
12. Decision history retains the policy version originally used.
13. Template meaning change invalidates affected provider package confirmation.
14. Reviewer permission changes trigger impact review of affected decisions.
15. Emergency suppression is auditable and does not erase historical decisions.
16. Rollback restores a previously approved version without mutating its record.
17. Public change log excludes private review and security information.
18. No governance workflow grants evidence review or publication permissions by itself.
19. No policy operation can publish a profile or write the public directory.
20. All access, RLS, function ownership/search_path, grants and atomic audit behaviour are tested against the actual Supabase configuration.

## 12. Current decision and next gates

**NO-GO for implementation and live policy activation.** This is a governance design only. It creates no policy-admin role, approval UI, notifications, scheduled job, reviewer permission, migration or publication endpoint. No provider data is collected and no SQL is run in Supabase.

Before implementation:
1. Review the current policy documents as one consistent set and approve a source-of-truth hierarchy.
2. Identify qualified service/legal reviewers for regulated claim categories.
3. Approve Class A–D change authority and conflict rules.
4. Decide retention, public communication and emergency response ownership.
5. Design the policy register and immutable version storage.
6. Implement synthetic tests and independently review Supabase security.
7. Obtain explicit founder approval before any live installation or operational activation.
