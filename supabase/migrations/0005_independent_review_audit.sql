-- CICAN CONNECT — independent-review configuration audit and withdrawal hardening
-- Prototype only. Database-owner-managed configuration, synthetic CI data only.

begin;

alter table private.application_review_controls
  add constraint independent_review_configured_by_required
  check (not requires_independent_approval or configured_by is not null);

create table if not exists private.application_review_control_events (
  id uuid primary key default gen_random_uuid(),
  application_id uuid not null references private.provider_applications(id) on delete restrict,
  requires_independent_approval boolean not null,
  requirement_reason_code text,
  configured_by uuid references auth.users(id),
  database_session_user text not null,
  occurred_at timestamptz not null default now()
);
alter table private.application_review_control_events enable row level security;
alter table private.application_review_control_events force row level security;
revoke all on table private.application_review_control_events from public, anon, authenticated, service_role;

create or replace function private.guard_application_review_control()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_status text;
begin
  if tg_op = 'DELETE' then
    raise exception 'application review controls cannot be deleted';
  end if;

  if tg_op = 'INSERT' then
    select application_status into v_status
    from private.provider_applications where id = new.application_id;
    if not found or v_status not in ('submitted','under_review','needs_information') then
      raise exception 'Independent review control must be configured before a final decision';
    end if;
  else
    if old.first_approver_id is not null and (
      new.requires_independent_approval is distinct from old.requires_independent_approval
      or new.requirement_reason_code is distinct from old.requirement_reason_code
      or new.configured_by is distinct from old.configured_by
      or new.configured_at is distinct from old.configured_at
    ) then
      raise exception 'Independent review requirement is locked after first approval';
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.guard_application_review_control() from public, anon, authenticated, service_role;
drop trigger if exists application_review_control_guard on private.application_review_controls;
create trigger application_review_control_guard
before insert or update or delete on private.application_review_controls
for each row execute function private.guard_application_review_control();

create or replace function private.audit_application_review_control_configuration()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into private.application_review_control_events(
    application_id,requires_independent_approval,requirement_reason_code,
    configured_by,database_session_user
  ) values (
    new.application_id,new.requires_independent_approval,new.requirement_reason_code,
    new.configured_by,session_user
  );
  return new;
end;
$$;
revoke all on function private.audit_application_review_control_configuration() from public, anon, authenticated, service_role;
drop trigger if exists application_review_control_configuration_audit on private.application_review_controls;
create trigger application_review_control_configuration_audit
after insert or update of requires_independent_approval,requirement_reason_code,configured_by
on private.application_review_controls
for each row execute function private.audit_application_review_control_configuration();

create or replace function private.prevent_application_review_control_event_mutation()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'application_review_control_events are append-only';
end;
$$;
revoke all on function private.prevent_application_review_control_event_mutation() from public, anon, authenticated, service_role;
drop trigger if exists application_review_control_events_no_mutation on private.application_review_control_events;
create trigger application_review_control_events_no_mutation
before update or delete on private.application_review_control_events
for each row execute function private.prevent_application_review_control_event_mutation();

-- Applicants may withdraw while waiting for a second reviewer.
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

  select application_status into v_previous_status
  from private.provider_applications
  where id = p_application_id and applicant_user_id = v_user_id
  for update;

  if not found then
    raise exception 'Application not found';
  end if;
  if v_previous_status not in ('submitted','under_review','needs_information','pending_independent_review') then
    raise exception 'Application cannot be withdrawn in its current state';
  end if;

  update private.provider_applications
  set application_status = 'withdrawn', updated_at = now()
  where id = p_application_id;

  insert into private.review_events(
    entity_type,entity_id,event_type,previous_status,new_status,
    actor_id,reason_code,metadata_minimised
  ) values (
    'provider_application',p_application_id,'application_withdrawn',
    v_previous_status,'withdrawn',v_user_id,'applicant_withdrawal','{}'::jsonb
  );
  return 'withdrawn';
end;
$$;
revoke all on function public.withdraw_provider_application(uuid) from public, anon;
grant execute on function public.withdraw_provider_application(uuid) to authenticated;

comment on table private.application_review_control_events is
  'Private append-only audit of database-owner configuration for independent application review.';
comment on function public.withdraw_provider_application(uuid) is
  'Applicant may withdraw own application while submitted, under review, awaiting information, or awaiting independent review.';

commit;
