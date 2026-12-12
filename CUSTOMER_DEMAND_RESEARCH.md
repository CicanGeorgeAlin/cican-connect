# CICAN CONNECT — Dublin Customer Demand Research Plan

**Version:** 1.0  
**Prepared:** 12 December 2026  
**Market:** Dublin City, Dún Laoghaire–Rathdown, Fingal and South Dublin  
**Status:** Research plan only — no customer survey, tracking form or personal-data collection is live.

## 1. Purpose

Find out what Dublin residents actually need when searching for local services, where their current search journey breaks down, and what information helps them choose a provider confidently.

This plan is designed to test demand before building expensive features. It does not claim that any category is already popular on CICAN CONNECT. The existing homepage search is a category-matching demonstration, not a live provider directory.

## 2. Evidence we can use — and what it does not prove

### Dublin scale

The CSO's Census 2022 housing profile reports the following population and housing-stock figures across Dublin's four local authority areas:

| Area | Population (2022) | Housing stock (2022) |
|---|---:|---:|
| Dublin City | 592,713 | 250,632 |
| Dún Laoghaire–Rathdown | 233,860 | 93,257 |
| Fingal | 330,506 | 115,358 |
| South Dublin | 301,075 | 106,074 |

Source: CSO, Census of Population 2022 Profile 2 — Housing in Ireland. These are baseline population and housing figures, not a measure of service searches, unmet demand, provider availability or willingness to use CICAN CONNECT.

### Consumer-protection signals

The CCPC's 2025 Helpline Report says it received 42,791 consumer contacts nationally. It reports 2,838 contacts about home building or improvements, up 12% on 2024, and 5,827 contacts about vehicles. These figures describe people who contacted the CCPC about problems; they are not Dublin-only, market-size or service-demand statistics.

The CCPC's August 2026 update reports 22,724 helpline contacts in the first half of 2026 and identifies vehicles and transport, utilities and fuel, and homebuilding and improvements among the top sectors. Again, complaint volume is a consumer-protection signal, not proof of purchase intent.

**Research rule:** use public statistics to decide what questions to investigate, never to claim that a service category is “most searched” or “most needed” unless a valid demand dataset supports that statement.

## 3. Initial demand hypotheses to test

These are hypotheses for customer interviews, not measured rankings.

| Hypothesis cohort | Example customer jobs | What to learn |
|---|---|---|
| Home repairs and skilled trades | Find a plumber, electrician, handyman, painter or roofer | Urgency, trust, written quotes, authorisation checks |
| Cleaning and property upkeep | Regular cleaning, deep clean, end-of-tenancy clean, window/gutter cleaning | Frequency, price format, availability and scope |
| Moving and transport | Man with a van, house removals, furniture delivery | Area coverage, timing, insurance questions, quote comparison |
| Gardens and outdoor work | Lawn care, hedge trimming, garden tidy-up, fencing | Seasonal patterns, job size, waste handling |
| Vehicle services | Mechanic, tyres, servicing, recovery, bicycle repair | Proximity, opening hours, appointment needs, price transparency |
| Business and digital help | Accountancy, IT support, web design, photography | Credentials, portfolio, business-to-business needs |
| Events and creative services | Catering, photographer, DJ, florist, party hire | Lead time, packages, date availability, deposits |

Do not choose launch priorities based on intuition alone. Score each category after customer and provider research.

## 4. Who to speak with

For an initial discovery round, aim for **30 voluntary customer conversations** as a proposed research target:

- 8 residents in Dublin City.
- 7 residents in Dún Laoghaire–Rathdown.
- 8 residents in Fingal.
- 7 residents in South Dublin.

Try to include a mix of:
- renters and homeowners;
- people living alone and in shared or family households;
- people who have recently hired a local service and people who have tried but not hired;
- different age groups and levels of digital confidence.

These are recruitment goals, not a statistically representative sample. Do not collect age, household, income or other demographic details unless they are genuinely needed, proportionate, optional and covered by an approved privacy process. Broad, voluntary descriptions are usually enough.

## 5. Customer interview script

Aim for 10–15 minutes. Ask about real past behaviour, not whether someone likes the idea of a new app.

1. When did you last need to find a local service in Dublin?
2. What service were you looking for?
3. What did you do first—search engine, recommendation, directory, social group, local shop or something else?
4. What exact words did you search or ask for?
5. How many providers did you consider or contact?
6. What made you trust or reject a provider?
7. What information was missing or difficult to compare?
8. Did you receive a fixed price, from-price, estimate or quote? Was it clear what was included?
9. What was frustrating: no replies, unclear prices, distance, availability, evidence, reviews, or something else?
10. Did you eventually hire someone? If not, why not?
11. What would a local directory need to show before you would use it?
12. What would make you avoid it?
13. Would you prefer to contact a provider directly, send one enquiry to several providers, or choose after comparing profiles? Why?
14. What is one thing that would make finding local services easier?

### Neutral follow-up prompts
- “Can you talk me through what happened?”
- “What did you do next?”
- “What made that difficult?”
- “Was that a one-off or does it happen often?”
- “What would have helped at that exact point?”

Avoid leading questions such as “Wouldn't it be great if there was one website for everything?” Compliments and hypothetical interest are weaker evidence than recent behaviour and actual attempts to hire.

## 6. What to record

Use a neutral code such as CUS-001 and the existing [Provider Research Log](PROVIDER_RESEARCH_LOG.md) only as a structural example; customer findings should be kept in a separate customer-research record.

