# CICAN CONNECT — Provider Data Model

**Version:** 1.0  
**Market:** Dublin, Ireland  
**Status:** Design only — not connected to a database and not accepting submissions.

## 1. Purpose and implementation boundary

This document translates the provider onboarding and product specifications into a database-neutral model for the first real directory release.

It is deliberately a design artefact. It does not create tables, collect personal information, accept uploads, expose an API or publish provider listings. Do not connect a public form until the privacy, security, moderation and legal gates in PROVIDER_ONBOARDING.md and PRODUCT_SPEC.md have been completed.

## 2. Design rules

1. **Separate private review data from public listing data.** Public pages must read only from a deliberately curated public projection/view.
2. **Default deny.** New applications and records are private until an authorised reviewer approves publication.
3. **Approval is scoped.** Approving a business does not automatically approve every service, credential, insurance claim, service area or photograph.
4. **Evidence is not a badge by itself.** Record the claim, evidence type, source, scope, reviewer, result, check date and expiry/recheck date.
5. **Keep a decision history.** Important status changes are append-only events; do not overwrite the only record of a previous decision.
6. **Minimise personal data.** Keep applicant contact details private, collect no routine PPS number, bank/card data or identity-document copies.
7. **No public evidence files.** Public display uses narrow status labels and explanations, never raw evidence attachments or reviewer notes.
8. **No payment-based trust.** Monetisation fields must not alter evidence or moderation statuses.
9. **Provider-controlled coverage.** Service areas are explicit provider declarations and can be changed or withdrawn.
10. **Deletion is designed in.** Retention and deletion rules apply to applications, evidence, logs and derived public records.

## 3. Logical entities

| Entity | Purpose | Visibility |
|---|---|---|
| provider_applications | Submission and private review state | Private |
| provider_private_contacts | Applicant and business contact routes needed for review | Private |
| business_profiles | Canonical business identity and public profile content | Private until publication |
| service_offerings | Specific services the business asks to advertise | Private until individually approved |
| service_areas | Provider-confirmed coverage by locality/area identifier | Private until publication |
| evidence_items | Metadata about submitted evidence; never a public file store | Restricted private |
| claim_checks | Reviewer decision for one specific claim | Private; narrow approved result may be projected |
| moderation_cases | Complaints, corrections, safety flags and investigations | Restricted private |
| review_events | Append-only audit history of important decisions | Restricted private |
| public_provider_directory | Curated projection of approved, publishable fields only | Public read |

These are logical boundaries, not a requirement to create one physical table per entity. A later database design may combine or split tables while preserving the access boundaries.

## 4. Core fields

### 4.1 Provider application

- id: random UUID.
- submitted_at, updated_at: timestamps.
- application_status: draft, submitted, needs_information, under_review, approved_limited, declined, withdrawn.
- applicant_role: applicant's stated authority/role.
- business_type: sole_trader, partnership, company, other.
- accuracy_confirmed_at: timestamp for the applicant's accuracy/authority confirmation.
- privacy_notice_version: exact notice version shown at collection.
- provider_terms_version: exact terms version acknowledged.
- decision_at, decision_reason_code: nullable until a decision exists.

Do not store unnecessary free-text personal details in application notes. Do not treat acknowledgement of a privacy notice as consent to unrelated processing.

### 4.2 Private contacts

- id, application_id or business_id.
- contact_type: email, phone, website, other.
- contact_value.
- purpose: private_review, public_business_contact.
- is_public: explicit boolean; default false.
- verified_at: nullable timestamp, only after the contact-control method succeeds.

Private review contact and public contact must be separate purpose-labelled records. Never expose private review contact values through public queries.

### 4.3 Business profile

- id: random UUID.
- application_id: source application.
- business_name: provider-supplied legal/trading name as appropriate.
- public_display_name: reviewed display name.
- business_type.
- description: reviewed, publishable description.
- website_url: optional, validated URL.
- profile_status: unpublished, published, paused, suspended, removed.
- publication_approved_at, published_at, last_updated_at.
- removal_requested_at: nullable timestamp.

An approved application is not the same as a published profile. Publication requires an explicit, recorded decision and a check of the exact public fields.

### 4.4 Service offerings

Each service is an independent claim. Provider catalogue writes use a separate optimistic `catalogue_version`; every material change invalidates stale edits:

- id, business_id.
- taxonomy_service_id: controlled identifier from `PROVIDER_SERVICE_CATALOGUE.md` (73 launch services across eight categories).
- provider_description: provider's service description.
- approval_status: pending, approved, restricted, rejected, withdrawn.
- approved_scope: concise statement of what was actually approved.
- decision_at, reviewer_id.

