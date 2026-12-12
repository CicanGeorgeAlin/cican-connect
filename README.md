# CICAN CONNECT

**DUBLIN, SORTED.** A free-to-explore, evidence-led local services discovery platform.

Founder: CICAN GEORGE ALIN  
Launch market: Dublin, Ireland  
Hosting target: GitHub Pages  
Repository: https://github.com/CicanGeorgeAlin/cican-connect

## Project principles
- Free customer access and transparent provider terms.
- No fabricated providers, reviews, credentials or verification claims.
- Distinguish identity, qualifications, insurance and customer feedback.
- Clear pricing labels: fixed, from-price, estimate or quote required.
- Privacy-by-design and data minimisation.
- Accessible, mobile-first, lightweight progressive enhancement.

## Current release
The static homepage introduces the Irish-inspired brand, eight launch service families, trust principles and client-side service-term search. The category search was syntax-checked and exercised against 13 sample queries, including common aliases. It intentionally does not display invented provider profiles or claim checks that have not occurred.

## Product documents
- [Product specification](PRODUCT_SPEC.md) — promise, MVP boundaries, trust model, privacy/legal gates and success measures.
- [Dublin service taxonomy](SERVICE_TAXONOMY.md) — categories, subcategories, risk gates and supply-acquisition priorities.
- [Search taxonomy](SEARCH_TAXONOMY.md) — customer search terms, common aliases and current prototype search limits.
- [Provider onboarding](PROVIDER_ONBOARDING.md) — free application flow, minimum data, evidence review, moderation and privacy gates.
- [Competitor research](COMPETITOR_RESEARCH.md) — dated public-source desk review of YourPro, FindPro, OnlineTradesmen.ie, StarOfService and IrishServices.ie.
- [Visual design system](DESIGN_SYSTEM.md) — midnight/forest foundation with restrained Irish tricolour accents and CICAN lime actions.

## Roadmap
1. Competitor and product research — desk research and product specification documented; deeper browser-level UX audit remains.
2. Brand, accessibility and UX system — initial responsive homepage committed; formal accessibility testing remains.
3. Searchable Dublin service taxonomy — homepage categories aligned to the eight launch families; client-side service-term matching and common aliases implemented; 13 sample searches passed in a local JavaScript harness; demand validation and real browser/mobile QA remain.
4. Provider onboarding and evidence workflow — process and minimum-data requirements documented; implementation waits for secure backend and privacy/legal review.
5. Secure backend, moderation and privacy controls.
6. Customer enquiries and provider responses.
7. Reviews with anti-manipulation controls.
8. Dublin geographic discovery.
9. PWA installation and offline shell.
10. SEO, structured data and local landing pages.
11. Security, legal and performance testing.
12. Controlled launch and ongoing monitoring.

## Deploy and status
GitHub Pages deployment uses `.github/workflows/pages.yml`. In repository Settings → Pages, set **Build and deployment → Source → GitHub Actions**. The first deployment cannot be created by this connected automation because GitHub blocks it from enabling Pages on the repository; an owner must enable Pages once. Expected URL: https://cicangeorgealin.github.io/cican-connect/.

The repository files are committed on `main`. The Actions workflow has been added and tested; its first deployment currently stops at Pages configuration because the repository Pages site has not been enabled. After the owner selects GitHub Actions in Settings → Pages, a subsequent workflow run can publish the site. Do not treat a successful GitHub commit as proof of a successful public deployment.

## Important
This is an early prototype, not a live transactional marketplace. It currently has no backend, user accounts, provider database, customer enquiry storage, payments or operational verification workflow. Do not collect sensitive personal information or publish provider verification claims until the relevant legal, consent, security and moderation workflows have been implemented and tested.
