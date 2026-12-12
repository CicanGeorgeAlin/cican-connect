-- CICAN CONNECT — version-specific provider publication confirmation
-- Prototype safeguard only. Confirmation is NOT reviewer approval and never publishes a profile.
begin;

alter table private.business_profiles
  add column if not exists profile_version integer not null default 1
  check (profile_version > 0);

create table if not exists private.provider_publication_confirmations (
  business_id uuid not null references private.business_profiles(id) on delete restrict,
  profile_version integer not null check (profile_version > 0),
  provider_user_id uuid not null references auth.users(id) on delete restrict,
  confirmed_at timestamptz not null default now(),
  primary key (business_id, profile_version)
);

alter table private.provider_publication_confirmations enable row level security;
alter table private.provider_publication_confirmations force row level security;
revoke all on table private.provider_publication_confirmations
  from public, anon, authenticated, service_role;

create or replace function private.bump_business_profile_version()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if row(new.business_name,new.public_display_name,new.description,new.website_url)
     is distinct from
     row(old.business_name,old.public_display_name,old.description,old.website_url) then
    new.profile_version := old.profile_version + 1;
  end if;
  return new;
end;
$$;

drop trigger if exists business_profile_version_bump on private.business_profiles;
create trigger business_profile_version_bump
before update on private.business_profiles
for each row execute function private.bump_business_profile_version();

create or replace function public.confirm_provider_profile_for_publication(
  p_business_id uuid,
  p_profile_version integer
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_application_status text;
  v_profile_version integer;
begin
  if v_actor_id is null then
    raise exception 'Authentication required';
  end if;
  if p_business_id is null or p_profile_version is null or p_profile_version < 1 then
    raise exception 'A valid business and profile version are required';
  end if;

  select pa.application_status,bp.profile_version
    into v_application_status,v_profile_version
  from private.business_profiles bp
  join private.provider_applications pa on pa.id = bp.application_id
  where bp.id = p_business_id
    and pa.applicant_user_id = v_actor_id
  for update of bp;

  if not found then
    raise exception 'Provider profile not found';
  end if;
  if v_application_status <> 'approved_limited' then
    raise exception 'Provider application is not approved for profile confirmation';
  end if;
  if p_profile_version <> v_profile_version then
    raise exception 'Profile version has changed; review the current version';
  end if;

  insert into private.provider_publication_confirmations(
    business_id,profile_version,provider_user_id
  ) values (p_business_id,p_profile_version,v_actor_id)
  on conflict (business_id,profile_version) do nothing;

  return 'provider_confirmation_recorded_not_published';
end;
$$;

revoke all on function public.confirm_provider_profile_for_publication(uuid,integer)
  from public, anon, service_role;
grant execute on function public.confirm_provider_profile_for_publication(uuid,integer)
  to authenticated;

comment on table private.provider_publication_confirmations is
  'Private, immutable, version-specific provider intent to request publication. Not reviewer approval and not a public listing.';
comment on function public.confirm_provider_profile_for_publication(uuid,integer) is
  'Records provider confirmation for the exact current profile version only. Never publishes or approves a profile.';

commit;
