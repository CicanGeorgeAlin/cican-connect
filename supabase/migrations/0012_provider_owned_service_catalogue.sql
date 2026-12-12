-- CICAN CONNECT — controlled provider services and owner-managed catalogue
-- Prototype only. Provider declarations remain private and pending; this never publishes.
begin;

create table if not exists private.service_taxonomy (
  taxonomy_service_id text primary key,
  category_id text not null,
  category_name text not null,
  display_name text not null,
  is_active boolean not null default true,
  unique (taxonomy_service_id, category_id),
  check (taxonomy_service_id ~ '^[a-z0-9_]+$'),
  check (category_id ~ '^[a-z0-9_]+$'),
  check (length(trim(display_name)) between 1 and 120)
);

insert into private.service_taxonomy(taxonomy_service_id,category_id,category_name,display_name) values
('handyman_small_repairs','home_property','Home and property','Handyman and small repairs'),
('furniture_assembly','home_property','Home and property','Furniture assembly'),
('property_maintenance','home_property','Home and property','Property maintenance'),
('locksmiths','home_property','Home and property','Locksmiths'),
('pest_control','home_property','Home and property','Pest control'),
('window_gutter_cleaning','home_property','Home and property','Window and gutter cleaning'),
('carpet_upholstery_cleaning','home_property','Home and property','Carpet and upholstery cleaning'),
('appliance_repair','home_property','Home and property','Appliance repair'),
('painting_decorating','home_property','Home and property','Painting and decorating'),
('property_management_support','home_property','Home and property','Property management support'),
('plumbing_heating','building_trades','Building and skilled trades','Plumbing and heating'),
('electrical_services','building_trades','Building and skilled trades','Electrical services'),
('carpentry_joinery','building_trades','Building and skilled trades','Carpentry and joinery'),
('roofing_repairs','building_trades','Building and skilled trades','Roofing and roof repairs'),
('plastering','building_trades','Building and skilled trades','Plastering'),
('tiling_flooring','building_trades','Building and skilled trades','Tiling and flooring'),
('bricklaying_masonry','building_trades','Building and skilled trades','Bricklaying and masonry'),
('bathrooms_kitchens','building_trades','Building and skilled trades','Bathrooms and kitchens'),
('windows_doors','building_trades','Building and skilled trades','Windows and doors'),
('insulation_energy_upgrades','building_trades','Building and skilled trades','Insulation and energy upgrades'),
('drainage_leak_services','building_trades','Building and skilled trades','Drainage and leak services'),
('domestic_cleaning','cleaning_maintenance','Cleaning and maintenance','Domestic cleaning'),
('deep_cleaning','cleaning_maintenance','Cleaning and maintenance','Deep cleaning'),
('end_of_tenancy_cleaning','cleaning_maintenance','Cleaning and maintenance','End-of-tenancy cleaning'),
('office_commercial_cleaning','cleaning_maintenance','Cleaning and maintenance','Office and commercial cleaning'),
('after_builders_cleaning','cleaning_maintenance','Cleaning and maintenance','After-builders cleaning'),
('pressure_washing','cleaning_maintenance','Cleaning and maintenance','Pressure washing'),
('waste_removal','cleaning_maintenance','Cleaning and maintenance','Waste removal'),
('laundry_ironing','cleaning_maintenance','Cleaning and maintenance','Laundry and ironing'),
('house_apartment_removals','moving_transport','Moving and transport','House and apartment removals'),
('man_with_a_van','moving_transport','Moving and transport','Man with a van'),
('furniture_delivery','moving_transport','Moving and transport','Furniture delivery'),
('courier_local_delivery','moving_transport','Moving and transport','Courier and local delivery'),
('storage','moving_transport','Moving and transport','Storage'),
('vehicle_recovery_towing','moving_transport','Moving and transport','Vehicle recovery and towing'),
('passenger_transport','moving_transport','Moving and transport','Passenger transport'),
('garden_maintenance','gardens_outdoors','Gardens and outdoor services','Garden maintenance'),
('lawn_care','gardens_outdoors','Gardens and outdoor services','Lawn care'),
('hedge_trimming','gardens_outdoors','Gardens and outdoor services','Hedge trimming'),
('tree_services','gardens_outdoors','Gardens and outdoor services','Tree services'),
('landscaping','gardens_outdoors','Gardens and outdoor services','Landscaping'),
('fencing_gates','gardens_outdoors','Gardens and outdoor services','Fencing and gates'),
('decking_paving','gardens_outdoors','Gardens and outdoor services','Decking and paving'),
('driveways','gardens_outdoors','Gardens and outdoor services','Driveways'),
('outdoor_pressure_washing','gardens_outdoors','Gardens and outdoor services','Outdoor pressure washing'),
('mechanics_garages','vehicle_services','Vehicle services','Mechanics and garages'),
('vehicle_servicing_repairs','vehicle_services','Vehicle services','Vehicle servicing and repairs'),
('tyres','vehicle_services','Vehicle services','Tyres'),
('car_valeting_detailing','vehicle_services','Vehicle services','Car valeting and detailing'),
('mobile_vehicle_cleaning','vehicle_services','Vehicle services','Mobile vehicle cleaning'),
('windscreen_repair','vehicle_services','Vehicle services','Windscreen repair'),
('bicycle_repair','vehicle_services','Vehicle services','Bicycle repair'),
('nct_preparation','vehicle_services','Vehicle services','NCT preparation'),
('accountancy_bookkeeping','business_digital','Business and digital services','Accountancy and bookkeeping'),
('business_administration','business_digital','Business and digital services','Business administration'),
('it_support','business_digital','Business and digital services','IT support'),
('computer_phone_repair','business_digital','Business and digital services','Computer and phone repair'),
('web_design_development','business_digital','Business and digital services','Web design and development'),
('graphic_design','business_digital','Business and digital services','Graphic design'),
('business_photography_video','business_digital','Business and digital services','Photography and video for business'),
('marketing_seo','business_digital','Business and digital services','Marketing and SEO'),
('printing_signage','business_digital','Business and digital services','Printing and signage'),
('translation_interpreting','business_digital','Business and digital services','Translation and interpreting'),
('event_planning','events_creative','Events and creative services','Event planning'),
('catering','events_creative','Events and creative services','Catering'),
('photography','events_creative','Events and creative services','Photography'),
('videography','events_creative','Events and creative services','Videography'),
('djs_entertainers','events_creative','Events and creative services','DJs and entertainers'),
('florists','events_creative','Events and creative services','Florists'),
('cakes_event_baking','events_creative','Events and creative services','Cakes and event baking'),
('party_equipment_hire','events_creative','Events and creative services','Party and equipment hire'),
('musicians_performers','events_creative','Events and creative services','Musicians and performers'),
('creative_workshops','events_creative','Events and creative services','Creative workshops')
on conflict (taxonomy_service_id) do update
set category_id=excluded.category_id, category_name=excluded.category_name,
    display_name=excluded.display_name, is_active=true;

