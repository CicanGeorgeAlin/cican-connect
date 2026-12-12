# CICAN CONNECT — First MVP Blueprint

**Version:** 1.0  
**Prepared:** 12 December 2026  
**Market:** Dublin, Ireland  
**Status:** Architecture and delivery plan — not a live service, legal approval or implementation of a backend.

## 1. Product decision

Build a small, reliable local-services discovery directory first. Do not start with a full marketplace, booking engine, payment system, chat platform or mobile app.

The first useful release should let a customer:
1. Browse a small number of genuinely approved Dublin providers.
2. Search by service and select a broad Dublin area.
3. Understand each provider's exact service scope, price type and evidence labels.
4. Choose a provider's explicitly approved public contact route.

The first release should let an approved provider request consideration for a listing through a secure, private process, supply only the information needed for review, approve the exact public profile before publication, and request a correction, pause or removal.

The founder/reviewer needs a private way to assess applications, record evidence checks, approve only specific service claims, and handle corrections or complaints.

**No provider inventory exists yet.** The current public homepage is a static prototype with category search only. A category match is not a provider match or availability result.

## 2. First release: included and excluded

### Included in the first working directory

| Feature | Customer value | MVP behaviour |
|---|---|---|
| Service browsing | Understand what can be found | Begin with the three provisional categories: cleaning, routine garden maintenance, and restricted handyman/furniture assembly |
| Service search | Find a relevant category | Search approved service names and reviewed synonyms |
| Dublin area filter | Find providers who serve the customer's area | Broad local-authority / locality selection; provider confirms coverage explicitly |
| Provider profile | Compare real providers | Only approved, provider-approved public fields |
| Price presentation | Understand likely cost | Fixed / from / estimate / quote required, with unit, inclusions, exclusions and last-updated date |
| Evidence labels | Understand what was checked | Narrow labels with scope and check date; no blanket “verified” badge |
| Contact choice | Reach the provider | Display only a public contact route expressly approved by provider |
| Report/correction route | Flag inaccurate information | Monitored route with documented triage and removal process |
| Admin review | Prevent fabricated or unsafe listings | Private approval and evidence review before publication |

### Explicitly excluded from first release

- Customer accounts or sign-in.
- Provider self-service dashboard.
- Public customer enquiry form or multi-provider lead distribution.
- In-platform chat or messaging.
- Booking calendar, appointment confirmation or availability promises.
- Deposits, payments, subscriptions, commissions or paid placement.
- Open customer reviews, star ratings or testimonials.
- Automated provider verification or AI approval.
- Uploading identity, insurance or qualification documents through an unapproved public form.
- Native Android/iOS application.
- Expansion beyond Dublin before the initial pilot is reliable.

These exclusions reduce cost, operational risk and privacy exposure. They can be reconsidered only after the discovery directory works and there is evidence of a genuine need.

## 3. Initial category scope

The first-pilot recommendation remains provisional pending real interviews and provider approval.

### A. Cleaning and maintenance
- Domestic cleaning.
- Deep cleaning.
- End-of-tenancy cleaning.
- Office/small commercial cleaning.
- Window cleaning only with a defined safe scope.

Keep specialist hazardous-material work, pest control and regulated waste collection separate.

### B. Gardens and outdoor services
- Lawn mowing and routine lawn care.
- Weeding and garden tidy-ups.
- Routine planting and maintenance.
- Clearly scoped hedge trimming.

Keep tree surgery/felling, pesticide application, commercial waste collection and specialist structural landscaping separate pending review.

### C. Handyman and furniture assembly
- Flat-pack furniture assembly.
- Clearly scoped minor non-structural repairs.
- Defined basic property-maintenance tasks.
- Limited fitting tasks only where scope and exclusions are clear.

Do not let this category imply authorisation for gas, regulated electrical work, structural alterations, specialist plumbing/heating, roofing or hazardous work.

Painting/decorating remains the first reserve category. Do not activate categories solely because the homepage taxonomy contains them.

## 4. Customer journey

