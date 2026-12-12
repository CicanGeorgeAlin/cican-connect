-- CICAN CONNECT — reviewer-role change audit
-- Prototype only. Manual role provisioning remains database-owner controlled.
-- Captures grants, role changes and revocations in a separate append-only log.

begin;

create table if not exists private.reviewer_role_events (
  id uuid primary key default gen_random_uuid(),
  subject_user_id uuid not null,
  event_type text not null check (event_type in ('role_assigned','role_updated','role_revoked')),
  previous_role text,
  new_role text,
  actor_id uuid,
  database_session_user text not null,
  occurred_at timestamptz not null default now()
);

alter table private.reviewer_role_events enable row level security;
alter table private.reviewer_role_events force row level security;
revoke all on table private.reviewer_role_events from public, anon, authenticated, service_role;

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
  v_actor_id uuid;
begin
  if tg_op = 'INSERT' then
    v_subject_user_id := new.user_id;
    v_event_type := 'role_assigned';
    v_new_role := new.role;
    v_actor_id := coalesce(new.assigned_by, auth.uid());
  elsif tg_op = 'UPDATE' then
    v_subject_user_id := new.user_id;
    v_event_type := 'role_updated';
    v_previous_role := old.role;
    v_new_role := new.role;
    v_actor_id := coalesce(auth.uid(), new.assigned_by);
  else
    v_subject_user_id := old.user_id;
    v_event_type := 'role_revoked';
    v_previous_role := old.role;
    v_actor_id := coalesce(old.assigned_by, auth.uid());
  end if;

  insert into private.reviewer_role_events (
    subject_user_id, event_type, previous_role, new_role,
    actor_id, database_session_user
  ) values (
    v_subject_user_id, v_event_type, v_previous_role, v_new_role,
    v_actor_id, session_user
  );

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

revoke all on function private.audit_reviewer_role_change() from public, anon, authenticated, service_role;

drop trigger if exists reviewer_roles_audit_changes on private.reviewer_roles;
create trigger reviewer_roles_audit_changes
after insert or update or delete on private.reviewer_roles
for each row execute function private.audit_reviewer_role_change();

create or replace function private.prevent_reviewer_role_event_mutation()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception 'reviewer_role_events are append-only';
end;
$$;

revoke all on function private.prevent_reviewer_role_event_mutation() from public, anon, authenticated, service_role;

drop trigger if exists reviewer_role_events_no_mutation on private.reviewer_role_events;
create trigger reviewer_role_events_no_mutation
before update or delete on private.reviewer_role_events
for each row execute function private.prevent_reviewer_role_event_mutation();

comment on table private.reviewer_role_events is
  'Private append-only audit of reviewer role assignment, changes and revocation. No browser or service-role access.';

commit;
