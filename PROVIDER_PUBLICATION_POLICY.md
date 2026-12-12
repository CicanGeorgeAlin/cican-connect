# CICAN CONNECT — Provider Publication Safeguards

**Status:** Policy and implementation specification only. No publication endpoint exists, no provider data is live, and no profile can be published through this document.

## 1. Purpose

Define the controls required before any provider application, business, service, area, evidence claim or contact route can appear in the public CICAN CONNECT directory.

The governing rule is **private by default; publish only an exact, provider-approved and independently reviewed profile**. An application decision is not publication permission.

## 2. Separate decisions and states

Keep these concepts distinct:

- **Application status:** whether the applicant's request is being reviewed, declined or withdrawn.
- **Business status:** whether the named business record is eligible to be considered for a listing.
- **Service status:** whether each specific service and its scope/exclusions has passed the applicable review.
- **Area status:** whether the provider has confirmed each service area and the platform has accepted it for display.
- **Evidence status:** what a specific item supports, who checked it, when, the source, scope, outcome and any recheck date.
- **Publication status:** whether the exact public profile version is approved, visible, paused or removed.

Suggested publication lifecycle:

draft → awaiting_provider_confirmation → awaiting_independent_review → publishable → published

Other states: correction_requested, paused, suspended, expired, removal_requested, removed, rejected.

Never infer published from approved_limited, under_review, a successful application submission, or an evidence check. The current prototype's application RPC does not publish profiles.

## 3. Mandatory publication gates

A profile may be published only when every applicable gate has a recorded pass:

1. Applicant authority to represent the business is checked to a proportionate standard.
2. Business identity and public trading name are checked and the result is recorded.
3. Each displayed service has its own approved scope, exclusions and legal/authorisation gate.
4. Each displayed service area is explicitly confirmed by the provider and accepted for publication.
5. Every public evidence label is tied to a specific claim, source, scope, reviewer, check date and current outcome.
6. Every displayed price has a defined type (fixed, from, estimate or quote required), unit, conditions, inclusions/exclusions and last-confirmed date; omit prices that cannot be described honestly.
7. Every public contact route and image has explicit permission for the stated public use.
8. The provider has reviewed and expressly approved the complete public profile version, including every public field, image, service and area.
9. A named authorised reviewer has completed the publication checklist and recorded a reason, policy version and timestamp.
10. The public projection has been inspected to confirm that it contains only allowlisted fields.
11. A monitored correction, complaint, pause and removal route is operational before publication.

A failed, missing, expired or disputed gate means do not publish the affected claim. Where possible, remove only the affected service, area, evidence label, price, or contact field rather than implying broader approval.

## 4. Provider confirmation must be version-specific

Provider consent must be affirmative, informed and recorded against an immutable profile version or content hash. Record:

- provider/application/profile identifier;
- exact version reviewed;
- fields and images included;
- consent statement/version;
- actor identity and role;
- timestamp and method;
- any limitations or expiry;
- later withdrawal or superseding confirmation.

A generic application checkbox is not permission to publish every field. Material edits to business name, service scope, areas, price, contact route, evidence wording or images require a new provider confirmation before the changed version is published.

No pre-ticked boxes, inferred consent, silence-as-consent or publication by default.

## 5. Independent review and conflicts

- Reviewer roles must be assigned through a founder-controlled, server-side process; applicants cannot assign themselves roles.
- The person who submitted or materially controls an application must not be its sole approver.
- A founder-owned, family-connected or otherwise conflicted provider profile requires a second, independent reviewer and a recorded conflict declaration.
- Reviewers must have least-privilege access and use strong authentication, preferably MFA.
- Record reviewer identity, decision, reason code, policy version and timestamp.
- AI may help organise information but must not approve or publish a profile.

If independent review is unavailable, the profile remains unpublished.

## 6. Public field allowlist

The public directory should be a separate curated projection, not a direct view of application tables. Allow only fields necessary to help a customer understand and contact the provider, for example:

- random public profile identifier;
- provider-approved trading/display name;
- approved public description;
- individually approved services and exclusions;
- provider-confirmed and accepted service areas;
- approved price statement and last-confirmed date;
- narrow evidence labels with scope and check date;
- expressly approved public contact route;
- approved images and their rights/permission record;
- publication state and last profile confirmation date.

Never expose by default:

- applicant legal name where not needed publicly;
- personal email, phone, home address or identity details;
- private application fields, account identifiers or authentication metadata;
- evidence files, document URLs, storage keys or unredacted register extracts;
- reviewer notes, internal comments, risk flags or complaint details;
- other applicants' or customers' data;
- unpublished services, areas, prices or claims;
- private audit payloads.