Do not approve an entire category when only one specific service has been checked. Regulated or safety-critical work remains unpublished until its service-specific checklist is satisfied.

### 4.5 Service areas

- id, business_id.
- area_id: controlled locality or administrative-area identifier.
- area_type: locality, postal_district, local_authority, for example.
- provider_confirmed_at.
- approval_status: pending, approved, rejected, withdrawn.

Do not infer a provider's coverage from their registered office, IP address or a broad Dublin label. Store only areas they explicitly confirm and the platform has approved for display.

### 4.6 Evidence items and claim checks

Evidence metadata:

- id, business_id, optional service_offering_id.
- claim_type: controlled value such as business_identity, insurance, professional_registration, qualification, contact_control.
- evidence_type: narrow description of the source/document.
- issuer_or_source: issuing body or source name.
- reference_redacted: optional non-sensitive reference; never store full identity numbers by default.
- valid_from, valid_until: nullable dates.
- received_at, retention_review_at.
- storage_reference: private storage identifier only if secure evidence storage has been separately approved and implemented.

Claim check:

- id, evidence_item_id, claim_type.
- status: awaiting_evidence, submitted_not_reviewed, reviewed_supports_claim, unable_to_confirm, expired, withdrawn, rejected.
- scope_statement: exactly what the check supports.
- source_checked, checked_at, reviewer_id.
- recheck_due_at.
- public_label: narrow wording approved for display, nullable.
- public_explanation: plain-language limits of the check, nullable.

Never store raw evidence in a public bucket. Do not create a generic verified=true flag. Expiry and withdrawal must immediately remove any corresponding current public claim.

### 4.7 Moderation cases and review events

Moderation case fields:

- id, optional business_id, service_offering_id or application_id.
- case_type: complaint, correction, impersonation, safety, misleading_claim, evidence_expiry, other.
- severity, status, opened_at, closed_at.
- restricted_case_notes: private and access-controlled.
- outcome_code, outcome_at.

Append-only review event fields:

- id, entity_type, entity_id.
- event_type, previous_status, new_status.
- actor_id, occurred_at.
- reason_code, policy_version.
- metadata_minimised: structured non-sensitive context only.

Do not put identity documents, passwords, full contact details or unnecessary complaint narratives in audit metadata. Restrict access to complainant details.

## 5. Public directory projection

The public website must query only a purpose-built public projection (for example, a database view or API response assembled server-side) containing:

- business ID and approved display name;
- approved description;
- approved service names and descriptions;
- explicitly approved service areas;
- provider-selected public contact route;
- provider-approved website and portfolio links;
- provider-supplied price and its explicit type (fixed, from, estimate, quote_required);
- narrow public evidence labels with scope and last-check date;
- last-updated date.

The public projection must exclude:

- applicant name and private email/phone;
- private business contact routes;
- application and reviewer notes;
- raw evidence, storage references and private register references;
- moderation cases, risk flags and complaint details;
- internal IDs that reveal account relationships;
- unpublished, paused, suspended, declined or removed records;
- pending or rejected service offerings and service areas.

A public listing must not be assembled by filtering a broad private table in browser JavaScript. Enforce the boundary server-side.

## 6. Access-control matrix

| Role | Private application | Evidence metadata/files | Moderation | Public directory |
|---|---:|---:|---:|---:|
| Anonymous visitor | No | No | No | Read published projection only |
| Provider applicant | Own application, limited fields | Own submission status only | Own case updates where appropriate | Read public listings |
| Reviewer | Assigned cases only | Assigned evidence only | Assigned cases | Read |
| Senior moderator | As authorised | As authorised | Manage/escalate | Read |
| System/service role | Minimum scoped operations | No broad human browsing | Specific service operations | Publish approved projection |

Important implementation requirements:
- Never put a database service-role secret in website JavaScript or a GitHub Pages asset.
- Enforce row-level security and server-side authorisation; hiding UI controls is not security.
- Providers must not be able to set their own approval, evidence, moderation or publication status.
- Reviewers must not be able to approve their own provider application without a documented independent review rule.
- Use separate development/test and production environments.
- Log privileged access and status changes, without logging sensitive payloads.
- Test cross-provider access denial and anonymous access denial before accepting real data.

## 7. State transitions

### Application

draft → submitted → under_review → approved_limited → published

Alternative branches:
- submitted/under_review → needs_information → under_review
- submitted/under_review → declined
- draft/submitted/under_review → withdrawn

### Profile

unpublished → published → paused → published

Safety or integrity branch:
- published → suspended → published only after a recorded review outcome.
- published/paused/suspended → removed.

### Evidence claim

