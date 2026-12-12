# CICAN CONNECT — Search Taxonomy

**Version:** 1.0  
**Market:** Dublin, Ireland  
**Status:** Client-side prototype; no provider inventory is connected.

## Purpose

This document defines the first public service-search vocabulary. It maps customer wording to the eight launch categories in `SERVICE_TAXONOMY.md`. A match means only that a category is relevant; it does not mean a provider is available.

## Launch categories and searchable terms

| Homepage category | Example search terms |
|---|---|
| Home & property | handyman, small repairs, furniture assembly, property maintenance, locksmith, pest control, window cleaning, gutter cleaning, carpet cleaning, upholstery cleaning, appliance repair, painting, decorating |
| Building & skilled trades | plumbing, plumber, heating, electrician, electrical services, carpentry, joinery, roofing, plastering, tiling, flooring, bricklaying, masonry, bathroom, kitchen, insulation, drainage, leak repair |
| Cleaning & maintenance | domestic cleaning, cleaner, deep cleaning, end-of-tenancy cleaning, office cleaning, commercial cleaning, after-builders cleaning, pressure washing, waste removal, laundry, ironing |
| Moving & transport | removals, house removals, apartment removals, man with a van, furniture delivery, courier, local delivery, storage, vehicle recovery, towing |
| Gardens & outdoor services | garden maintenance, gardener, lawn care, hedge trimming, tree services, landscaping, fencing, gates, decking, paving, driveways |
| Vehicle services | mechanic, garage, vehicle servicing, vehicle repairs, tyres, valeting, detailing, windscreen repair, bicycle repair, bike repair, NCT preparation |
| Business & digital services | accountancy, accountant, bookkeeping, business administration, IT support, computer repair, phone repair, web design, web development, graphic design, business photography, video, marketing, SEO, printing, signage, translation, interpreting |
| Events & creative services | event planning, catering, caterer, photography, photographer, videography, DJ, entertainers, florist, cakes, baking, party hire, equipment hire, musicians, performers, creative workshops |

## Common wording aliases

The prototype recognises selected common queries and maps them to the launch vocabulary:

- sparky → electrician
- plumber / plumbing → plumbing and heating
- roofer → roofing
- cleaner / cleaning → domestic cleaning
- movers / removal / man with a van → house removals
- gardener → garden maintenance
- landscaper → landscaping
- mechanic → vehicle services
- garage → vehicle servicing
- accountant → accountancy and bookkeeping
- web designer → web design and development
- photographer → photography
- caterer → catering
- locksmith → locksmiths
- handyman → handyman and small repairs
- painter → painting and decorating
- bike repair → bicycle repair

Matching is case-insensitive, ignores diacritical marks and tolerates partial phrases. Search results identify relevant categories only. They are not listings, availability checks or recommendations.

## Search behaviour and limits

- Empty search prompts the user to enter a service term.
- A matched term highlights relevant category cards and reports the category names.
- A term with no match invites the user to try a broader term or browse the categories.
- Selecting a category card performs a category search.
- The prototype does not yet search provider profiles, postcodes, neighbourhoods, distance, opening hours or availability.
- The prototype does not send search terms to a server or store them.

## Dublin geography — future filter

When real providers and their explicitly selected service areas exist, add geographic filtering using Dublin City, Dún Laoghaire–Rathdown, Fingal and South Dublin as broad area groups. Neighbourhoods and postal districts should be searchable aliases, not assumed legal or administrative boundaries. Do not infer a provider's service coverage from its registered office.

## Safety and quality rules

- Do not surface restricted or regulated services as approved merely because a search term matches.
- Before onboarding regulated or safety-critical providers, complete the category-specific evidence and advertising review described in `SERVICE_TAXONOMY.md`.
- Never invent a provider, review, price, location, opening hour, availability or verification result.
- Once a backend exists, validate and normalise search input server-side and apply abuse/rate controls where appropriate.
