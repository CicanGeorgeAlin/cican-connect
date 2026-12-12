-- CICAN CONNECT — authenticated provider-owned profile editing
-- Prototype safeguard only. This RPC edits private profile data; it never publishes.
begin;

create or replace function public.update_own_provider_profile(
  p_business_id uuid,
  p_expected_profile_version integer,
  p_business_name text,
  p_public_display_name text,
  p_description text,
  p_website_url text
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_application_status text;
  v_profile_status text;
  v_current_version integer;
  v_new_version integer;
  v_changed_fields text[] := array[]::text[];
  v_website text := nullif(trim(p_website_url), '');
begin
  if v_actor_id is null then
    raise exception 'Authentication required';
  end if;
  if p_business_id is null or p_expected_profile_version is null
     or p_expected_profile_version < 1 then
    raise exception 'A valid business and expected profile version are required';
  end if;
  if p_business_name is null or length(trim(p_business_name)) not between 1 and 160 then
    raise exception 'Business name must be 1–160 characters';
  end if;
  if p_public_display_name is null
     or length(trim(p_public_display_name)) not between 1 and 100 then
    raise exception 'Public display name must be 1–100 characters';
  end if;
  if p_description is not null and length(trim(p_description)) > 1200 then
    raise exception 'Description must be 1,200 characters or fewer';
  end if;
  if v_website is not null and (
    length(v_website) > 2048
    or v_website !~* '^https://[^[:space:]]+$'
  ) then
    raise exception 'Website must be a valid HTTPS URL';
  end if;

  select pa.application_status,bp.profile_status,bp.profile_version
    into v_application_status,v_profile_status,v_current_version
  from private.business_profiles bp
  join private.provider_applications pa on pa.id = bp.application_id
  where bp.id = p_business_id
    and pa.applicant_user_id = v_actor_id
  for update of bp;

  if not found then
    raise exception 'Provider profile not found';
  end if;
  if v_application_status <> 'approved_limited' then
    raise exception 'Provider application is not approved for profile editing';
  end if;
  if v_profile_status in ('published','suspended','removed') then
    raise exception 'This profile cannot be edited in its current state; contact moderation';
  end if;
  if p_expected_profile_version <> v_current_version then
    raise exception 'Profile version has changed; reload before editing';
  end if;

  if (select business_name from private.business_profiles where id=p_business_id)
       is distinct from trim(p_business_name) then
    v_changed_fields := array_append(v_changed_fields,'business_name');
  end if;
  if (select public_display_name from private.business_profiles where id=p_business_id)
       is distinct from trim(p_public_display_name) then
    v_changed_fields := array_append(v_changed_fields,'public_display_name');
  end if;
  if (select description from private.business_profiles where id=p_business_id)
       is distinct from nullif(trim(p_description),'') then
    v_changed_fields := array_append(v_changed_fields,'description');
  end if;
  if (select website_url from private.business_profiles where id=p_business_id)
       is distinct from v_website then
    v_changed_fields := array_append(v_changed_fields,'website_url');
  end if;

  if cardinality(v_changed_fields) = 0 then
    return v_current_version;
  end if;

  update private.business_profiles
  set business_name=trim(p_business_name),
      public_display_name=trim(p_public_display_name),
      description=nullif(trim(p_description),''),
      website_url=v_website,
      updated_at=now()
  where id=p_business_id
  returning profile_version into v_new_version;

  insert into private.review_events(
    entity_type,entity_id,event_type,previous_status,new_status,
    actor_id,reason_code,metadata_minimised
  ) values (
    'business_profile',p_business_id,'provider_profile_updated',
    v_profile_status,v_profile_status,v_actor_id,'provider_profile_edit',
    jsonb_build_object(
      'profile_version_before',v_current_version,
      'profile_version_after',v_new_version,
      'changed_fields',to_jsonb(v_changed_fields)
    )
  );

  return v_new_version;
end;
$$;

revoke all on function public.update_own_provider_profile(uuid,integer,text,text,text,text)
  from public, anon, service_role;
grant execute on function public.update_own_provider_profile(uuid,integer,text,text,text,text)
  to authenticated;

comment on function public.update_own_provider_profile(uuid,integer,text,text,text,text) is
  'Allows only the owning authenticated applicant with approved_limited status to edit an unpublished/paused profile at its current version. Logs changed field names only. Never publishes a profile.';

commit;
