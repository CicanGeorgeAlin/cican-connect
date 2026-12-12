-- CICAN CONNECT — reviewer authority hierarchy and trustworthy role audit attribution
-- Prototype only. Synthetic CI identities/data. No live Supabase project.

begin;

alter table private.reviewer_role_events
  add column if not exists actor_identity_source text not null
  default 'database_owner_session_unattributed';

alter table private.reviewer_role_events
  drop constraint if exists reviewer_role_events_actor_identity_source_check;
alter table private.reviewer_role_events
  add constraint reviewer_role_events_actor_identity_source_check
  check (actor_identity_source in ('authenticated_user','database_owner_session_unattributed'));

-- Never infer the acting person from reviewer_roles.assigned_by: that field is
-- writable by the database owner and is not an authenticated identity assertion.
create or replace function private.audit_reviewer_role_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_subject_user_id uuid;
  v_event_type text;
  v_previous_role text;
  v_new_role text;
  v_actor_id uuid := auth.uid();
  v_actor_source text;
begin
  v_actor_source := case
    when v_actor_id is null then 'database_owner_session_unattributed'
    else 'authenticated_user'
  end;

  if tg_op = 'INSERT' then
    v_subject_user_id := new.user_id;
    v_event_type := 'role_assigned';
    v_new_role := new.role;
  elsif tg_op = 'UPDATE' then
    v_subject_user_id := new.user_id;
    v_event_type := 'role_updated';
    v_previous_role := old.role;
    v_new_role := new.role;
  else
    v_subject_user_id := old.user_id;
    v_event_type := 'role_revoked';
    v_previous_role := old.role;
  end if;

  insert into private.reviewer_role_events (
    subject_user_id,event_type,previous_role,new_role,
    actor_id,actor_identity_source,database_session_user
  ) values (
    v_subject_user_id,v_event_type,v_previous_role,v_new_role,
    v_actor_id,v_actor_source,session_user
  );

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;
revoke all on function private.audit_reviewer_role_change() from public, anon, authenticated, service_role;

-- Reviewers may triage cases and request information. Only senior moderators
-- may make final decisions. A reviewer can recommend approval only where a
-- database-owner-configured second review will hold it from final approval.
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
  v_actor_role text;
  v_applicant_id uuid;
  v_previous_status text;
  v_active_policy_version text;
  v_requires_independent boolean := false;
  v_first_approver uuid;
begin
  if v_actor_id is null then raise exception 'Authentication required'; end if;

  select rr.role into v_actor_role
  from private.reviewer_roles rr where rr.user_id = v_actor_id;
  if not found then raise exception 'Reviewer permission required'; end if;

  if p_new_status is null or p_new_status not in (
    'under_review','needs_information','approved_limited','declined'
  ) then raise exception 'Invalid review status'; end if;
  if p_reason_code is null or length(trim(p_reason_code)) not between 2 and 80 then
    raise exception 'A concise decision reason code is required';
  end if;
  if p_policy_version is null or length(trim(p_policy_version)) not between 1 and 40 then
    raise exception 'Policy version is required';
  end if;

  select policy_version into v_active_policy_version
  from private.active_review_policy where config_key = 'active';
  if not found then raise exception 'Active review policy is not configured'; end if;
  if trim(p_policy_version) <> v_active_policy_version then
    raise exception 'Review policy version is not current';
  end if;

  select applicant_user_id,application_status
    into v_applicant_id,v_previous_status
  from private.provider_applications
  where id = p_application_id
  for update;
  if not found then raise exception 'Application not found'; end if;
  if v_applicant_id = v_actor_id then
    raise exception 'Independent review required; reviewers cannot review their own application';
  end if;
  if exists (
    select 1 from private.reviewer_conflicts rc
    where rc.application_id = p_application_id
      and rc.reviewer_user_id = v_actor_id
  ) then
    raise exception 'Declared conflict of interest; reviewer cannot act on this application';
  end if;

  select requires_independent_approval,first_approver_id
    into v_requires_independent,v_first_approver
  from private.application_review_controls
  where application_id = p_application_id
  for update;
  v_requires_independent := coalesce(v_requires_independent,false);

  if v_previous_status = 'pending_independent_review' then
    if v_actor_role <> 'senior_moderator' then
      raise exception 'Senior moderator permission required for final decisions';
    end if;
    if not v_requires_independent or v_first_approver is null then
      raise exception 'Independent review control is incomplete';
    end if;
    if v_first_approver = v_actor_id then
      raise exception 'Second independent reviewer required';
    end if;
    if p_new_status not in ('approved_limited','declined') then
      raise exception 'Independent reviewer must record a final decision';
    end if;

    update private.application_review_controls
    set second_approver_id = v_actor_id,
        second_approved_at = now(),
        second_decision = p_new_status,
        completed_at = now()
    where application_id = p_application_id;

    update private.provider_applications
    set application_status = p_new_status,
        updated_at = now(),
        decision_at = now(),
        decision_reason_code = trim(p_reason_code)
    where id = p_application_id;

    insert into private.review_events(
      entity_type,entity_id,event_type,previous_status,new_status,
      actor_id,reason_code,policy_version,metadata_minimised
    ) values (
      'provider_application',p_application_id,'independent_review_completed',
      v_previous_status,p_new_status,v_actor_id,trim(p_reason_code),
      trim(p_policy_version),jsonb_build_object('first_approver_id',v_first_approver)
    );
    return p_new_status;
  end if;

  if v_previous_status not in ('submitted','under_review','needs_information') then
    raise exception 'Application is not in a reviewable state';
  end if;

  if p_new_status = 'declined' and v_actor_role <> 'senior_moderator' then
    raise exception 'Senior moderator permission required for final decisions';
  end if;

  if p_new_status = 'approved_limited' and not v_requires_independent
     and v_actor_role <> 'senior_moderator' then
    raise exception 'Senior moderator permission required for final decisions';
  end if;

  if v_requires_independent and p_new_status = 'approved_limited' then
    if v_first_approver is not null then
      raise exception 'Independent review is already pending or recorded';
    end if;
    update private.application_review_controls
    set first_approver_id = v_actor_id, first_approved_at = now()
    where application_id = p_application_id;

    update private.provider_applications
    set application_status = 'pending_independent_review',
        updated_at = now(),
        decision_at = null,
        decision_reason_code = trim(p_reason_code)
    where id = p_application_id;

    insert into private.review_events(
      entity_type,entity_id,event_type,previous_status,new_status,
      actor_id,reason_code,policy_version,metadata_minimised
    ) values (
      'provider_application',p_application_id,'independent_review_requested',
      v_previous_status,'pending_independent_review',v_actor_id,trim(p_reason_code),
      trim(p_policy_version),
      jsonb_build_object('requirement_reason_code',(
        select requirement_reason_code from private.application_review_controls
        where application_id = p_application_id
      ))
    );
    return 'pending_independent_review';
  end if;

  update private.provider_applications
  set application_status = p_new_status,
      updated_at = now(),
      decision_at = case when p_new_status in ('approved_limited','declined') then now() else decision_at end,
      decision_reason_code = trim(p_reason_code)
  where id = p_application_id;

  insert into private.review_events(
    entity_type,entity_id,event_type,previous_status,new_status,
    actor_id,reason_code,policy_version,metadata_minimised
  ) values (
    'provider_application',p_application_id,'review_status_changed',
    v_previous_status,p_new_status,v_actor_id,trim(p_reason_code),
    trim(p_policy_version),'{}'::jsonb
  );
  return p_new_status;
