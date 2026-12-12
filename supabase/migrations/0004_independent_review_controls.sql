-- CICAN CONNECT — reviewer conflict declarations and independent approval gate
-- Prototype only. Synthetic identities/data in disposable PostgreSQL CI.
-- This is an application-review safeguard, not a profile publication endpoint.

begin;

alter table private.provider_applications
  drop constraint if exists provider_applications_application_status_check;
alter table private.provider_applications
  add constraint provider_applications_application_status_check
  check (application_status in (
    'draft','submitted','under_review','needs_information',
    'pending_independent_review','approved_limited','declined','withdrawn'
  ));

create table if not exists private.reviewer_conflicts (
  id uuid primary key default gen_random_uuid(),
  application_id uuid not null references private.provider_applications(id) on delete restrict,
  reviewer_user_id uuid not null references auth.users(id) on delete restrict,
  conflict_type text not null check (conflict_type in (
    'family_relationship','personal_relationship','financial_interest',
    'prior_involvement','other'
  )),
  declared_at timestamptz not null default now(),
  unique (application_id, reviewer_user_id)
);

create table if not exists private.application_review_controls (
  application_id uuid primary key references private.provider_applications(id) on delete restrict,
  requires_independent_approval boolean not null default false,
  requirement_reason_code text,
  configured_by uuid references auth.users(id),
  configured_at timestamptz not null default now(),
  first_approver_id uuid references auth.users(id),
  first_approved_at timestamptz,
  second_approver_id uuid references auth.users(id),
  second_approved_at timestamptz,
  second_decision text check (second_decision in ('approved_limited','declined')),
  completed_at timestamptz,
  constraint independent_reason_required check (
    not requires_independent_approval
    or (requirement_reason_code is not null and length(trim(requirement_reason_code)) between 2 and 80)
  ),
  constraint independent_approvers_distinct check (
    second_approver_id is null or first_approver_id is distinct from second_approver_id
  )
);

alter table private.reviewer_conflicts enable row level security;
alter table private.reviewer_conflicts force row level security;
alter table private.application_review_controls enable row level security;
alter table private.application_review_controls force row level security;
revoke all on table private.reviewer_conflicts from public, anon, authenticated, service_role;
revoke all on table private.application_review_controls from public, anon, authenticated, service_role;

create or replace function private.prevent_reviewer_conflict_mutation()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'reviewer_conflicts are append-only';
end;
$$;
revoke all on function private.prevent_reviewer_conflict_mutation() from public, anon, authenticated, service_role;
drop trigger if exists reviewer_conflicts_no_mutation on private.reviewer_conflicts;
create trigger reviewer_conflicts_no_mutation
before update or delete on private.reviewer_conflicts
for each row execute function private.prevent_reviewer_conflict_mutation();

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

revoke all on function public.declare_reviewer_conflict(uuid,text) from public, anon;
grant execute on function public.declare_reviewer_conflict(uuid,text) to authenticated;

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
  v_requires_independent boolean := false;
  v_first_approver uuid;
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
  from private.active_review_policy where config_key = 'active';
  if not found then
    raise exception 'Active review policy is not configured';
  end if;
  if trim(p_policy_version) <> v_active_policy_version then
    raise exception 'Review policy version is not current';
  end if;

  select applicant_user_id,application_status
    into v_applicant_id,v_previous_status
  from private.provider_applications
  where id = p_application_id
  for update;
  if not found then
    raise exception 'Application not found';
  end if;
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
      trim(p_policy_version),
      jsonb_build_object('first_approver_id',v_first_approver)
    );
    return p_new_status;
  end if;

  if v_previous_status not in ('submitted','under_review','needs_information') then
    raise exception 'Application is not in a reviewable state';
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

comment on table private.reviewer_conflicts is
  'Private append-only reviewer conflict declarations. A declared reviewer cannot act on that application.';
comment on table private.application_review_controls is
  'Database-owner-managed independent approval requirement and two-reviewer decision record. Not a publication control.';

commit;
