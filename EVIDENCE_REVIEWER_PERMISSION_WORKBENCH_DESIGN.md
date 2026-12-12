# CICAN CONNECT — Evidence Reviewer Permissions and Workbench Design

**Version:** 1.0  
**Status:** Design only. No reviewer permission, queue, workbench or evidence-review endpoint is implemented. No SQL is run in Supabase.

## 1. Purpose

Define the minimum authority boundaries for a future evidence-review workbench. This is separate from provider application moderation, package approval and public publication. The existing reviewer roles must not silently acquire evidence-review or publication powers.

This document is a design proposal, not a grant of access or an approved staffing policy.

## 2. Existing authority model: what it does and does not provide

The current migrations establish:
- private reviewer role records with `reviewer` and `senior_moderator`;
- senior-moderator-controlled assignment and revocation of ordinary application reviewers;
- active/suspended access state and optional expiry;
- audited reviewer-role changes;
- application-specific conflict declarations and independent-review controls;
- application RPCs that check active application-review roles.

They do **not** establish:
- an evidence-review permission;
- a claim-type or service-category scope for evidence reviewers;
- a dedicated evidence-review queue or claim-level assignment;
- an evidence second-review permission;
- a publication reviewer/approver role;
- a permission for any reviewer to view uploaded evidence documents (no upload workflow exists).

The current `reviewer` and `senior_moderator` roles are application workflow roles only. No inference of additional authority is permitted.

## 3. Proposed least-privilege permission model

Use separate capabilities rather than a single broad “admin” role. Proposed capability names are design labels only:

| Capability | Permitted action | Explicitly excluded |
|---|---|---|
| `evidence_triage` | Classify claim type, identify missing intake fields, route to an approved checklist | Cannot mark evidence as supporting a claim or create a public label |
| `evidence_reviewer:<scope>` | Perform source, identity, scope and freshness checks within explicitly granted claim/service scopes | Cannot approve own claim, change policy, grant roles, publish or alter provider package |
| `evidence_second_reviewer:<scope>` | Independently repeat/validate a decision for a specified scope | Cannot be the first reviewer; cannot waive a mandatory check |
| `evidence_policy_admin` | Propose policy/checklist/template changes for separate approval | Cannot approve own policy change or evidence case solely by holding this capability |
| `evidence_access_admin` | Grant, suspend, expire or revoke evidence capabilities under a separately approved authority process | Cannot review claims by virtue of administering access |
| `publication_reviewer` | Review a complete exact-hash public package under publication policy | Cannot edit package sources or provider declarations |
| `publication_approver` | Approve/reject publication only after independent review and all gates | Cannot be applicant, provider owner, package author or conflicted party |

Scope must be explicit and narrow. A scope could identify approved claim types, service taxonomy IDs, source methods and risk tiers. “All evidence” is not a default scope. A reviewer who has permission for one service cannot review another service by inference.

The model must decide whether triage is assigned separately from review and whether any reviewer can handle more than one scope. These are policy decisions, not assumed defaults.

## 4. Assignment, conflicts and independent review

Before a case can be opened:
1. Authenticate the actor and confirm the capability is active, unexpired and within scope.
2. Confirm the reviewer is not the applicant, provider owner, beneficial controller, evidence subject, supplier of the evidence or a person with a declared/material conflict.
3. Record case assignment and assignment time; prevent two people from silently overwriting one another.
4. Require a conflict declaration for each case, not only a one-time general declaration.
5. If a conflict is declared or discovered, immediately remove the case from that reviewer’s actionable queue and record a reason code.
6. Reassign to an eligible reviewer; never ask a conflicted reviewer to decide whether their own conflict is acceptable.
7. For mandatory legal gates, material identity mismatches, disputed documents, exceptions and other policy-defined high-risk cases, require a second independent review.
8. The second reviewer must have appropriate scope, must be distinct from the first reviewer, and must independently validate the critical source, identity, scope and validity findings.
9. If independent review is required but unavailable, keep the claim unpublished.

A second reviewer must not simply click “agree”. The workbench should require the second reviewer to record their own source/match/scope outcome and any difference from the first review.

## 5. Queue model and case assignment

Proposed queue filters:
- status: triage required, ready, in review, awaiting provider information, awaiting second review, stale, completed;
- claim/service taxonomy;
- legal gate versus due diligence versus job-specific permission;
- risk tier and mandatory second-review flag;
- age and recheck due date;
- source outage/inconclusive status;
- assigned reviewer and unassigned cases.

Queue rules:
- no public browsing of private queue records;
- no global search across unrelated provider applications;
- reviewers see only cases in their scope and assignments;
- case assignment has a lease/claim token or optimistic version so concurrent reviewers cannot unknowingly overwrite each other;
- stale assignments can be released by a defined process, with an audit event;
- priority must not bypass mandatory checks;
- source outages must not be hidden as reviewer backlog or treated as negative evidence.

## 6. Workbench screens and minimum disclosure

### Case summary
Show internal case ID, business ID, service ID/label, claim type, claim scope, evidence source/reference, risk/legal-gate classification, current status, due date, assignment and conflict state.

