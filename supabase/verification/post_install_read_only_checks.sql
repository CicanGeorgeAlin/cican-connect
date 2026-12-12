-- CICAN CONNECT — post-install verification queries
-- READ-ONLY: these statements inspect catalog metadata and row counts only.
-- Run only AFTER an explicitly approved migration installation, in the intended
-- disposable cican-connect-dev project. Do not run migration files from here.
-- This script does not test the Supabase Data API or replace authenticated
-- cross-account/RLS tests. Review every result; unexpected rows are a STOP signal.

-- 1) Private schema must exist, but must not be usable by browser/service roles.
select
  n.nspname as schema_name,
  has_schema_privilege('anon', n.oid, 'USAGE') as anon_has_usage,
  has_schema_privilege('authenticated', n.oid, 'USAGE') as authenticated_has_usage,
  has_schema_privilege('service_role', n.oid, 'USAGE') as service_role_has_usage
from pg_namespace n
where n.nspname = 'private';

-- 2) Every private table must have RLS enabled and forced. Any false value is a STOP.
select
  c.relname as table_name,
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'private'
  and c.relkind in ('r','p')
order by c.relname;

-- 3) No direct table privileges for anon, authenticated or service_role.
-- Expected result: zero rows.
select
  c.relname as table_name,
  r.rolname as grantee,
  p.privilege
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
cross join lateral (
  values
    ('anon'::name, 'SELECT'),
    ('anon'::name, 'INSERT'),
    ('anon'::name, 'UPDATE'),
    ('anon'::name, 'DELETE'),
    ('authenticated'::name, 'SELECT'),
    ('authenticated'::name, 'INSERT'),
    ('authenticated'::name, 'UPDATE'),
    ('authenticated'::name, 'DELETE'),
    ('service_role'::name, 'SELECT'),
    ('service_role'::name, 'INSERT'),
    ('service_role'::name, 'UPDATE'),
    ('service_role'::name, 'DELETE'),
    ('anon'::name, 'TRUNCATE'),
    ('anon'::name, 'REFERENCES'),
    ('anon'::name, 'TRIGGER'),
    ('authenticated'::name, 'TRUNCATE'),
    ('authenticated'::name, 'REFERENCES'),
    ('authenticated'::name, 'TRIGGER'),
    ('service_role'::name, 'TRUNCATE'),
    ('service_role'::name, 'REFERENCES'),
    ('service_role'::name, 'TRIGGER')
) as p(role_name, privilege)
join pg_roles r on r.rolname = p.role_name
where n.nspname = 'private'
  and c.relkind in ('r','p')
  and has_table_privilege(r.oid, c.oid, p.privilege)
order by c.relname, r.rolname, p.privilege;

-- 3b) No direct privileges on private sequences. Expected result: zero rows.
select
  c.relname as sequence_name,
  r.rolname as grantee,
  p.privilege
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
cross join lateral (
  values
    ('anon'::name, 'USAGE'),
    ('anon'::name, 'SELECT'),
    ('anon'::name, 'UPDATE'),
    ('authenticated'::name, 'USAGE'),
    ('authenticated'::name, 'SELECT'),
    ('authenticated'::name, 'UPDATE'),
    ('service_role'::name, 'USAGE'),
    ('service_role'::name, 'SELECT'),
    ('service_role'::name, 'UPDATE')
) as p(role_name, privilege)
join pg_roles r on r.rolname = p.role_name
where n.nspname = 'private'
  and c.relkind = 'S'
  and has_sequence_privilege(r.oid, c.oid, p.privilege)
order by c.relname, r.rolname, p.privilege;

-- 3c) The obsolete one-argument reviewer assignment RPC must not exist.
select to_regprocedure('public.assign_reviewer_role(uuid)') is null
  as obsolete_assignment_overload_absent;

-- 4) Confirm the controlled registries contain exactly 73 active services
-- and four active Dublin local-authority areas.
select
  (select count(*) from private.service_taxonomy where is_active) as active_services,
  (select count(distinct category_id) from private.service_taxonomy where is_active) as active_categories,
  (select count(*) from private.service_area_taxonomy where is_active) as active_dublin_areas;

-- 5) The public directory should contain no rows immediately after schema install.
select count(*) as public_directory_rows
from public.provider_directory;

-- 6) Confirm expected private tables exist. Missing names indicate incomplete install.
with expected(table_name) as (
  values
    ('active_application_documents'),
    ('active_review_policy'),
    ('application_review_control_events'),
    ('application_review_controls'),
    ('business_profiles'),
    ('claim_checks'),
    ('provider_applications'),
    ('provider_publication_confirmations'),
    ('review_events'),
    ('reviewer_conflicts'),
    ('reviewer_role_events'),
    ('reviewer_roles'),
    ('service_area_taxonomy'),
    ('service_areas'),
    ('service_offerings'),
    ('service_taxonomy')
)
select e.table_name as missing_private_table
from expected e
left join information_schema.tables t
  on t.table_schema = 'private'
 and t.table_name = e.table_name
where t.table_name is null
order by e.table_name;

-- 7) Check public workflow RPC execute privileges.
-- Expected: anon=false and service_role=false for every listed function;
-- authenticated=true for each listed function.
with expected(function_signature) as (
  values
    ('public.submit_provider_application(text,text,text,text,text,text,boolean,boolean,boolean)'),
    ('public.review_provider_application(uuid,text,text,text)'),
    ('public.withdraw_provider_application(uuid)'),
    ('public.declare_reviewer_conflict(uuid,text)'),
    ('public.assign_reviewer_role(uuid,timestamp with time zone)'),
    ('public.revoke_reviewer_role(uuid)'),
    ('public.require_independent_application_review(uuid,text)'),
    ('public.suspend_reviewer_role(uuid,text)'),
    ('public.reinstate_reviewer_role(uuid,text)'),
    ('public.confirm_provider_profile_for_publication(uuid,integer)'),
    ('public.update_own_provider_profile(uuid,integer,text,text,text,text)'),
    ('public.save_own_service_offering(uuid,integer,text,text,text,text,numeric,text,text,text)'),
    ('public.set_own_service_area(uuid,integer,text,boolean)')
)
select
  e.function_signature,
  to_regprocedure(e.function_signature) is not null as function_exists,
  case when to_regprocedure(e.function_signature) is null then null
       else has_function_privilege('anon', to_regprocedure(e.function_signature), 'EXECUTE') end as anon_can_execute,
  case when to_regprocedure(e.function_signature) is null then null
       else has_function_privilege('authenticated', to_regprocedure(e.function_signature), 'EXECUTE') end as authenticated_can_execute,
  case when to_regprocedure(e.function_signature) is null then null
       else has_function_privilege('service_role', to_regprocedure(e.function_signature), 'EXECUTE') end as service_role_can_execute
from expected e
order by e.function_signature;

-- 8) Data API exposure is configured in Supabase Dashboard, not proven by SQL.
-- Manually verify: exposed schemas are only public and graphql_public;
-- private is absent; automatic exposure of new tables remains OFF.
