-- CICAN CONNECT — authenticated independent-review configuration and actor audit
-- Prototype only. Synthetic CI identities/data. No live Supabase project.

begin;

alter table private.application_review_controls
  drop constraint if exists independent_review_configured_by_required;

alter table private.application_review_control_events
  add column if not exists actor_id uuid references auth.users(id),
  add column if not exists actor_identity_source text not null
    default 'database_owner_session_unattributed';

alter table private.application_review_control_events
  drop constraint if exists application_review_control_events_actor_identity_source_check;
alter table private.application_review_control_events
  add constraint application_review_control_events_actor_identity_source_check
  check (actor_identity_source in ('authenticated_user','database_owner_session_unattributed'));

-- configured_by is an authenticated identity only. A database-owner session
-- without auth.uid() must leave it NULL, even if an operator supplies a UUID.
create or replace function private.guard_application_review_control()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  v_status text;
  v_config_changed boolean;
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
    new.configured_by := auth.uid();
    new.configured_at := now();
  else
    v_config_changed :=
      new.requires_independent_approval is distinct from old.requires_independent_approval
      or new.requirement_reason_code is distinct from old.requirement_reason_code
      or new.configured_by is distinct from old.configured_by
      or new.configured_at is distinct from old.configured_at;

    if old.first_approver_id is not null and v_config_changed then
      raise exception 'Independent review requirement is locked after first approval';
    end if;

    if v_config_changed then
      new.configured_by := auth.uid();
      new.configured_at := now();
    else
      new.configured_by := old.configured_by;
      new.configured_at := old.configured_at;
    end if;
  end if;

  if new.requires_independent_approval and (
    new.requirement_reason_code is null
    or length(trim(new.requirement_reason_code)) not between 2 and 80
  ) then
    raise exception 'A valid independent-review reason is required';
  end if;
  return new;
end;
$$;
revoke all on function private.guard_application_review_control() from public, anon, authenticated, service_role;

create or replace function private.audit_application_review_control_configuration()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_actor_source text;
begin
  v_actor_source := case
    when v_actor_id is null then 'database_owner_session_unattributed'
    else 'authenticated_user'
  end;

  insert into private.application_review_control_events(
    application_id,requires_independent_approval,requirement_reason_code,
    configured_by,actor_id,actor_identity_source,database_session_user
  ) values (
    new.application_id,new.requires_independent_approval,new.requirement_reason_code,
    new.configured_by,v_actor_id,v_actor_source,session_user
  );
  return new;
end;
$$;
revoke all on function private.audit_application_review_control_configuration() from public, anon, authenticated, service_role;

drop trigger if exists application_review_control_configuration_audit
  on private.application_review_controls;
create trigger application_review_control_configuration_audit
after insert or update of requires_independent_approval,requirement_reason_code,configured_by,configured_at
on private.application_review_controls
for each row execute function private.audit_application_review_control_configuration();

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
  from private.reviewer_roles where user_id = v_actor_id;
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

revoke all on function public.require_independent_application_review(uuid,text) from public, anon;
grant execute on function public.require_independent_application_review(uuid,text) to authenticated;

comment on function public.require_independent_application_review(uuid,text) is
  'Senior-moderator-only RPC to require a second application review. The database trigger captures auth.uid() and labels owner sessions without a JWT as unattributed.';
comment on table private.application_review_control_events is
  'Private append-only audit of independent-review configuration, with authenticated actor attribution or explicit database-owner unattributed status.';

commit;