1. **Arrive:** the homepage explains the service, Dublin focus and that only approved profiles are displayed.
2. **Choose:** customer browses a service category or searches a service phrase.
3. **Narrow:** customer selects a broad area or locality. Avoid collecting precise location unless a feature genuinely needs it.
4. **Compare:** customer sees matching provider profiles, coverage, price type, evidence scope and information freshness.
5. **Decide:** customer chooses whether to use the provider's approved public contact route.
6. **Report:** customer can flag a factual error or concern through a monitored route.

The interface must distinguish “No providers currently listed in this category/area” from “no provider exists”; provider-reported information from independently checked evidence; an indicative price from a confirmed job quote; and a service-area statement from a guarantee of availability.

Do not show invented empty-state testimonials, fabricated counts or fake “online now” signals.

## 5. Provider journey

1. Read the provider proposition, terms, privacy notice and evidence explanation.
2. Express interest through a private, secure route once that route is approved and monitored.
3. Submit the minimum necessary business, service, area and contact information.
4. Reviewer checks the applicant's authority to represent the business and the exact service claims.
5. Request additional evidence only where proportionate or legally required.
6. Reviewer records outcome, scope, source, date and recheck trigger.
7. Draft public profile is sent to provider for explicit approval.
8. Only after approval does the profile become public.
9. Provider can request correction, pause or removal through a documented route.

An application is not approval. Provider interest is not consent to publish. A reviewed document is not a guarantee of work quality or insurance coverage.

## 6. Private administration workflow

Required states:

draft → submitted → needs_information → under_review → approved_pending_provider_confirmation → published

Alternative states: rejected, withdrawn, paused, expired, removed.

Every state transition should record application/profile identifier, actor and role, timestamp, previous and new state, reason code and short internal note, and policy version used.

Separate public profile data from private application, contact and evidence data. Restrict reviewer access by role. Do not store private evidence in the public GitHub repository or serve private documents from public URLs.

No approval should be based only on an automated score or AI summary. A named human reviewer owns the decision.

## 7. Data model: minimum public/private split

Use PROVIDER_DATA_MODEL.md as the detailed database-neutral reference. The MVP should keep these logical records separate:

### Public provider profile
- random public profile ID;
- approved display/trading name;
- approved service descriptions and exclusions;
- provider-confirmed service areas;
- approved public contact route;
- price statements with type, unit, conditions and last-updated date;
- approved images and rights/permission record;
- narrowly scoped public evidence labels and check dates;
- publication state and last profile confirmation.

### Private provider/application record
- internal application ID;
- business identity and applicant authority evidence;
- private contact details;
- application and moderation status;
- reviewer notes and correction history;
- provider consent/approval record and timestamps.

### Evidence record
- evidence type and claim it supports;
- source and verification method;
- entity/person matched;
- service, geography and time scope;
- reviewer, check date and expiry/recheck trigger;
- outcome and reason;
- document reference in private storage only, if retention is justified.

### Audit record
- actor, action, record ID, timestamp and reason;
- no unnecessary duplication of sensitive values.

Do not store customer enquiries in this first directory release.

## 8. Architecture and hosting decision

### Current free prototype

Keep the existing static site on GitHub Pages. It is suitable for public information pages, category navigation and client-side search, non-sensitive service taxonomy, design and accessibility iteration, and static smoke tests and deployment.

It is **not** a secure application backend. GitHub Pages does not provide private provider records, authentication, protected document storage, server-side authorisation or a secure admin console.

### Future production architecture

Before collecting identifiable provider information, choose and assess a backend that supports private database records, server-side access control and role separation, secure reviewer authentication, encrypted transport and appropriate at-rest protection, private document storage if genuinely necessary, backups, deletion and retention controls, audit logs and incident response, data export and provider correction/removal, and documented processor terms, hosting region and international transfer assessment where applicable.

A managed database/authentication service may have a free tier, but limits, terms, security features and future charges can change. Do not select or connect a provider until the exact plan and data-processing terms have been checked. Free hosting does not mean zero operational cost or unlimited capacity.

Do not put API keys, service-role credentials, database passwords or private tokens in HTML, JavaScript, GitHub commits or chat. Any required secrets belong in an approved secrets manager and must never be exposed to the browser.