alter table private.service_offerings
  add constraint service_offerings_controlled_taxonomy_fk
  foreign key (taxonomy_service_id)
  references private.service_taxonomy(taxonomy_service_id)
  on update restrict on delete restrict;

alter table private.business_profiles
  add column if not exists catalogue_version integer not null default 1
  check (catalogue_version > 0);

alter table private.service_taxonomy enable row level security;
alter table private.service_taxonomy force row level security;
revoke all on table private.service_taxonomy from public, anon, authenticated, service_role;

create or replace function public.save_own_service_offering(
  p_business_id uuid,
  p_expected_catalogue_version integer,
  p_taxonomy_service_id text,
  p_provider_description text,
  p_exclusions text,
  p_price_type text,
  p_price_amount numeric,
  p_price_unit text,
  p_price_inclusions text,
  p_price_exclusions text
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_application_status text;
  v_profile_status text;
  v_version integer;
  v_new_version integer;
  v_existing private.service_offerings%rowtype;
  v_description text := nullif(trim(p_provider_description),'');
  v_exclusions text := nullif(trim(p_exclusions),'');
  v_unit text := nullif(trim(p_price_unit),'');
  v_inclusions text := nullif(trim(p_price_inclusions),'');
  v_price_exclusions text := nullif(trim(p_price_exclusions),'');
begin
  if v_actor is null then raise exception 'Authentication required'; end if;
  if p_business_id is null or p_expected_catalogue_version is null or p_expected_catalogue_version < 1 then
    raise exception 'A valid business and expected catalogue version are required';
  end if;
  if p_taxonomy_service_id is null or not exists (
    select 1 from private.service_taxonomy
    where taxonomy_service_id=p_taxonomy_service_id and is_active
  ) then raise exception 'Service is not in the active service taxonomy'; end if;
  if p_price_type is null or p_price_type not in ('fixed','from','estimate','quote_required') then
    raise exception 'A supported price type is required';
  end if;
  if p_price_type='quote_required' then
    if p_price_amount is not null or v_unit is not null then
      raise exception 'Quote-required pricing must not include an amount or price unit';
    end if;
  else
    if p_price_amount is null or p_price_amount < 0 then
      raise exception 'A non-negative EUR amount is required for this price type';
    end if;
    if v_unit is null or length(v_unit) > 80 then
      raise exception 'A price unit of 1–80 characters is required';
    end if;
  end if;
  if v_description is not null and length(v_description)>1200 then
    raise exception 'Service description must be 1,200 characters or fewer';
  end if;
  if v_exclusions is not null and length(v_exclusions)>1000 then
    raise exception 'Service exclusions must be 1,000 characters or fewer';
  end if;
  if v_inclusions is not null and length(v_inclusions)>1000 then
    raise exception 'Price inclusions must be 1,000 characters or fewer';
  end if;
  if v_price_exclusions is not null and length(v_price_exclusions)>1000 then
    raise exception 'Price exclusions must be 1,000 characters or fewer';
  end if;

  select pa.application_status,bp.profile_status,bp.catalogue_version
    into v_application_status,v_profile_status,v_version
  from private.business_profiles bp
  join private.provider_applications pa on pa.id=bp.application_id
  where bp.id=p_business_id and pa.applicant_user_id=v_actor
  for update of bp;
  if not found then raise exception 'Provider profile not found'; end if;
  if v_application_status<>'approved_limited' then
    raise exception 'Provider application is not approved for catalogue editing';
  end if;
  if v_profile_status in ('published','suspended','removed') then
    raise exception 'This profile cannot be edited in its current state; contact moderation';
  end if;
  if p_expected_catalogue_version<>v_version then
    raise exception 'Catalogue version has changed; reload before editing';
  end if;

  select * into v_existing from private.service_offerings
  where business_id=p_business_id and taxonomy_service_id=p_taxonomy_service_id
  for update;

  if found and v_existing.provider_description is not distinct from v_description
    and v_existing.exclusions is not distinct from v_exclusions
    and v_existing.price_type is not distinct from p_price_type
    and v_existing.price_amount is not distinct from (case when p_price_type='quote_required' then null else p_price_amount end)
    and v_existing.price_unit is not distinct from v_unit
    and v_existing.price_inclusions is not distinct from v_inclusions
    and v_existing.price_exclusions is not distinct from v_price_exclusions
    and v_existing.approval_status='pending' then
    return v_version;
  end if;

  insert into private.service_offerings(
    business_id,taxonomy_service_id,provider_description,exclusions,
    price_type,price_amount,price_currency,price_unit,price_inclusions,
    price_exclusions,price_updated_at,approval_status,approved_scope,reviewer_id,decision_at
  ) values (
    p_business_id,p_taxonomy_service_id,v_description,v_exclusions,
    p_price_type,case when p_price_type='quote_required' then null else p_price_amount end,
    'EUR',v_unit,v_inclusions,v_price_exclusions,now(),'pending',null,null,null
  )
  on conflict (business_id,taxonomy_service_id) do update
  set provider_description=excluded.provider_description,
      exclusions=excluded.exclusions,
      price_type=excluded.price_type,
      price_amount=excluded.price_amount,
      price_currency='EUR',
      price_unit=excluded.price_unit,
      price_inclusions=excluded.price_inclusions,
      price_exclusions=excluded.price_exclusions,
      price_updated_at=now(),
      approval_status='pending',
      approved_scope=null,
      reviewer_id=null,
      decision_at=null;

  update private.business_profiles
  set catalogue_version=catalogue_version+1,updated_at=now()
  where id=p_business_id returning catalogue_version into v_new_version;

  insert into private.review_events(
    entity_type,entity_id,event_type,actor_id,reason_code,metadata_minimised
  ) values (
    'service_offering',(select id from private.service_offerings
      where business_id=p_business_id and taxonomy_service_id=p_taxonomy_service_id),
    'provider_service_offering_submitted',v_actor,'provider_catalogue_edit',
    jsonb_build_object('taxonomy_service_id',p_taxonomy_service_id,
      'catalogue_version_before',v_version,'catalogue_version_after',v_new_version,
      'approval_status','pending')
  );
  return v_new_version;
end;
$$;

create or replace function public.set_own_service_area(
  p_business_id uuid,
  p_expected_catalogue_version integer,
  p_area_id text,
  p_is_served boolean
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_application_status text;
  v_profile_status text;
  v_version integer;
  v_new_version integer;
  v_area_type text;
  v_existing private.service_areas%rowtype;
  v_action text;
begin
  if v_actor is null then raise exception 'Authentication required'; end if;
  if p_business_id is null or p_expected_catalogue_version is null or p_expected_catalogue_version<1
     or p_area_id is null or p_is_served is null then
    raise exception 'Business, catalogue version, area and explicit selection are required';
  end if;
  select pa.application_status,bp.profile_status,bp.catalogue_version
    into v_application_status,v_profile_status,v_version
  from private.business_profiles bp
  join private.provider_applications pa on pa.id=bp.application_id
  where bp.id=p_business_id and pa.applicant_user_id=v_actor
  for update of bp;
  if not found then raise exception 'Provider profile not found'; end if;
  if v_application_status<>'approved_limited' then
    raise exception 'Provider application is not approved for catalogue editing';
  end if;
  if v_profile_status in ('published','suspended','removed') then
    raise exception 'This profile cannot be edited in its current state; contact moderation';
  end if;
  if p_expected_catalogue_version<>v_version then
    raise exception 'Catalogue version has changed; reload before editing';
  end if;
  select area_type into v_area_type from private.service_area_taxonomy
  where area_id=p_area_id and (is_active or not p_is_served);
  if not found then raise exception 'Service area is not in the active area taxonomy'; end if;

  select * into v_existing from private.service_areas
  where business_id=p_business_id and area_id=p_area_id and area_type=v_area_type
  for update;

  if p_is_served then
    if found and v_existing.approval_status='pending' and v_existing.provider_confirmed_at is not null then
      return v_version;
    end if;
    insert into private.service_areas(
      business_id,area_id,area_type,provider_confirmed_at,approval_status
    ) values (p_business_id,p_area_id,v_area_type,now(),'pending')
    on conflict (business_id,area_id,area_type) do update
    set provider_confirmed_at=now(),approval_status='pending';
    v_action := 'provider_service_area_declared';
  else
    if not found or v_existing.approval_status='withdrawn' then
      return v_version;
    end if;
    update private.service_areas set approval_status='withdrawn'
    where business_id=p_business_id and area_id=p_area_id and area_type=v_area_type;
    v_action := 'provider_service_area_withdrawn';
  end if;

  update private.business_profiles
  set catalogue_version=catalogue_version+1,updated_at=now()
  where id=p_business_id returning catalogue_version into v_new_version;

  insert into private.review_events(
    entity_type,entity_id,event_type,actor_id,reason_code,metadata_minimised
  ) values (
    'service_area',(select id from private.service_areas
      where business_id=p_business_id and area_id=p_area_id and area_type=v_area_type),
    v_action,v_actor,'provider_catalogue_edit',
    jsonb_build_object('area_id',p_area_id,'area_type',v_area_type,
      'catalogue_version_before',v_version,'catalogue_version_after',v_new_version,
      'approval_status',case when p_is_served then 'pending' else 'withdrawn' end)
  );
  return v_new_version;
end;
$$;

revoke all on function public.save_own_service_offering(uuid,integer,text,text,text,text,numeric,text,text,text)
  from public,anon,service_role;
revoke all on function public.set_own_service_area(uuid,integer,text,boolean)
  from public,anon,service_role;
grant execute on function public.save_own_service_offering(uuid,integer,text,text,text,text,numeric,text,text,text)
  to authenticated;
grant execute on function public.set_own_service_area(uuid,integer,text,boolean)
  to authenticated;

comment on table private.service_taxonomy is
  'Controlled active launch service vocabulary. Does not imply provider supply or approval.';
comment on function public.save_own_service_offering(uuid,integer,text,text,text,text,numeric,text,text,text) is
  'Owner-scoped, version-checked service declaration. Every new or materially changed offering is pending and private; never publishes.';
comment on function public.set_own_service_area(uuid,integer,text,boolean) is
  'Owner-scoped, version-checked explicit area declaration/withdrawal. Declarations remain pending; never publishes.';

commit;
