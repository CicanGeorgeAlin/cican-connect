# CICAN CONNECT — Supabase Security Test Plan

**Status:** Test specification only. No Supabase project is connected and no tests against a live backend have been run.  
**Test data:** Synthetic accounts and fictional businesses only.

## 1. Scope

This plan tests the access boundary described in `BACKEND_DECISION.md` and the starter schema in `supabase/migrations/0001_private_provider_schema.sql`.

The migration is deliberately conservative:
- private application, reviewer, service, area, evidence and audit tables live in a non-exposed `private` schema;
- browser roles `anon` and `authenticated` receive no schema usage or table privileges there;
- row-level security is enabled and forced on private tables, with no browser-role policies;
- the only browser-readable table is `public.provider_directory`, containing curated, provider-approved display fields;
- browser roles receive SELECT only on that public projection;
- service-role access is server-side only and must never be embedded in the website.

This is a safe starting boundary, not a complete working application. Do not grant direct browser access to private tables to make a UI easier.

## 2. Synthetic test identities

Create only after the founder has created and controls a Supabase test project:
- Anonymous visitor (no account).
- Applicant A.
- Applicant B.
- Reviewer.
- Senior moderator.
- Server-side test process using a secret held only in the server environment.

Use fake email addresses under a reserved example domain, fictional business names and no real contact details or documents.

## 3. Required deny/allow tests

| ID | Identity | Attempt | Expected result |
|---|---|---|---|
| P01 | Anonymous | Read `private.provider_applications` | Denied: schema/table inaccessible |
| P02 | Applicant A | Read private schema directly | Denied |
| P03 | Applicant A | Read Applicant B's application | Denied |
| P04 | Applicant A | Insert/update/delete private application directly | Denied |
| P05 | Applicant A | Change own application status to approved | Denied |
| P06 | Applicant A | Assign self reviewer role | Denied |
| P07 | Reviewer | Read private application table directly from browser | Denied in this initial architecture; reviewer operations must use a server-side authorised workflow |
| P08 | Anonymous | Read `public.provider_directory` | Allowed; published projection only |
| P09 | Anonymous | Insert/update/delete `public.provider_directory` | Denied |
| P10 | Applicant A | Read public provider directory | Allowed |
| P11 | Authenticated applicant | Read private evidence files/storage | Denied; no upload bucket is part of this migration |
| P12 | Server workflow | Publish a provider without recorded provider publication confirmation | Must be rejected by application logic |
| P13 | Server workflow | Publish pending/rejected service or area claims | Must be rejected |
| P14 | Server workflow | Copy private contact, evidence references or reviewer notes into public projection | Must be rejected by publication validation |
| P15 | Server workflow | Modify or delete an earlier review event | Must be rejected; audit history is append-only by application design and DB grants |
| P16 | Reviewer | Approve own application | Must be rejected or require documented independent second review |
| P17 | Any browser user | Access service-role/secret key in page source, network response or repository | Must not be present; treat any exposure as an incident and rotate the key |
| P18 | Anonymous | Enumerate private table names or read private rows through REST/GraphQL | No private data or usable private API exposed |

## 4. Tests required before a real application endpoint

1. Confirm `private` is not in Supabase's exposed schemas/API configuration.
2. Confirm `anon` and `authenticated` have no USAGE on `private` and no table privileges.
3. Confirm RLS is enabled and forced for every private table.
4. Confirm no permissive RLS policies were accidentally added to private tables.
5. Confirm public directory has SELECT only for browser roles.
6. Inspect the public projection with synthetic data and verify it contains only explicitly approved fields.
7. Test applicant ownership, reviewer assignment and publication decisions through server-side handlers.
8. Test server-side handlers with missing, invalid, expired and revoked sessions.
9. Test reviewer MFA, role revocation, rate limits, abuse protection and account recovery.
10. Test audit events for approval, decline, evidence outcome, publication, pause and removal.
11. Test export, restore, deletion and retention workflows.
12. Run dependency, secret-scanning and security-header checks before launch.

## 5. Design gaps deliberately left for the next implementation stage

The SQL file is a schema scaffold, not an end-to-end onboarding product. It does not yet implement:
- applicant sign-up or account recovery;
- server-side application submission/edit functions;
- reviewer assignment and independent approval workflow;
- immutable audit-event enforcement via database triggers;
- a validated publication function;
- customer enquiries or reviews;
- file upload, scanning, evidence retention or deletion;
- privacy notice and consent/version capture at a live point of collection;
- production backup/restore and incident response.

Do not solve these gaps by exposing private tables or placing a service-role key in browser code.

## 6. Go/no-go rule

No real provider applications, evidence uploads or customer enquiries until every required test above has a recorded pass, the operational privacy/legal review is complete, a monitored contact and complaint route exists, and the founder explicitly approves the live collection stage.