## 9. Privacy, security and legal launch gates

Before any provider application is opened:
- [ ] Define controller identity, purposes and lawful basis.
- [ ] Publish a clear privacy notice and provider terms.
- [ ] Minimise fields and justify every document request.
- [ ] Define retention, deletion, correction and access request procedures.
- [ ] Assess processors, hosting location and international data transfers.
- [ ] Configure reviewer authentication and least-privilege access.
- [ ] Test authorisation server-side; never rely on hidden UI controls.
- [ ] Protect against spam, abuse, file upload risks and common web attacks.
- [ ] Establish a monitored support, complaint and incident route.
- [ ] Complete legal review of provider evidence and category restrictions.
- [ ] Test backup restoration and deletion.
- [ ] Obtain provider approval for every public profile field and image.

Before any customer enquiry form:
- [ ] Explain which provider(s) will receive the enquiry and what data is shared.
- [ ] Choose a valid lawful basis and obtain any required consent.
- [ ] Avoid sending one customer's details to multiple providers without clear disclosure and a valid basis.
- [ ] Define retention and deletion for enquiry data.
- [ ] Add spam controls, access controls and abuse monitoring.
- [ ] Test the full customer data-access and deletion process.

## 10. Accessibility, performance and quality requirements

- Mobile-first layout, readable text and strong contrast.
- Full keyboard access and visible focus.
- Semantic headings, labels and form error messages.
- Screen-reader status updates for search and filters.
- Reduced-motion support.
- No essential function dependent on animation or hover.
- Lightweight images with descriptive alternative text.
- No unnecessary third-party trackers.
- Clear loading, empty, error and success states.
- Test on a real Android phone and desktop browser before launch.

## 11. Delivery stages

| Stage | Deliverable | Release gate |
|---|---|---|
| 0 — Research | Customer/provider interviews; validate initial categories | Real findings recorded without unnecessary personal data |
| 1 — Static directory UI | Category, area and sample profile components using clearly labelled non-production fixtures | No fixture can be mistaken for a real provider |
| 2 — Provider data readiness | Choose backend, privacy model, terms and evidence operations | Legal/privacy/security review approved |
| 3 — Private provider workflow | Application, reviewer queue, evidence states and audit trail | Access-control and deletion tests pass |
| 4 — Public directory | Only explicitly approved real provider profiles | Provider approval and publication audit complete |
| 5 — Customer contact | Direct provider contact route or a carefully designed enquiry path | Privacy, disclosure and abuse controls pass |
| 6 — Pilot | Limited Dublin release and monitored support | Named operational owner and incident process |
| 7 — Improve | Use real usage and feedback to decide whether to add features | Evidence of need, affordability and safe operations |

## 12. Success measures

Measure quality and usefulness, not vanity totals: number of approved, currently confirmed providers by category and area; percentage of profiles with provider-approved service scope and current contact route; percentage of public price statements with a clear type and unit; time to review an application and resolve a correction request; customer ability to find a relevant provider in a chosen area; customer reports of inaccurate or misleading information; provider-reported value and reasons for withdrawal; and security, privacy and moderation incidents.

Do not publish provider counts, response times, satisfaction scores or “success rates” until they are based on a defined, auditable measurement method.

## 13. Founder decisions recorded

- Brand: CICAN CONNECT.
- Tagline: DUBLIN, SORTED.
- Founder: CICAN GEORGE ALIN.
- Launch market: Dublin.
- Hosting for public static pages: GitHub Pages.
- Customer browsing: free.
- Initial provider proposition: free basic listing during the initial launch phase.
- Initial pilot categories: provisional cleaning, routine garden maintenance and restricted handyman/furniture assembly.
- Reserve category: painting and decorating.
- Initial product: discovery directory, not booking/payment marketplace.
- No fabricated providers, reviews, credentials, locations, availability or verification.
- No live applications or enquiry collection until privacy, security, moderation and legal gates are met.

**CICAN CONNECT — DUBLIN, SORTED.**  
Founder: **CICAN GEORGE ALIN**
