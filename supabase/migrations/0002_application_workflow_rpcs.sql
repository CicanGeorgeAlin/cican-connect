-- CICAN CONNECT — authenticated application/review RPCs
-- Prototype only. Do not apply to a live project until independently reviewed.
-- No service-role key belongs in browser code. Only synthetic accounts/data.

begin;

-- Audit history is append-only, including for privileged application roles.
create or replace function private.prevent_review_event_mutation()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'review_events are append-only';
end;
$$;

revoke all on function private.prevent_review_event_mutation() from public, anon, authenticated;

drop trigger if exists review_events_no_update on private.review_events;
create trigger review_events_no_update
before update or delete on private.review_events
for each row execute function private.prevent_review_event_mutation();

-- Applicant submission is a single authenticated server-side operation.
-- It creates a submitted application; there is no public table write access.
create or replace function public.submit_provider_application(
  p_business_name text,
  p_business_type text,
  p_applicant_role text,
  p_private_contact_email text,
  p_privacy_notice_version text,
  p_provider_terms_version text,
  p_privacy_notice_acknowledged boolean,
  p_provider_terms_accepted boolean,
  p_accuracy_confirmed boolean
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_application_id uuid;
  v_active_privacy_version text;
  v_active_terms_version text;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;
  if p_business_name is null or length(trim(p_business_name)) not between 1 and 160 then
    raise exception 'Business name is required and must be 1–160 characters';
  end if;
  if p_business_type is null or p_business_type not in ('sole_trader','partnership','company','other') then
    raise exception 'Invalid business type';
  end if;
  if p_applicant_role is null or length(trim(p_applicant_role)) not between 1 and 120 then
    raise exception 'Applicant role is required';
  end if;
  if p_private_contact_email is null or length(trim(p_private_contact_email)) > 254
     or p_private_contact_email !~ '^[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+$' then
    raise exception 'A valid private review email is required';
  end if;
  if p_privacy_notice_version is null or length(trim(p_privacy_notice_version)) not between 1 and 40
     or p_provider_terms_version is null or length(trim(p_provider_terms_version)) not between 1 and 40 then
    raise exception 'Current privacy notice and provider terms versions are required';
  end if;
  select privacy_notice_version, provider_terms_version
    into v_active_privacy_version, v_active_terms_version
  from private.active_application_documents
  where config_key = 'active';

  if not found then
    raise exception 'Provider application documents are not configured';
  end if;
  if trim(p_privacy_notice_version) <> v_active_privacy_version
     or trim(p_provider_terms_version) <> v_active_terms_version then
    raise exception 'Privacy notice or provider terms version is not current';
  end if;
  if p_privacy_notice_acknowledged is distinct from true then
    raise exception 'Privacy notice acknowledgement is required';
  end if;
  if p_provider_terms_accepted is distinct from true then
    raise exception 'Provider terms acceptance is required';
  end if;
  if p_accuracy_confirmed is distinct from true then
    raise exception 'Accuracy and authority confirmation is required';
  end if;

  insert into private.provider_applications (
    applicant_user_id, business_name, business_type, applicant_role,
    private_contact_email, application_status, privacy_notice_version,
    provider_terms_version, privacy_notice_acknowledged_at, provider_terms_accepted_at,
    accuracy_confirmed_at, submitted_at
  ) values (
    v_user_id, trim(p_business_name), p_business_type, trim(p_applicant_role),
    lower(trim(p_private_contact_email)), 'submitted', trim(p_privacy_notice_version),
    trim(p_provider_terms_version), now(), now(), now(), now()
  ) returning id into v_application_id;

  insert into private.review_events (
    entity_type, entity_id, event_type, previous_status, new_status,
    actor_id, reason_code, policy_version, metadata_minimised
  ) values (
    'provider_application', v_application_id, 'application_submitted',
    null, 'submitted', v_user_id, 'applicant_submission', trim(p_provider_terms_version),
    jsonb_build_object('business_type', p_business_type)
  );

  return v_application_id;
end;
$$;

-- Reviewer decision operation. Role is read from the private server-managed table.
-- Applicants cannot grant themselves roles, and reviewers cannot approve their own applications.
create or replace function public.review_provider_application(
  p_application_id uuid,
  p_new_status text,
  p_reason_code text,
  p_policy_version text
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_applicant_id uuid;
  v_previous_status text;
  v_active_policy_version text;
begin
  if v_actor_id is null then
    raise exception 'Authentication required';
  end if;
  if not exists (
    select 1 from private.reviewer_roles rr
    where rr.user_id = v_actor_id and rr.role in ('reviewer','senior_moderator')
  ) then
    raise exception 'Reviewer permission required';
  end if;
  if p_new_status is null or p_new_status not in ('under_review','needs_information','approved_limited','declined') then
    raise exception 'Invalid review status';
  end if;
  if p_reason_code is null or length(trim(p_reason_code)) not between 2 and 80 then
    raise exception 'A concise decision reason code is required';
  end if;
  if p_policy_version is null or length(trim(p_policy_version)) not between 1 and 40 then
    raise exception 'Policy version is required';
  end if;
  select policy_version into v_active_policy_version
  from private.active_review_policy
  where config_key = 'active';

  if not found then
    raise exception 'Active review policy is not configured';
  end if;
  if trim(p_policy_version) <> v_active_policy_version then
    raise exception 'Review policy version is not current';
  end if;

  select applicant_user_id, application_status
    into v_applicant_id, v_previous_status
  from private.provider_applications
  where id = p_application_id
  for update;

  if not found then
    raise exception 'Application not found';
  end if;
  if v_applicant_id = v_actor_id then
    raise exception 'Independent review required; reviewers cannot review their own application';
  end if;
  if v_previous_status not in ('submitted','under_review','needs_information') then
    raise exception 'Application is not in a reviewable state';
  end if;

  update private.provider_applications
  set application_status = p_new_status,
      updated_at = now(),
      decision_at = case when p_new_status in ('approved_limited','declined') then now() else decision_at end,
      decision_reason_code = trim(p_reason_code)
  where id = p_application_id;

  insert into private.review_events (
    entity_type, entity_id, event_type, previous_status, new_status,
    actor_id, reason_code, policy_version, metadata_minimised
  ) values (
    'provider_application', p_application_id, 'review_status_changed',
    v_previous_status, p_new_status, v_actor_id, trim(p_reason_code),
    trim(p_policy_version), '{}'::jsonb
  );

  return p_new_status;
end;
$$;

-- Applicant can withdraw only their own application before a final decision.
create or replace function public.withdraw_provider_application(p_application_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_previous_status text;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select application_status
    into v_previous_status
  from private.provider_applications
  where id = p_application_id and applicant_user_id = v_user_id
  for update;

  if not found then
    raise exception 'Application not found';
  end if;
  if v_previous_status not in ('submitted','under_review','needs_information') then
    raise exception 'Application cannot be withdrawn in its current state';
  end if;

  update private.provider_applications
  set application_status = 'withdrawn', updated_at = now()
  where id = p_application_id;

  insert into private.review_events (
    entity_type, entity_id, event_type, previous_status, new_status,
    actor_id, reason_code, metadata_minimised
  ) values (
    'provider_application', p_application_id, 'application_withdrawn',
    v_previous_status, 'withdrawn', v_user_id, 'applicant_withdrawal', '{}'::jsonb
  );

  return 'withdrawn';
end;
$$;

-- Functions are callable only by authenticated users; each performs its own role/ownership check.
revoke all on function public.submit_provider_application(text,text,text,text,text,text,boolean,boolean,boolean) from public, anon;
revoke all on function public.review_provider_application(uuid,text,text,text) from public, anon;
revoke all on function public.withdraw_provider_application(uuid) from public, anon;
grant execute on function public.submit_provider_application(text,text,text,text,text,text,boolean,boolean,boolean) to authenticated;
grant execute on function public.review_provider_application(uuid,text,text,text) to authenticated;
grant execute on function public.withdraw_provider_application(uuid) to authenticated;

comment on function public.submit_provider_application(text,text,text,text,text,text,boolean,boolean,boolean) is
  'Authenticated provider submission RPC. Stores private application data; prototype only.';
comment on function public.review_provider_application(uuid,text,text,text) is
  'Reviewer-only status decision RPC. Does not publish a public profile.';
comment on function public.withdraw_provider_application(uuid) is
  'Allows an applicant to withdraw only their own reviewable application.';

commit;
