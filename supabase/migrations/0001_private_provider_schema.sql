-- CICAN CONNECT — Supabase prototype schema
-- DESIGN SCAFFOLD ONLY. Review before running in any Supabase project.
-- Uses synthetic data only. This migration deliberately exposes no private
-- application tables or applicant CRUD API to anon/authenticated clients.
-- All private writes must later go through a reviewed server-side workflow.

begin;

create schema if not exists private;
revoke all on schema private from public, anon, authenticated, service_role;

create table if not exists private.reviewer_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('reviewer','senior_moderator')),
  assigned_by uuid references auth.users(id),
  assigned_at timestamptz not null default now()
);

-- The only accepted application document versions are set by a trusted server-side
-- operator. Browser-supplied version strings are compared with this active record.
create table if not exists private.active_application_documents (
  config_key text primary key default 'active' check (config_key = 'active'),
  privacy_notice_version text not null check (length(trim(privacy_notice_version)) between 1 and 40),
  provider_terms_version text not null check (length(trim(provider_terms_version)) between 1 and 40),
  updated_at timestamptz not null default now()
);

-- Active reviewer policy version is maintained by the database owner.
create table if not exists private.active_review_policy (
  config_key text primary key default 'active' check (config_key = 'active'),
  policy_version text not null check (length(trim(policy_version)) between 1 and 40),
  updated_at timestamptz not null default now()
);

create table if not exists private.provider_applications (
  id uuid primary key default gen_random_uuid(),
  applicant_user_id uuid not null references auth.users(id) on delete restrict,
  business_name text not null check (length(trim(business_name)) between 1 and 160),
  business_type text not null check (business_type in ('sole_trader','partnership','company','other')),
  applicant_role text not null check (length(trim(applicant_role)) between 1 and 120),
  private_contact_email text not null,
  application_status text not null default 'draft'
    check (application_status in ('draft','submitted','under_review','needs_information','approved_limited','declined','withdrawn')),
  privacy_notice_version text,
  provider_terms_version text,
  privacy_notice_acknowledged_at timestamptz,
  provider_terms_accepted_at timestamptz,
  accuracy_confirmed_at timestamptz,
  submitted_at timestamptz,
  decision_at timestamptz,
  decision_reason_code text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists provider_applications_applicant_idx
  on private.provider_applications(applicant_user_id);
create index if not exists provider_applications_status_idx
  on private.provider_applications(application_status);

create table if not exists private.business_profiles (
  id uuid primary key default gen_random_uuid(),
  application_id uuid not null unique references private.provider_applications(id) on delete restrict,
  business_name text not null,
  public_display_name text not null,
  description text,
  website_url text,
  profile_status text not null default 'unpublished'
    check (profile_status in ('unpublished','published','paused','suspended','removed')),
  publication_approved_at timestamptz,
  published_at timestamptz,
  provider_publication_confirmed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists private.service_offerings (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references private.business_profiles(id) on delete restrict,
  taxonomy_service_id text not null,
  provider_description text,
  exclusions text,
  price_type text check (price_type in ('fixed','from','estimate','quote_required')),
  price_amount numeric(12,2) check (price_amount is null or price_amount >= 0),
  price_currency text not null default 'EUR' check (price_currency = 'EUR'),
  price_unit text,
  price_inclusions text,
  price_exclusions text,
  price_updated_at timestamptz,
  approval_status text not null default 'pending'
    check (approval_status in ('pending','approved','restricted','rejected','withdrawn')),
  approved_scope text,
  reviewer_id uuid references auth.users(id),
  decision_at timestamptz,
  unique (business_id, taxonomy_service_id),
  constraint service_price_amount_required check (
    price_type is null or price_type = 'quote_required' or price_amount is not null
  )
);

create table if not exists private.service_areas (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references private.business_profiles(id) on delete restrict,
  area_id text not null,
  area_type text not null check (area_type in ('locality','postal_district','local_authority')),
  provider_confirmed_at timestamptz,
  approval_status text not null default 'pending'
    check (approval_status in ('pending','approved','rejected','withdrawn')),
  unique (business_id, area_id, area_type)
);

create table if not exists private.claim_checks (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references private.business_profiles(id) on delete restrict,
  service_offering_id uuid references private.service_offerings(id) on delete restrict,
  claim_type text not null,
  evidence_type text not null,
  issuer_or_source text,
  evidence_reference_redacted text,
  status text not null default 'awaiting_evidence'
    check (status in ('awaiting_evidence','submitted_not_reviewed','reviewed_supports_claim','unable_to_confirm','expired','withdrawn','rejected')),
  scope_statement text,
  source_checked text,
  checked_at timestamptz,
  reviewer_id uuid references auth.users(id),
  recheck_due_at timestamptz,
  public_label text,
  public_explanation text,
  created_at timestamptz not null default now()
);

create table if not exists private.review_events (
  id bigint generated always as identity primary key,
  entity_type text not null,
  entity_id uuid not null,
  event_type text not null,
  previous_status text,
  new_status text,
  actor_id uuid references auth.users(id),
  occurred_at timestamptz not null default now(),
  reason_code text,
  policy_version text,
  metadata_minimised jsonb not null default '{}'::jsonb
);

create index if not exists review_events_entity_idx
  on private.review_events(entity_type, entity_id, occurred_at desc);

-- Private schema is intentionally unavailable to browser roles.
-- RLS is also enabled as defence in depth; no anon/authenticated policies exist.
do $$
declare t text;
begin
  foreach t in array array[
    'reviewer_roles','active_application_documents','active_review_policy','provider_applications','business_profiles',
    'service_offerings','service_areas','claim_checks','review_events'
  ] loop
    execute format('alter table private.%I enable row level security', t);
    execute format('alter table private.%I force row level security', t);
    -- No browser or service role receives direct access to private records.
    -- Reviewed SECURITY DEFINER workflows execute as the database owner.
    execute format('revoke all on table private.%I from public, anon, authenticated, service_role', t);
  end loop;
end $$;

revoke all on sequence private.review_events_id_seq from public, anon, authenticated, service_role;

-- Public projection contains only provider-approved display fields.
-- Never copy applicant contacts, evidence files, reviewer notes or case data here.
create table if not exists public.provider_directory (
  provider_id uuid primary key default gen_random_uuid(),
  public_slug text not null unique,
  display_name text not null,
  description text,
  approved_services jsonb not null default '[]'::jsonb,
  approved_areas jsonb not null default '[]'::jsonb,
  public_contact jsonb,
  price_information jsonb,
  evidence_labels jsonb not null default '[]'::jsonb,
  provider_publication_confirmed_at timestamptz not null,
  published_at timestamptz not null default now(),
  last_updated_at timestamptz not null default now(),
  constraint directory_services_array check (jsonb_typeof(approved_services) = 'array'),
  constraint directory_areas_array check (jsonb_typeof(approved_areas) = 'array'),
  constraint directory_evidence_array check (jsonb_typeof(evidence_labels) = 'array')
);

alter table public.provider_directory enable row level security;
alter table public.provider_directory force row level security;
revoke all on table public.provider_directory from public, anon, authenticated;
grant select on table public.provider_directory to anon, authenticated;
revoke all on table public.provider_directory from service_role;
grant select on table public.provider_directory to service_role;
drop policy if exists provider_directory_public_read on public.provider_directory;
create policy provider_directory_public_read
  on public.provider_directory
  for select
  to anon, authenticated
  using (true);

comment on schema private is
  'CICAN CONNECT private application/review data. No browser-role access; server-side operations only.';
comment on table public.provider_directory is
  'Curated public projection only. Never store private applicant or reviewer data here.';

commit;