end;
$$;
revoke all on function public.review_provider_application(uuid,text,text,text) from public, anon;
grant execute on function public.review_provider_application(uuid,text,text,text) to authenticated;

-- Senior moderators can grant/revoke ordinary reviewer access. These RPCs
-- cannot create, promote, or revoke a senior_moderator; that bootstrap remains
-- founder/database-owner controlled and is honestly labelled unattributed.
create or replace function public.assign_reviewer_role(p_subject_user_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
begin
  if v_actor_id is null then raise exception 'Authentication required'; end if;
  if not exists (
    select 1 from private.reviewer_roles
    where user_id = v_actor_id and role = 'senior_moderator'
  ) then raise exception 'Senior moderator permission required'; end if;
  if p_subject_user_id is null or p_subject_user_id = v_actor_id then
    raise exception 'A senior moderator cannot assign reviewer access to themselves';
  end if;
  if not exists (select 1 from auth.users where id = p_subject_user_id) then
    raise exception 'User not found';
  end if;
  if exists (select 1 from private.reviewer_roles where user_id = p_subject_user_id) then
    raise exception 'User already has a reviewer role';
  end if;

  insert into private.reviewer_roles(user_id,role,assigned_by)
  values (p_subject_user_id,'reviewer',v_actor_id);
  return 'reviewer_assigned';
end;
$$;

create or replace function public.revoke_reviewer_role(p_subject_user_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_existing_role text;
begin
  if v_actor_id is null then raise exception 'Authentication required'; end if;
  if not exists (
    select 1 from private.reviewer_roles
    where user_id = v_actor_id and role = 'senior_moderator'
  ) then raise exception 'Senior moderator permission required'; end if;
  if p_subject_user_id is null or p_subject_user_id = v_actor_id then
    raise exception 'A senior moderator cannot revoke their own access';
  end if;

  select role into v_existing_role
  from private.reviewer_roles where user_id = p_subject_user_id;
  if not found then raise exception 'Reviewer role not found'; end if;
  if v_existing_role = 'senior_moderator' then
    raise exception 'Senior moderator roles are managed through founder-controlled database-owner process';
  end if;

  delete from private.reviewer_roles
  where user_id = p_subject_user_id and role = 'reviewer';
  if not found then raise exception 'Reviewer role not found'; end if;
  return 'reviewer_revoked';
end;
$$;

revoke all on function public.assign_reviewer_role(uuid) from public, anon;
revoke all on function public.revoke_reviewer_role(uuid) from public, anon;
grant execute on function public.assign_reviewer_role(uuid) to authenticated;
grant execute on function public.revoke_reviewer_role(uuid) to authenticated;

comment on function public.review_provider_application(uuid,text,text,text) is
  'Reviewers may triage and recommend only flagged approvals; senior moderators make final application decisions.';
comment on function public.assign_reviewer_role(uuid) is
  'Senior moderators may grant ordinary reviewer access; cannot grant senior moderator privileges.';
comment on function public.revoke_reviewer_role(uuid) is
  'Senior moderators may revoke ordinary reviewer access; senior moderator changes remain founder/database-owner controlled.';

commit;
