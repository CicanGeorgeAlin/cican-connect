-- CICAN CONNECT — reviewer access lifecycle: suspension, reinstatement and expiry
-- Prototype only. Synthetic CI identities/data. No live Supabase project.

begin;

alter table private.reviewer_roles
  add column if not exists access_status text not null default 'active'
    check (access_status in ('active','suspended')),
  add column if not exists expires_at timestamptz;

alter table private.reviewer_role_events
  add column if not exists previous_access_status text,
  add column if not exists new_access_status text,
  add column if not exists previous_expires_at timestamptz,
  add column if not exists new_expires_at timestamptz;

alter table private.reviewer_role_events
  drop constraint if exists reviewer_role_events_event_type_check;
alter table private.reviewer_role_events
  add constraint reviewer_role_events_event_type_check
  check (event_type in ('role_assigned','role_updated','role_revoked','role_status_changed'));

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
  v_previous_status text;
  v_new_status text;
  v_previous_expiry timestamptz;
  v_new_expiry timestamptz;
  v_actor_id uuid := auth.uid();
  v_actor_source text;
begin
  v_actor_source := case when v_actor_id is null
    then 'database_owner_session_unattributed' else 'authenticated_user' end;

  if tg_op = 'INSERT' then
    v_subject_user_id := new.user_id;
    v_event_type := 'role_assigned';
    v_new_role := new.role;
    v_new_status := new.access_status;
    v_new_expiry := new.expires_at;
  elsif tg_op = 'UPDATE' then
    v_subject_user_id := new.user_id;
    v_previous_role := old.role;
    v_new_role := new.role;
    v_previous_status := old.access_status;
    v_new_status := new.access_status;
    v_previous_expiry := old.expires_at;
    v_new_expiry := new.expires_at;
    if old.access_status is distinct from new.access_status
       or old.expires_at is distinct from new.expires_at then
      v_event_type := 'role_status_changed';
    else
      v_event_type := 'role_updated';
    end if;
  else
    v_subject_user_id := old.user_id;
    v_event_type := 'role_revoked';
    v_previous_role := old.role;
    v_previous_status := old.access_status;
    v_previous_expiry := old.expires_at;
  end if;

  insert into private.reviewer_role_events(
    subject_user_id,event_type,previous_role,new_role,
    actor_id,actor_identity_source,database_session_user,
    previous_access_status,new_access_status,previous_expires_at,new_expires_at
  ) values (
    v_subject_user_id,v_event_type,v_previous_role,v_new_role,
    v_actor_id,v_actor_source,session_user,
    v_previous_status,v_new_status,v_previous_expiry,v_new_expiry
  );

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;
revoke all on function private.audit_reviewer_role_change() from public, anon, authenticated, service_role;

create or replace function private.has_active_reviewer_role(
  p_user_id uuid,
  p_allowed_roles text[]
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from private.reviewer_roles rr
    where rr.user_id = p_user_id
      and rr.role = any(p_allowed_roles)
      and rr.access_status = 'active'
      and (rr.expires_at is null or rr.expires_at > now())
  );
$$;
revoke all on function private.has_active_reviewer_role(uuid,text[]) from public, anon, authenticated, service_role;

