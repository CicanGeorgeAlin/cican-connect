# CICAN CONNECT — Controlled Dublin Service-Area Taxonomy

**Version:** 1.0  
**Market:** Dublin, Ireland  
**Source:** The four broad local-authority areas named in `SERVICE_TAXONOMY.md`.

## Controlled identifiers

| Stable identifier | Display name | Area type |
|---|---|---|
| `dublin_city` | Dublin City | `local_authority` |
| `dun_laoghaire_rathdown` | Dún Laoghaire–Rathdown | `local_authority` |
| `fingal` | Fingal | `local_authority` |
| `south_dublin` | South Dublin | `local_authority` |

These are broad geographic filters, not proof that a provider serves an area. A provider must explicitly declare each area, and each declaration remains private and pending until independently reviewed.

## Boundaries

- Do not infer coverage from a business address, registered office, IP address or a broad “Dublin” label.
- Neighbourhoods and postal districts are not enabled as provider-selectable identifiers in this migration.
- Do not treat these identifiers as a claim about exact administrative boundary geometry.
- Adding an area to this controlled vocabulary does not create a provider listing or approve service coverage.
- New area identifiers require a documented source and a reviewed migration.

## Implementation

Migration `0011_controlled_dublin_service_areas.sql` creates a private lookup table and a foreign-key constraint on `private.service_areas`. Browser roles receive no direct access to the lookup or provider records. The migration does not add a provider-facing write interface.
