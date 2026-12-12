# CICAN CONNECT — Provider Profile Editor Workflow

**Version:** 1.0  
**Market:** Dublin, Ireland  
**Status:** Prototype specification and synthetic SQL workflow only. No live provider account, form submission or database connection exists.

## Purpose

Give an approved provider a safe way to correct and maintain their own unpublished profile without allowing them to approve evidence, alter reviewer decisions or publish themselves.

## Provider-editable fields

The first editing surface is deliberately narrow:

- Business/trading name: required, 1–160 characters.
- Public display name: required, 1–100 characters.
- Public description: optional, maximum 1,200 characters.
- Website: optional, HTTPS only, maximum 2,048 characters.

The provider must not edit application status, reviewer notes, evidence outcomes, service approvals, service-area approvals, public trust labels, publication status, publication timestamps or public directory records.

Services, pricing and service areas now have separate scoped prototype RPCs in migration 0012; public contact preferences, evidence and customer reviews still require separate workflows.

## Permission and version rules

1. Require an authenticated session.
2. Resolve ownership from the authenticated user ID and the private application relationship. Never accept a provider user ID from the browser as proof of ownership.
3. Allow editing only when the owning application is already `approved_limited`.
4. Allow only `unpublished` or `paused` profiles. Published, suspended and removed profiles require a moderation-controlled route.
5. Require the exact current `profile_version`; reject stale submissions and ask the provider to reload.
6. Increment the version when a public profile field changes. A no-op save keeps the same version.
7. Record an append-only event with actor, version before/after and changed field names only. Do not copy contact details or free-text profile content into audit metadata.
8. Keep the profile private. Editing never creates or updates a public directory record and never grants publication approval.
9. Require the provider to review and confirm the exact current profile version separately. Any later material edit invalidates that confirmation.
10. Publication remains a separate independent-review process with its own explicit allowlist, decision and audit transaction.

## Interface sequence

1. Authenticate the provider using a supported identity provider.
2. Load only the provider's own profile through a narrowly scoped server-side read.
3. Show current profile version and status.
4. Edit the four allowed fields with visible limits and HTTPS validation.
5. Preview the public wording, clearly separating provider-supplied content from evidence labels controlled by CICAN CONNECT.
6. Save with the version number originally loaded.
7. If another save has changed the version, reject and reload rather than overwrite newer work.
8. Show the saved version and explain that the profile remains unpublished pending the separate review and publication process.

## Security and privacy boundaries

- Never place Supabase service-role or secret keys in GitHub Pages JavaScript.
- Never grant browser roles direct access to the private schema or profile tables.
- Expose only reviewed RPCs and minimal owner-scoped read operations.
- Apply output encoding and safe URL handling when displaying provider-supplied text.
- Do not accept HTML, scripts or arbitrary embedded content in profile descriptions.
- Do not request PPS numbers, identity-document copies, bank details or unrelated personal data for profile editing.
- Establish retention, correction, access and deletion procedures before real data collection.
- Have the SQL and access-control design independently reviewed before any live Supabase deployment.

## Implemented prototype boundary

Migration `0010_provider_owned_profile_editing.sql` adds `public.update_own_provider_profile`. It validates authentication, ownership, application status, profile status, expected version, field lengths and HTTPS website URLs. It writes only the four permitted profile fields, relies on migration 0009's version trigger, and records changed field names in the private append-only review event log.

The PostgreSQL 16 synthetic suite tests cross-applicant denial, stale-version denial, non-HTTPS rejection, a valid owner edit, version increment, actor/field audit metadata and the absence of a public directory record.

This is not a live editor or a launch-ready backend. A production owner-scoped read endpoint, Supabase project configuration, privacy/legal review, independent SQL review, abuse controls and real-browser security testing remain blockers.


## Separate service and coverage editor (migration 0012)

The service workflow is documented in `PROVIDER_SERVICE_CATALOGUE.md`. It uses 73 stable IDs from the eight launch categories. The owner submits one service at a time with description, exclusions and a defined pricing type; numeric prices are EUR with an explicit unit. An independent `catalogue_version` prevents stale updates across both service and area changes. The separate area workflow allows explicit declaration or withdrawal of the four controlled Dublin local-authority areas. New or changed declarations remain private and pending; provider functions cannot write moderation fields or publish.

An interactive [provider service editor preview](provider-service-editor-preview.html) now demonstrates the catalogue and coverage workflow. It is a static, local-only preview: no provider-facing account, owner-scoped read API, data submission or live Supabase connection exists.