Record only:
- neutral interview code and date;
- broad local authority area (not home address or Eircode);
- service category and customer job;
- discovery channel used;
- whether a provider was contacted or hired;
- non-identifying pain-point themes;
- information the customer wanted to compare;
- preferred contact model and reasons;
- feature requests and objections.

Do not record names, phone numbers, email addresses, exact addresses, Eircodes, account identifiers, screenshots of private conversations, invoices, health details or other sensitive information in a public repository. Do not publish identifiable quotations without explicit permission. Do not ask for provider or customer documents.

If later research requires contact details, recordings, survey responses or other identifiable information, first create and approve a privacy notice, lawful-basis assessment, data minimisation plan, retention/deletion schedule, access controls and a secure storage process. Do not use this Markdown file as a database.

## 7. Optional survey — only after privacy readiness

A short survey may help check whether interview themes recur, but it should not be launched until there is a real monitored contact route and approved privacy information.

Suggested anonymous questions:
- Which service did you last need?
- Which Dublin local authority area was the service needed in?
- How did you search?
- Did you find a suitable provider?
- What was the biggest obstacle?
- Which information mattered most: price, service details, area, availability, evidence, reviews or response time?
- Which contact method would you prefer?
- Optional free-text: “What should a Dublin local services directory do better?”

Keep it short, optional and anonymous where possible. Do not ask for contact details just to complete the survey. Avoid collecting precise location, sensitive data or unnecessary demographics. Do not incentivise answers in a way that distorts responses.

## 8. Search-demand research

Use public, aggregate and permissioned sources only:

1. **Google Search Console:** once the site has sufficient impressions, inspect aggregate query and landing-page performance. Do not treat low-volume or suppressed queries as zero demand.
2. **Search autocomplete and public trend tools:** use as qualitative idea generation only; suggestions are not reliable volume estimates.
3. **Website analytics:** if introduced, choose privacy-conscious, minimised measurement and disclose it appropriately. The current prototype does not send search terms to a server or store them.
4. **Customer wording:** capture exact non-identifying service phrases from interviews; add aliases only after checking that they map to the right service.
5. **Competitor gaps:** compare the customer journey and information quality, not just how many categories a competitor lists.

Never scrape private groups, harvest personal data, buy contact lists or attempt to identify individual searchers.

## 9. Category prioritisation scorecard

After the first 30 conversations, score each category from 1–5 using documented evidence:

| Criterion | Weight | Scoring question |
|---|---:|---|
| Recent customer need | 25% | How often did interviewees describe a recent real need? |
| Search difficulty | 20% | How hard was it to find a suitable provider? |
| Information gap | 15% | Was price, scope, coverage or evidence unclear? |
| Provider readiness | 15% | Are genuine providers interested and able to participate? |
| Safe evidence path | 15% | Can the category be listed responsibly with proportionate checks? |
| Pilot simplicity | 10% | Can the first customer journey be delivered without complex booking or payment features? |

Weighted score = sum of (criterion score ÷ 5 × criterion weight). Document the reason behind each score. A category with high apparent demand but no safe provider-evidence process should not automatically be selected.

## 10. Proposed research milestones

| Stage | Proposed target | Decision |
|---|---|---|
| First discovery round | 10 customer conversations across at least 3 local authority areas | Refine interview questions and identify recurring problems |
| Full discovery round | 30 conversations across all 4 local authority areas | Score categories and compare customer/provider insights |
| Search-language review | 30–50 non-identifying service phrases, checked for meaning | Update search aliases and taxonomy |
| Concept test | Show a simple static prototype to 5–8 willing participants | Observe whether people understand categories, trust labels and pricing |
| Pilot readiness review | Customer and provider findings reviewed together | Decide whether to build a secure enquiry workflow |

These are proposed learning targets, not claims about completed research or statistical market validation.

## 11. Go/no-go gates before building customer enquiries

Do not collect customer enquiries until all of the following are ready:

- [ ] Clear purpose and minimum necessary fields.
- [ ] Privacy notice, lawful basis and retention/deletion schedule.
- [ ] Secure storage, encryption in transit and at rest where appropriate, and access controls.
- [ ] Clear explanation of which provider(s) receive an enquiry and why.
- [ ] Customer consent or other valid lawful basis for the actual disclosure and processing.
- [ ] Abuse prevention, spam controls and a monitored support route.
- [ ] Provider response expectations and a customer complaint/correction route.
- [ ] Tested deletion, access and incident-response procedures.

Do not collect a customer's phone number or email address and then silently distribute it to multiple providers. The sharing model must be transparent before submission.

## 12. Sources

- CSO, [Census 2022 Profile 2 — Housing in Ireland: Housing stock](https://www.cso.ie/en/releasesandpublications/ep/p-cpp2/censusofpopulation2022profile2-housinginireland/housingstock/) — population and housing stock by local authority area.
- CCPC, [2025 Consumer Helpline Report update, 13 April 2026](https://www.ccpc.ie/news-and-media/news/article/2026/04/13/ccpc-consumer-helpline-report-2025--online-purchases--home-improvement-issues-and-cars) — national consumer-protection contacts and home-improvement/vehicle issue signals.
- CCPC, [First-half 2026 Helpline Report update, 24 August 2026](https://www.ccpc.ie/news-and-media/news/article/2026/08/24/faulty-goods--second-hand-cars-and-home-improvements-among-top-consumer-concerns-in-new-ccpc-helpline-report) — current national issue categories and consumer follow-up research.

**CICAN CONNECT — DUBLIN, SORTED.**  
Founder: **CICAN GEORGE ALIN**