drop function public.assign_reviewer_role(uuid);
create or replace function public.assign_reviewer_role(
  p_subject_user_id uuid,
  p_expires_at timestamptz default null
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
begin
  if v_actor_id is null then raise exception 'Authentication required'; end if;
  if not private.has_active_reviewer_role(v_actor_id,array['senior_moderator']::text[]) then
    raise exception 'Senior moderator permission required';
  end if;
  if p_subject_user_id is null or p_subject_user_id = v_actor_id then
    raise exception 'A senior moderator cannot assign reviewer access to themselves';
  end if;
  if p_expires_at is not null and p_expires_at <= now() then
    raise exception 'Reviewer access expiry must be in the future';
  end if;
  if not exists (select 1 from auth.users where id = p_subject_user_id) then
    raise exception 'User not found';
  end if;
  if exists (select 1 from private.reviewer_roles where user_id = p_subject_user_id) then
    raise exception 'User already has a reviewer role';
  end if;
  insert into private.reviewer_roles(user_id,role,assigned_by,access_status,expires_at)
  values (p_subject_user_id,'reviewer',v_actor_id,'active',p_expires_at);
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
      and access_status = 'active' and (expires_at is null or expires_at > now())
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
  from private.reviewer_roles rr where rr.user_id = v_actor_id and rr.access_status = 'active'
    and (rr.expires_at is null or rr.expires_at > now());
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
create or replace function public.declare_reviewer_conflict(
  p_application_id uuid,
  p_conflict_type text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_conflict_id uuid;
  v_policy_version text;
begin
  if v_actor_id is null then
    raise exception 'Authentication required';
  end if;
  if not exists (
    select 1 from private.reviewer_roles rr
    where rr.user_id = v_actor_id and rr.role in ('reviewer','senior_moderator')
      and rr.access_status = 'active' and (rr.expires_at is null or rr.expires_at > now())
  ) then
    raise exception 'Reviewer permission required';
  end if;
  if p_conflict_type is null or p_conflict_type not in (
    'family_relationship','personal_relationship','financial_interest',
    'prior_involvement','other'
  ) then
    raise exception 'Invalid conflict type';
  end if;
  if not exists (select 1 from private.provider_applications where id = p_application_id) then
    raise exception 'Application not found';
  end if;
  select policy_version into v_policy_version
  from private.active_review_policy where config_key = 'active';
  if not found then
    raise exception 'Active review policy is not configured';
  end if;

  insert into private.reviewer_conflicts(application_id,reviewer_user_id,conflict_type)
  values (p_application_id,v_actor_id,p_conflict_type)
  returning id into v_conflict_id;

  insert into private.review_events(
    entity_type,entity_id,event_type,actor_id,reason_code,policy_version,metadata_minimised
  ) values (
    'provider_application',p_application_id,'reviewer_conflict_declared',
    v_actor_id,'reviewer_conflict_declared',v_policy_version,
    jsonb_build_object('conflict_type',p_conflict_type)
  );

  return v_conflict_id;
end;
$$;
create or replace function public.require_independent_application_review(
  p_application_id uuid,
  p_reason_code text
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_actor_role text;
  v_status text;
  v_first_approver uuid;
  v_existing_reason text;
  v_already_required boolean;
begin
  if v_actor_id is null then raise exception 'Authentication required'; end if;

  select role into v_actor_role
  from private.reviewer_roles where user_id = v_actor_id and access_status = 'active'
    and (expires_at is null or expires_at > now());
  if not found or v_actor_role <> 'senior_moderator' then
    raise exception 'Senior moderator permission required';
  end if;

  if p_reason_code is null or length(trim(p_reason_code)) not between 2 and 80 then
    raise exception 'A valid independent-review reason is required';
  end if;

  select application_status into v_status
  from private.provider_applications
  where id = p_application_id
  for update;
  if not found then raise exception 'Application not found'; end if;
  if v_status not in ('submitted','under_review','needs_information') then
    raise exception 'Independent review control must be configured before a final decision';
  end if;

  select requires_independent_approval,first_approver_id,requirement_reason_code
    into v_already_required,v_first_approver,v_existing_reason
  from private.application_review_controls
  where application_id = p_application_id
  for update;

  if found then
    if v_first_approver is not null then
      raise exception 'Independent review requirement is locked after first approval';
    end if;
    if v_already_required and v_existing_reason = trim(p_reason_code) then
      return 'independent_review_already_required';
    end if;
    update private.application_review_controls
    set requires_independent_approval = true,
        requirement_reason_code = trim(p_reason_code),
        configured_by = v_actor_id,
        configured_at = now()
    where application_id = p_application_id;
  else
    insert into private.application_review_controls(
      application_id,requires_independent_approval,requirement_reason_code,
      configured_by,configured_at
    ) values (
      p_application_id,true,trim(p_reason_code),v_actor_id,now()
    );
  end if;

  return 'independent_review_required';
end;
$$;

create or replace function public.suspend_reviewer_role(p_subject_user_id uuid,p_reason_code text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_role text;
  v_status text;
begin
  if v_actor_id is null then raise exception 'Authentication required'; end if;
  if not private.has_active_reviewer_role(v_actor_id,array['senior_moderator']::text[]) then
    raise exception 'Senior moderator permission required';
  end if;
  if p_subject_user_id is null or p_subject_user_id = v_actor_id then
    raise exception 'A senior moderator cannot suspend their own access';
  end if;
  if p_reason_code is null or length(trim(p_reason_code)) not between 2 and 80 then
    raise exception 'A concise suspension reason is required';
  end if;
  select role,access_status into v_role,v_status
  from private.reviewer_roles where user_id = p_subject_user_id for update;
  if not found then raise exception 'Reviewer role not found'; end if;
  if v_role <> 'reviewer' then raise exception 'Senior moderator roles require founder-controlled review'; end if;
  if v_status = 'suspended' then return 'reviewer_already_suspended'; end if;
  update private.reviewer_roles set access_status='suspended' where user_id=p_subject_user_id;
  insert into private.review_events(entity_type,entity_id,event_type,actor_id,reason_code,metadata_minimised)
  values ('reviewer_role',p_subject_user_id,'reviewer_access_suspended',v_actor_id,trim(p_reason_code),'{}'::jsonb);
  return 'reviewer_suspended';
end;
$$;

create or replace function public.reinstate_reviewer_role(p_subject_user_id uuid,p_reason_code text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_role text;
  v_status text;
  v_expiry timestamptz;
begin
  if v_actor_id is null then raise exception 'Authentication required'; end if;
  if not private.has_active_reviewer_role(v_actor_id,array['senior_moderator']::text[]) then
    raise exception 'Senior moderator permission required';
  end if;
  if p_subject_user_id is null or p_subject_user_id = v_actor_id then
    raise exception 'A senior moderator cannot reinstate their own access';
  end if;
  if p_reason_code is null or length(trim(p_reason_code)) not between 2 and 80 then
    raise exception 'A concise reinstatement reason is required';
  end if;
  select role,access_status,expires_at into v_role,v_status,v_expiry
  from private.reviewer_roles where user_id = p_subject_user_id for update;
  if not found then raise exception 'Reviewer role not found'; end if;
  if v_role <> 'reviewer' then raise exception 'Senior moderator roles require founder-controlled review'; end if;
  if v_status = 'active' and (v_expiry is null or v_expiry > now()) then
    return 'reviewer_already_active';
  end if;
  if v_expiry is not null and v_expiry <= now() then
    raise exception 'Expired reviewer access cannot be reinstated; assign a new time-limited role';
  end if;
  update private.reviewer_roles set access_status='active' where user_id=p_subject_user_id;
  insert into private.review_events(entity_type,entity_id,event_type,actor_id,reason_code,metadata_minimised)
  values ('reviewer_role',p_subject_user_id,'reviewer_access_reinstated',v_actor_id,trim(p_reason_code),'{}'::jsonb);
  return 'reviewer_reinstated';
end;
$$;

revoke all on function public.suspend_reviewer_role(uuid,text) from public, anon;
revoke all on function public.reinstate_reviewer_role(uuid,text) from public, anon;
grant execute on function public.suspend_reviewer_role(uuid,text) to authenticated;
grant execute on function public.reinstate_reviewer_role(uuid,text) to authenticated;

comment on table private.reviewer_roles is
  'Private reviewer roles with active/suspended access state and optional expiry. Expired/suspended roles fail every authorization check.';
comment on function private.has_active_reviewer_role(uuid,text[]) is
  'True only for a matching role that is active and not expired. Internal authorization helper; not executable by client roles.';

commit;
