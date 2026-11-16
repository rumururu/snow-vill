-- Where a browser first came from (growth measurement, docs/growth/MEASURE: src = channels.yaml id).
-- One row per install, first touch only. Holds a channel label, nothing personal; joined to
-- snowvill_villages.created_by / snowvill_houses.created_by (both are install ids) to count
-- villages and move-ins per channel.
create table if not exists snowvill_sources (
  install_id uuid primary key,
  src text not null check (src ~ '^[a-z0-9_]{1,32}$'),
  first_at timestamptz not null default now()
);
alter table snowvill_sources enable row level security;
revoke all on snowvill_sources from public, anon, authenticated;

create or replace function snowvill_note_source(p_install_id uuid, p_src text)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_src is null or p_src !~ '^[a-z0-9_]{1,32}$' then
    raise exception 'invalid source' using errcode = '22023';
  end if;
  perform snowvill_rate_limit(p_install_id, 'source', 3, 10);
  insert into snowvill_sources (install_id, src) values (p_install_id, p_src)
    on conflict (install_id) do nothing;
end $$;

revoke all on function snowvill_note_source(uuid, text) from public;
grant execute on function snowvill_note_source(uuid, text) to anon, authenticated;