A field is public only if it is explicitly allowlisted and approved for that profile version. Hiding a field in the user interface is not access control.

## 7. Evidence wording and scope

Never use blanket claims such as “100% verified”, “fully vetted”, “government approved” or “guaranteed safe”. Use precise statements such as “business registration checked against [source] on [date]” only when that check was actually completed and its scope is clear.

A check of a business identity does not establish a qualification, insurance cover, service quality, work availability or legal permission for every job. An insurance document review does not guarantee that a specific job is covered. Expired, withdrawn, mismatched or inconclusive evidence must not support a current public label.

## 8. Correction, pause, suspension and removal

Provide a monitored route for providers and customers to report inaccurate, outdated, misleading or unsafe information.

- **Correction:** record the request, affected fields, triage, decision and provider re-confirmation for material edits.
- **Pause:** immediately suppress the profile or affected claim while a material concern is investigated.
- **Suspension:** use where there is a credible safety, fraud, legal-authorisation or serious trust concern; restrict public visibility pending review.
- **Removal:** withdraw the public projection promptly when publication authority is withdrawn, a provider requests removal subject to applicable legal obligations, or a substantiated policy/legal ground requires it.
- **Evidence expiry:** automatically flag for review and suppress the affected public label if it is no longer current.
- **Complaints:** retain details privately, minimise access and do not expose complainant identity or internal investigation notes.

Removal from the public directory must not silently erase the minimum audit record required for accountability. Retention and deletion periods must be set through a documented privacy/legal assessment, not guessed.

## 9. Audit and technical enforcement requirements

Before implementation, design a server-side publication transaction that:

1. authenticates the actor and checks the current reviewer role;
2. rejects self-approval and unresolved conflicts;
3. verifies every mandatory gate and current provider confirmation;
4. validates each service, area and evidence item independently;
5. builds the public record from an explicit allowlist (never by copying the private application row);
6. records the exact profile version, actor, decision, reason, policy version and timestamp;
7. writes an append-only audit event in the same transaction;
8. supports rollback so partial publication cannot occur;
9. invalidates or removes stale public records on pause, suspension, expiry or removal;
10. returns no private notes or evidence references to browser clients.

Database permissions, constraints and server-side functions must enforce these rules. A hidden button, client-side condition or static test is not sufficient. Do not grant browser roles write access to the public projection.

## 10. Required tests before enabling publication

Use synthetic identities and records. At minimum test:

- anonymous and ordinary authenticated users cannot write the public projection;
- a non-reviewer cannot publish;
- an applicant cannot publish their own profile;
- conflicted/founder-connected cases require a second reviewer;
- no provider confirmation, stale confirmation or confirmation for a different version means publication is denied;
- pending, rejected, expired or unsupported service/area claims are omitted or rejected;
- private contacts, evidence references, reviewer notes and internal flags never appear publicly;
- a valid approved version publishes only allowlisted fields;
- material edits require renewed provider confirmation;
- audit events are append-only and publication records actor/reason/version;
- pause, suspension, evidence expiry and removal suppress public visibility;
- correction and removal requests are recorded and processed;
- concurrent reviewer actions cannot publish conflicting versions;
- rollback leaves no partially published profile;
- logs and errors do not disclose private fields or secrets.

Run these against the actual selected backend and its real authentication/API configuration before any live data is collected. The current disposable PostgreSQL CI harness is useful but does not yet test a publication function or live Supabase configuration.

## 11. Operational go/no-go

Do not implement or enable a public publication RPC until:
- this policy is reviewed against the current provider evidence matrix and legal requirements;
- privacy notice, provider terms, lawful basis and retention schedule are approved;
- a monitored support/complaint route and named operational owner exist;
- independent review and conflict handling are available;
- backend access-control and publication tests pass in the selected backend;
- backup, restore, deletion and incident procedures are tested;
- the founder explicitly approves the live provider pilot.

**Current state:** documentation only. No live provider data, public provider inventory, publication function or operational review team exists.


## 10. Independent application review is not publication approval

The prototype's migration 0004 can require a second, distinct reviewer for an application decision when a database owner explicitly flags that application. A declared conflict blocks that reviewer from acting. This is an application-level control only. It does not satisfy all publication gates above, does not approve the exact provider-confirmed public profile version, and does not create a public directory record. Publication still requires its own separate, version-specific provider confirmation and independent publication review workflow.
