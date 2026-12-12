# CICAN CONNECT — Product Specification

**Brand:** CICAN CONNECT  
**Tagline:** DUBLIN, SORTED.  
**Founder:** CICAN GEORGE ALIN  
**Initial market:** Dublin, Ireland  
**Status:** Product definition — pre-launch

## 1. Product promise

CICAN CONNECT helps people in Dublin discover and contact local service providers with less uncertainty. It is a discovery and introduction marketplace, not the employer of listed professionals and not a guarantor of work quality, availability, price or outcomes.

**Customer access is free.** Provider participation should also have a genuinely useful free starting option. Any future paid features must be optional, clearly priced and must not purchase a false trust signal or silently distort relevance.

## 2. Principles that are product requirements

1. **Real businesses and people only.** No fabricated profiles, reviews, credentials, locations, photographs or availability.
2. **Evidence-labelled trust.** State exactly what was checked, by whom, when, and when it expires. A paid account is never a verification.
3. **Fair discovery.** Default ranking uses relevance, service fit, location coverage, profile completeness and evidence quality. Payment must not masquerade as quality or verification.
4. **Transparent costs.** Show customer charges (currently none) and any provider charges before commitment. No hidden lead fees, auto-renewals or paid placement presented as organic.
5. **Customer control and privacy.** Do not publish private contact details or share a customer enquiry beyond its stated purpose and disclosed recipients.
6. **Local-first quality.** Start in Dublin and build reliable coverage before expanding.
7. **Accessible and mobile-first.** Clear language, keyboard support, readable contrast, responsive layouts and reduced-motion support.
8. **Evidence before claims.** Public claims about checks, response times, coverage and performance require records that support them.

## 3. Initial customer experience

### Discovery
- Browse service categories without creating an account.
- Search by service and Dublin area.
- View provider profiles with service descriptions, coverage, contact preferences, indicative prices where supplied, photographs and evidence status.
- See when information was last updated.
- Report a listing or request a correction.

### Contact
The first release should use a simple, privacy-conscious enquiry path. Before enabling a form that collects personal information, define the data fields, lawful basis, retention period, access controls, privacy notice and deletion process. Do not expose customer phone numbers or email addresses publicly.

### Reviews
Do not launch open, unmoderated reviews. A review system requires a defensible method to establish a genuine customer-provider interaction, clear moderation rules, right of reply, reporting and anti-manipulation controls. Until then, do not show review scores or testimonials as platform-verified.

## 4. Provider experience

- Free expression of interest / onboarding request.
- Provider submits business identity, contact details, service categories, Dublin coverage and public business links.
- Evidence requests are conditional on the service and applicable Irish rules.
- Each check has a scope, result, reviewer, timestamp and expiry/recheck date.
- Provider can correct profile details and request removal or closure.
- No paid upgrade may convert an unchecked claim into a verified claim.

The current static website is a prototype. It does not yet accept or store provider applications, customer enquiries, payments or accounts.

## 5. Trust and evidence model

Use explicit status labels rather than a single vague “verified” badge:

- **Profile information supplied** — entered by the provider; not independently checked.
- **Business identity checked** — only after the stated identity/business record has actually been checked.
- **Insurance document reviewed** — record insurer/document type and expiry; this does not guarantee coverage for every job.
- **Registration checked** — name the relevant register and date checked (for example, only where the service requires a recognised registration).
- **Qualification evidence reviewed** — state exactly which qualification and what was checked.
- **Customer feedback** — label the collection method and whether the transaction was verified.

A check must never imply more than the evidence supports. Expired or withdrawn evidence must not continue to display as current.

## 6. Dublin launch scope

Start with a curated set of service groups and a small number of genuine providers. Do not launch an empty directory disguised as a populated marketplace. The homepage may show categories and explain that provider onboarding is opening, but must not invent sample businesses or reviews.

Initial category families:
1. Home and property
2. Building and skilled trades
3. Cleaning and maintenance
4. Moving and transport
5. Gardens and outdoor services
6. Vehicle services
7. Business and digital services
8. Events and creative services

Use the separate `SERVICE_TAXONOMY.md` as the working taxonomy. Regulated or safety-critical services require a service-specific evidence checklist before provider approval.

## 7. MVP release boundaries

### Release A — public discovery prototype
- Responsive landing page and category navigation.
- Search across the published taxonomy.
- Honest pre-launch status and provider interest CTA.
- No fabricated provider content.
- Static privacy-conscious pages and contact route only after a real contact channel is confirmed.

### Release B — real directory
- Provider application and moderation workflow.
- Public provider profiles backed by real records.
- Service area and category filtering.
- Report/correction process.
- Evidence records and expiry handling.
- Secure database and role-based access controls.

### Release C — customer enquiries
- Structured enquiry flow with data minimisation.
- Explicit recipient selection/consent model.
- Provider response process and abuse controls.
- Retention, export and deletion workflow.
- Operational moderation and support process.

### Later, only when justified
- Verified transaction reviews.
- Booking and availability.
- Map and distance search.
- Provider dashboards and analytics.
- Optional paid tools, if user demand and operating costs justify them.
- PWA installation and offline shell.

## 8. Ranking and monetisation rules

Initial listings should be free to explore and should not require providers to pay to be considered. If optional paid features are introduced later:
- show sponsored/paid placement distinctly;
- never sell verification, review scores or trust labels;
- publish the ranking factors in plain language;
- provide a useful free listing tier;
- do not sell customer personal data;
- show full prices, VAT treatment, renewal terms and cancellation steps before payment.

## 9. Legal and operational gates before real data collection

This specification is not legal advice. Before launch, obtain an appropriate review of:
- GDPR roles, lawful bases, privacy notice, data minimisation, retention, access/deletion requests and processor agreements;
- security controls, access logging, backups, incident response and breach handling;
- consumer information and clear platform-versus-provider responsibilities;
- Digital Services Act applicability, notice-and-action and trader traceability duties where relevant;
- accessibility obligations;
- Irish rules for each regulated service category, including required registrations and advertising claims.

Do not collect sensitive personal data or launch customer enquiries until these controls are designed and tested.

## 10. Success measures

Measure quality, not vanity:
- number of genuinely approved providers by service and Dublin area;
- percentage of profiles with current, clearly labelled evidence;
- customer search-to-contact completion;
- provider response rate and response time (only from measured data);
- complaint, correction and removal rates;
- stale-profile rate;
- privacy/security incidents;
- customer and provider satisfaction.

Do not publish performance claims until sample size, period and method are disclosed.

## 11. Current implementation status

- Public GitHub repository exists: https://github.com/CicanGeorgeAlin/cican-connect
- Static homepage, README and product, design, competitor and search-taxonomy documents are committed on `main`.
- Homepage service categories match the eight launch families; client-side search matches category terms and selected common aliases.
- Current homepage is a front-end prototype only; it has no live provider records, area filters, availability search or server-side search.
- GitHub Pages is enabled; deployment runs #12 and #13 completed successfully, including publication. The live URL is https://cicangeorgealin.github.io/cican-connect/. Automated static smoke checks have now been added to the deployment workflow; first run result pending.
- No backend, accounts, provider database, enquiry storage, payment system or verification workflow is live.
