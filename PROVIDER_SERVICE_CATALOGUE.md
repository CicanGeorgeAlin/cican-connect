# CICAN CONNECT — Controlled Provider Service Catalogue

**Version:** 1.0  
**Market:** Dublin, Ireland  
**Source:** The 73 launch services listed in `SERVICE_TAXONOMY.md`.

These identifiers provide stable machine keys for provider declarations. They do not imply that any provider exists, offers a service, has passed checks, or is approved. Later-expansion categories are intentionally excluded.

## Home and property

| Stable service ID | Service |
|---|---|
| `handyman_small_repairs` | Handyman and small repairs |
| `furniture_assembly` | Furniture assembly |
| `property_maintenance` | Property maintenance |
| `locksmiths` | Locksmiths |
| `pest_control` | Pest control |
| `window_gutter_cleaning` | Window and gutter cleaning |
| `carpet_upholstery_cleaning` | Carpet and upholstery cleaning |
| `appliance_repair` | Appliance repair |
| `painting_decorating` | Painting and decorating |
| `property_management_support` | Property management support |

## Building and skilled trades

| Stable service ID | Service |
|---|---|
| `plumbing_heating` | Plumbing and heating |
| `electrical_services` | Electrical services |
| `carpentry_joinery` | Carpentry and joinery |
| `roofing_repairs` | Roofing and roof repairs |
| `plastering` | Plastering |
| `tiling_flooring` | Tiling and flooring |
| `bricklaying_masonry` | Bricklaying and masonry |
| `bathrooms_kitchens` | Bathrooms and kitchens |
| `windows_doors` | Windows and doors |
| `insulation_energy_upgrades` | Insulation and energy upgrades |
| `drainage_leak_services` | Drainage and leak services |

## Cleaning and maintenance

| Stable service ID | Service |
|---|---|
| `domestic_cleaning` | Domestic cleaning |
| `deep_cleaning` | Deep cleaning |
| `end_of_tenancy_cleaning` | End-of-tenancy cleaning |
| `office_commercial_cleaning` | Office and commercial cleaning |
| `after_builders_cleaning` | After-builders cleaning |
| `pressure_washing` | Pressure washing |
| `waste_removal` | Waste removal |
| `laundry_ironing` | Laundry and ironing |

## Moving and transport

| Stable service ID | Service |
|---|---|
| `house_apartment_removals` | House and apartment removals |
| `man_with_a_van` | Man with a van |
| `furniture_delivery` | Furniture delivery |
| `courier_local_delivery` | Courier and local delivery |
| `storage` | Storage |
| `vehicle_recovery_towing` | Vehicle recovery and towing |
| `passenger_transport` | Passenger transport |

## Gardens and outdoor services

| Stable service ID | Service |
|---|---|
| `garden_maintenance` | Garden maintenance |
| `lawn_care` | Lawn care |
| `hedge_trimming` | Hedge trimming |
| `tree_services` | Tree services |
| `landscaping` | Landscaping |
| `fencing_gates` | Fencing and gates |
| `decking_paving` | Decking and paving |
| `driveways` | Driveways |
| `outdoor_pressure_washing` | Outdoor pressure washing |

## Vehicle services

| Stable service ID | Service |
|---|---|
| `mechanics_garages` | Mechanics and garages |
| `vehicle_servicing_repairs` | Vehicle servicing and repairs |
| `tyres` | Tyres |
| `car_valeting_detailing` | Car valeting and detailing |
| `mobile_vehicle_cleaning` | Mobile vehicle cleaning |
| `windscreen_repair` | Windscreen repair |
| `bicycle_repair` | Bicycle repair |
| `nct_preparation` | NCT preparation |

## Business and digital services

| Stable service ID | Service |
|---|---|
| `accountancy_bookkeeping` | Accountancy and bookkeeping |
| `business_administration` | Business administration |
| `it_support` | IT support |
| `computer_phone_repair` | Computer and phone repair |
| `web_design_development` | Web design and development |
| `graphic_design` | Graphic design |
| `business_photography_video` | Photography and video for business |
| `marketing_seo` | Marketing and SEO |
| `printing_signage` | Printing and signage |
| `translation_interpreting` | Translation and interpreting |

## Events and creative services

| Stable service ID | Service |
|---|---|
| `event_planning` | Event planning |
| `catering` | Catering |
| `photography` | Photography |
| `videography` | Videography |
| `djs_entertainers` | DJs and entertainers |
| `florists` | Florists |
| `cakes_event_baking` | Cakes and event baking |
| `party_equipment_hire` | Party and equipment hire |
| `musicians_performers` | Musicians and performers |
| `creative_workshops` | Creative workshops |

## Provider declaration and review rules

- A provider can declare only an active service ID from this controlled registry.
- Provider descriptions, exclusions and pricing are private submission data until separately reviewed.
- Pricing types are `fixed`, `from`, `estimate` and `quote_required`; numeric amounts are EUR and require an explicit unit. `quote_required` must not include an amount or unit.
- Every new or materially resubmitted offering is marked `pending`; a provider cannot set reviewer, approval scope or decision fields.
- Safety-critical, regulated and professional services retain their separate evidence and advertising gates in `SERVICE_TAXONOMY.md` and `PROVIDER_EVIDENCE_MATRIX.md`.
- Service availability and provider coverage are never inferred from this taxonomy.

Migration `0012_provider_owned_service_catalogue.sql` creates the private lookup, binds service offerings to controlled identifiers, adds catalogue versioning, and provides owner-scoped RPCs for service declarations and explicit area declarations/withdrawals. It does not publish listings or expose direct table access.

The [interactive provider service editor preview](provider-service-editor-preview.html) demonstrates the 73 choices, per-service description and pricing fields, and explicit area selection. It is local-only, stores draft state only in page memory, and does not submit or transmit data.