### Evidence check
Show the approved source-check instructions and structured fields from the evidence workflow design. Do not expose unrelated provider contact, application or reviewer records.

### Decision
Offer only structured decisions allowed for the current state and scope. Require a reason code, source check date, identity match, scope, validity and exact limitations. A positive outcome must fail closed if any required field is missing.

### Second review
Show the first review’s recorded outcome and source provenance only to the extent required for independent validation. Require a separately recorded second result. Preserve disagreements; do not overwrite the first decision.

### History
Show a chronological, read-only, minimised audit history. Sensitive source material and private notes remain outside the general event feed.

### Access administration
Separate screen and capability. Reviewers cannot grant or extend their own access. Access changes require reason, expiry where appropriate, actor attribution and independent review of privileged grants. Founder/database-owner bootstrap must be clearly marked as a separate trusted operation and not falsely attributed to an authenticated user.

## 7. Data-access and API security requirements

Before implementation, design and test:
- private tables with RLS enabled and forced;
- no direct table grants to `anon`, `authenticated` or `service_role`;
- narrowly scoped RPCs with fixed `search_path`, reviewed ownership and explicit execute grants;
- every RPC derives actor identity from authenticated server context, never a caller-supplied reviewer ID;
- every RPC independently checks active permission, expiry, scope, assignment, conflict and allowed state transition;
- row locking/version checks for assignment and decisions;
- atomic decision plus audit writes;
- append-only event enforcement and tested owner/trigger behaviour;
- no storage bucket or document URL accessible to browser roles by default;
- no evidence references or reviewer notes in public directory, logs or analytics;
- Supabase Data API exposure limited to intended public objects; verify actual project settings after installation;
- no service-role key in browser code, GitHub Pages or chat.

SECURITY DEFINER is not automatically safe: function owner, RLS bypass behaviour, trigger execution identity, search path, object qualification and grants must be reviewed on the actual Supabase/PostgreSQL configuration.

## 8. Proposed permission decision table

| Situation | Decision |
|---|---|
| Active reviewer, correct scope, no conflict, assigned case | May perform permitted check |
| Application reviewer without evidence capability | Deny evidence review |
| Senior moderator without evidence capability | Deny evidence review |
| Evidence reviewer outside assigned claim/service scope | Deny |
| Suspended or expired evidence capability | Deny immediately |
| Applicant/provider owner/evidence supplier attempts own case | Deny and audit |
| Declared or detected conflict | Remove from queue; deny decision |
| First reviewer attempts second-review step | Deny |
| Second reviewer is same person or conflicted | Deny |
| Mandatory second review not complete | No positive completion/publication eligibility |
| Reviewer tries to edit policy, grant own access or publish | Deny |
| Source unavailable or inconclusive | Record unable to confirm; no positive label |
| No approved checklist/template for claim type | Hold claim; no positive label |

## 9. Required synthetic security and workflow tests

1. Application reviewer cannot access evidence queue or evidence RPC without separate capability.
2. Senior moderator cannot access evidence review solely by role.
3. Evidence triage capability cannot make a positive evidence decision.
4. Reviewer can access only permitted claim/service scopes.
5. Cross-business and unassigned case access is denied.
6. Reviewer-supplied actor IDs are ignored/rejected; actor comes from authenticated context.
7. Suspended and expired capability is denied immediately.
8. Self-review and provider-owner review are denied.
9. Declared conflict blocks access and records a minimised event.
10. Concurrent case assignment cannot create two active owners.
11. Stale assignment release is audited.
12. First reviewer cannot complete second review.
13. Second reviewer must be distinct, eligible, in-scope and non-conflicted.
14. Second reviewer must record independent source/match/scope findings.
15. Disagreement remains visible and triggers escalation.
16. Policy administrator cannot approve their own policy change.
17. Access administrator cannot review evidence by virtue of access administration.
18. No reviewer capability grants package editing or publication.
19. No browser/service-role direct access to private review tables or evidence storage.
20. SECURITY DEFINER ownership, search_path, grants, RLS and trigger semantics are tested.
21. Decision and audit event commit atomically; failures roll back both.
22. Public directory remains empty throughout tests.
23. Role grant, suspension, expiry and revocation events record actor/source correctly.
24. No sensitive evidence payload is emitted into logs, public JSON or analytics.

## 10. Implementation sequence and current boundary

1. Approve a role/capability policy and precise scope taxonomy.
2. Decide who may administer evidence-review access and how privileged grants receive independent oversight.
3. Define conflict declaration, assignment lease and escalation policy.
4. Design queue and RPC contracts without SQL implementation.
5. Independently review Supabase roles, RLS, SECURITY DEFINER, storage and API exposure.
6. Implement synthetic tests first in disposable PostgreSQL.
7. Only then propose a migration and bounded installation plan.
8. Keep package review and publication permissions separate.

**Current decision: NO-GO for implementation and live evidence operations.** This document creates no access rights, no queue, no endpoint and no database changes. No provider data is collected and no SQL is run in Supabase.
