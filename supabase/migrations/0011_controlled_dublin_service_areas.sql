-- CICAN CONNECT — controlled Dublin service-area vocabulary
-- The four broad areas are taken from the approved project service taxonomy.
-- This lookup does not assert that any provider serves any area.
begin;

create table if not exists private.service_area_taxonomy (
  area_id text primary key,
  area_type text not null check (area_type in ('local_authority')),
  display_name text not null check (length(trim(display_name)) between 1 and 100),
  is_active boolean not null default true,
  unique (area_id, area_type)
);

insert into private.service_area_taxonomy(area_id,area_type,display_name) values
  ('dublin_city','local_authority','Dublin City'),
  ('dun_laoghaire_rathdown','local_authority','Dún Laoghaire–Rathdown'),
  ('fingal','local_authority','Fingal'),
  ('south_dublin','local_authority','South Dublin')
on conflict (area_id) do update
set area_type=excluded.area_type, display_name=excluded.display_name, is_active=true;

alter table private.service_areas
  add constraint service_areas_controlled_taxonomy_fk
  foreign key (area_id,area_type)
  references private.service_area_taxonomy(area_id,area_type)
  on update restrict on delete restrict;

alter table private.service_area_taxonomy enable row level security;
alter table private.service_area_taxonomy force row level security;
revoke all on table private.service_area_taxonomy
  from public, anon, authenticated, service_role;

comment on table private.service_area_taxonomy is
  'Controlled Dublin local-authority area vocabulary. It does not represent provider coverage or approval.';
comment on constraint service_areas_controlled_taxonomy_fk on private.service_areas is
  'Provider service-area declarations must use a controlled active Dublin area identifier.';

commit;