awaiting_evidence → submitted_not_reviewed → reviewed_supports_claim

Other outcomes:
- submitted_not_reviewed → unable_to_confirm/rejected
- reviewed_supports_claim → expired/withdrawn
- expired → submitted_not_reviewed only after new evidence is received.

Every transition requires an authorised actor, timestamp and reason. Invalid transitions must be rejected server-side.

## 8. Pricing model

Store each price as a provider-supplied assertion with:

- amount and currency (EUR);
- price_type: fixed, from, estimate, quote_required;
- unit: per_job, per_hour, per_item, per_square_metre, for example;
- vat_status: included, excluded, not_stated, not_applicable;
- scope_or_conditions;
- provider_confirmed_at.

Do not calculate a definitive customer total from an indicative price. Display the provider's stated basis and VAT treatment. Expired or unconfirmed prices should be labelled stale or hidden under a defined freshness policy.

## 9. Privacy lifecycle and retention

Before implementation, define a retention schedule by record type and purpose. At minimum:
- abandoned drafts: short, documented expiry;
- declined/withdrawn applications: delete or anonymise after the documented appeal/legal retention period;
- evidence files: retain only while necessary for the stated check and any justified dispute/obligation;
- public profiles: remove promptly when publication authority is withdrawn or the listing is removed;
- audit events: retain minimised records for a justified period with restricted access.

Support access, correction, export, objection and deletion workflows as applicable. Deletion must cover linked evidence, derived public projections, backups according to the backup lifecycle, and third-party processors. Legal holds must be narrowly scoped and documented.

Do not choose arbitrary retention periods in code. Set them only after a purpose-by-purpose assessment and appropriate review.

## 10. Minimum test plan before any live application

1. Anonymous visitor cannot read applications, contacts, evidence or moderation records.
2. Applicant A cannot read or modify Applicant B's records.
3. Applicant cannot change approval, publication, evidence or moderation status.
4. Provider cannot publish a service or area without approval.
5. Reviewer cannot access cases outside assigned scope.
6. Reviewer cannot approve their own application without independent review.
7. Public projection contains only explicitly approved fields.
8. Paused, suspended, removed and unpublished profiles disappear from public results.
9. Expired or withdrawn evidence removes the current public label.
10. Removing a public contact route removes it from the public projection.
11. Every privileged status change creates an audit event.
12. Deletion and retention jobs cover related records and public projections.
13. Secrets and private storage references never appear in static website assets, logs or API responses.
14. Rate limits, spam controls, CSRF protections where applicable, input validation and abuse reporting are tested.
15. Accessibility and privacy notice are tested at the point of collection.

## 11. Recommended build sequence

1. Confirm legal roles, lawful bases, privacy notice, terms and retention schedule.
2. Select a separate CICAN CONNECT backend project; do not repurpose another project without explicit review.
3. Implement schema and deny-by-default access policies in a non-production environment.
4. Build reviewer-only application and evidence workflow.
5. Add provider self-service only after cross-account authorisation tests pass.
6. Build the public projection and test its field allowlist.
7. Run the full security, privacy, moderation and accessibility test plan.
8. Only then enable a limited, monitored provider application pilot.

## 12. Decisions deliberately left open

- Database provider and hosting architecture.
- Exact retention periods.
- Identity/contact-control method.
- Official register/source checklist per service.
- Reviewer staffing and service-level targets.
- Secure evidence storage and deletion design.
- Applicable platform, consumer and regulated-service legal obligations.

These require evidence and operational decisions; they must not be guessed or silently encoded.

## 8. Supabase prototype mapping

The first private-first SQL scaffold is stored at [`supabase/migrations/0001_private_provider_schema.sql`](supabase/migrations/0001_private_provider_schema.sql). It implements a limited subset of this logical model for synthetic-data development:
- private applications, business profiles, service offerings, service areas, claim checks, reviewer roles and review events;
- EUR pricing fields with explicit fixed/from/estimate/quote-required types and price units;
- a separate public directory projection containing only approved display fields;
- no browser-role access to the private schema;
- append-only permissions for review events at the service-role grant level.

A second prototype migration, [`supabase/migrations/0002_application_workflow_rpcs.sql`](supabase/migrations/0002_application_workflow_rpcs.sql), adds authenticated submission, reviewer decision and applicant withdrawal functions, plus an append-only audit trigger. These are SQL scaffolds only: they have not been executed or tested against a Supabase instance, and they do not publish profiles. Read [`SUPABASE_SECURITY_TEST_PLAN.md`](SUPABASE_SECURITY_TEST_PLAN.md) before any backend project is configured. Do not run either migration against a live or production project without technical review.
