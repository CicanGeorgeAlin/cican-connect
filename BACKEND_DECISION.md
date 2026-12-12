# CICAN CONNECT — Backend Decision and Zero-Cost Guardrails

**Decision date:** 12 December 2026  
**Market:** Dublin, Ireland  
**Status:** Architecture decision — no backend account connected, no database created, no provider or customer data collected.

## 1. Decision

Use **Supabase as the preferred first backend prototype**, on its Free plan only, with synthetic test records. Keep GitHub Pages as the public website.

This is a provisional development choice, not approval to process real provider applications or customer enquiries. The Free plan is useful for proving the data model, authentication flow and row-level access rules, but it is not an adequate reliability or backup commitment for an operational service holding private applicant data.

**Do not enter payment details, enable a paid plan, purchase add-ons or accept a paid upgrade.** If the free limits stop being sufficient, pause and bring the decision back to the founder rather than silently incurring costs.

## 2. Why Supabase is the best first prototype

Supabase combines managed PostgreSQL, authentication, API access, file storage and row-level security in one platform. Its documented Free plan currently includes:
- $0 monthly price;
- two active free projects;
- 500 MB database per project;
- 50,000 monthly active users;
- 1 GB file storage;
- 5 GB egress;
- up to 500,000 Edge Function invocations;
- basic MFA and social OAuth options.

These are provider-published limits, not a capacity guarantee. Quotas and plan terms can change. Check the current pricing page before creating or changing an account.

The main drawback is operational: Free projects can pause after about seven days of low activity, and the Free plan does not include automatic database backups. Supabase recommends manual exports for Free projects. That makes Free suitable for a disposable prototype with synthetic data, not a dependable production system for private applications.

## 3. Alternatives considered

| Option | Current free entry | Strength | Important trade-off | CICAN decision |
|---|---|---|---|---|
| Supabase | $0 Free plan | PostgreSQL, Auth, RLS, Storage and API in one product | Inactivity pausing; no automatic Free-plan backups | Preferred prototype |
| Firebase | Spark plan; no payment method required for most no-cost features | Authentication and Firestore quotas; Google-managed ecosystem | Firestore is document-oriented; quota exhaustion can shut off that product until next cycle; some server features require Blaze | Viable alternative, not selected |
| Cloudflare Workers + D1 | Free Workers plan | Edge runtime and SQLite database; published daily request allowance | More custom work for identity, roles, application workflow and file security; D1 free query limits are enforced | More engineering than needed now |

Do not treat “free tier” as “free forever”, unlimited, backed up, or production-ready. All providers can change quotas, terms and availability.

## 4. Intended architecture

- **Public website:** GitHub Pages. Keep it static and free.
- **Backend prototype:** Supabase Free, if/when the founder creates the account.
- **Authentication:** Supabase Auth for provider and reviewer identities. No shared reviewer password.
- **Database:** PostgreSQL with RLS enabled on every exposed table.
- **Private files:** No uploads in the first prototype. If a later stage needs evidence uploads, use a private bucket with explicit storage policies, strict file limits, restricted reviewer access and retention/deletion controls.
- **Public directory:** A deliberately curated public projection containing only fields the provider has approved for publication.
- **Reviewer actions:** Authenticated, role-restricted operations; append-only decision history.
- **Secrets:** Never place Supabase secret/service-role keys in browser code, GitHub Pages, commits, screenshots or chat. Public anon/publishable keys are not a substitute for RLS policies.
- **No direct public application table access:** Anonymous visitors must not be able to read, list, update or delete applications.

## 5. Data boundaries

### Private application data
Business application details, applicant role, private review contact, internal notes, submitted evidence metadata, review decisions and audit history. Access only by the applicant where appropriate and authorised reviewers. Never expose raw evidence or internal notes through public APIs.

### Public provider profile
Only explicitly approved fields: business display name, approved services and exclusions, provider-confirmed service areas, selected public contact route, pricing format and terms, and narrowly worded evidence labels. Publication is a separate explicit decision; approval of an application does not automatically publish it.

### Data not to collect in the first release
No PPS number, bank/card information, identity-document copies, passwords, unrelated personal data or evidence uploads. Do not collect customer enquiries until their purpose, lawful basis, notice, retention, access and deletion process are implemented.

## 6. Mandatory security design

1. Enable RLS on every table exposed through the API.
2. Start with deny-by-default grants and policies.
3. Create separate policies for SELECT, INSERT, UPDATE and DELETE, scoped to explicit roles.
4. An applicant may see only their own application and may not change reviewer decisions, evidence outcomes, publication status or reviewer notes.
5. A reviewer role must be granted server-side and must not be derived from user-editable profile metadata.
6. Anonymous users may read only the intentionally public provider projection; they receive no application-table permissions.
7. Do not use a service-role/secret key in any browser client. It bypasses RLS.
8. Keep evidence storage private. A private bucket requires storage-object policies; a public bucket exposes files to anyone with the URL.
9. Add audit events for review, evidence, approval, publication, pause, removal and access-sensitive actions.
10. Test both allowed and denied access for anonymous, applicant A, applicant B and reviewer roles. A successful happy-path test alone is insufficient.
11. Implement rate limits, abuse protection, email verification, account recovery and secure reviewer MFA before opening a real application channel.
12. Complete privacy, retention, processor, incident response, backup/restore and service-specific legal reviews before operational use.

## 7. Release gates

| Gate | Required evidence | Status |
|---|---|---|
| Backend selected | This decision record | Complete — provisional |
| Founder-owned account | Account created by founder; no credentials shared in chat | Not started |
| Synthetic database prototype | Schema and sample-only records | Not started |
| RLS test suite | Explicit allow/deny tests for every role and operation | Not started |
| Reviewer access | MFA and role assignment tested | Not started |
| Private file handling | Not in first prototype; separate approval required | Deferred |
| Privacy and retention | Approved notice, lawful basis, schedule and deletion process | Not started |
| Backup and restore | Demonstrated export, off-site backup and restore test | Not started |
| Security review | Access-control, abuse, secrets and incident-response checks | Not started |
| Real applications | All above gates plus monitored operational ownership | **Blocked** |

## 8. Cost control

- Do not activate a paid plan or add-on.
- Do not link a billing account merely to unlock a feature.
- Do not use phone/SMS authentication or paid email services without a separate cost review.
- Keep usage within published free quotas and monitor it.
- If the project pauses, restore it using the provider's documented free-plan process; do not upgrade automatically.
- If production-grade backups, availability or support become necessary and no free option meets the requirement, stop and discuss the trade-off before spending.

## 9. Official sources checked 12 December 2026

- Supabase pricing: https://supabase.com/pricing
- Supabase billing and Free-plan allowances: https://supabase.com/docs/guides/platform/billing-on-supabase
- Supabase Free project pausing: https://supabase.com/docs/guides/platform/free-project-pausing
- Supabase database backups: https://supabase.com/docs/guides/platform/backups
- Supabase Row Level Security: https://supabase.com/docs/guides/database/postgres/row-level-security
- Supabase Storage access control: https://supabase.com/docs/guides/storage/security/access-control
- Firebase pricing plans: https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- Cloudflare Workers limits: https://developers.cloudflare.com/workers/platform/limits/
- Cloudflare D1 free-tier enforcement: https://developers.cloudflare.com/changelog/post/2026-09-01-d1-free-tier-limit-enforcement/

## 10. Decision boundary

This document selects a low-cost prototype path only. It does not create an account, connect a database, establish legal compliance, approve a provider, or authorise the collection of personal information. The founder must create and control any third-party account directly. Never share passwords, API keys or secret tokens in chat.
