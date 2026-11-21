-- A snowman the whole village builds together on the plaza.
-- * each resident house may roll the snowball once per UTC day; every roll makes it bigger
--   (the stages are drawn by the clients from the total count: SNOWMAN_STEPS = 1, 2, 4, 6, 9)
-- * the roller proves their house like a gift giver: claim secret (guest) or the signed-in resident
-- * get_village returns 'snowman': {rolls, today: [{house, name}]} so everyone sees the same snowman and who rolled today
create table if not exists snowvill_snowman_rolls (
  village_id text not null references snowvill_villages (id) on delete cascade,
  house_id uuid not null references snowvill_houses (id) on delete cascade,
  day date not null default ((now() at time zone 'utc')::date),
  created_at timestamptz not null default now(),
  primary key (house_id, day)
);
create index if not exists snowvill_snowman_rolls_village on snowvill_snowman_rolls (village_id);
alter table snowvill_snowman_rolls enable row level security;
revoke all on snowvill_snowman_rolls from public, anon, authenticated;

create or replace function snowvill_roll_snowman(p_install_id uuid, p_village_id text, p_secret text)
returns json language plpgsql security definer set search_path = public, extensions, auth as $$
declare
  v_house uuid;
  v_new int;
begin
  if char_length(coalesce(p_secret, '')) > 100 or char_length(coalesce(p_village_id, '')) > 40 then
    raise exception 'invalid roll' using errcode = '22023';
  end if;
  perform snowvill_rate_limit(p_install_id, 'snowman', 10, 60);
  select h.id into v_house from snowvill_houses h
    where h.village_id = p_village_id
      and ((p_secret is not null and h.claim_hash = snowvill_hash(p_secret)) or (auth.uid() is not null and h.user_id = auth.uid()))
    limit 1;
  if v_house is null then
    return json_build_object('ok', false, 'reason', 'NOT_RESIDENT');
  end if;
  insert into snowvill_snowman_rolls (village_id, house_id) values (p_village_id, v_house)
    on conflict (house_id, day) do nothing;
  get diagnostics v_new = row_count;
  return json_build_object('ok', v_new = 1, 'reason', case when v_new = 1 then null else 'ALREADY_TODAY' end,
    'rolls', (select count(*) from snowvill_snowman_rolls where village_id = p_village_id));
end $$;

create or replace function snowvill_snowman_json(p_village_id text)
returns json language sql stable set search_path = public as $$
  select json_build_object(
    'rolls', (select count(*) from snowvill_snowman_rolls where village_id = p_village_id),
    'today', coalesce((select json_agg(json_build_object('house', r.house_id, 'name', h.nickname) order by r.created_at)
                       from snowvill_snowman_rolls r join snowvill_houses h on h.id = r.house_id
                       where r.village_id = p_village_id and r.day = (now() at time zone 'utc')::date), '[]'::json))
$$;

-- Same as 20261121100000_snowvill_news.sql, plus 'snowman'.
create or replace function snowvill_get_village(p_village_id text, p_secrets text[] default null)
returns json language sql stable security definer set search_path = public as $$
  select case when snowvill_can_view(v.id, auth.uid(), p_secrets) then
    json_build_object('id', v.id, 'name', v.name, 'created_at', v.created_at, 'capacity', v.capacity,
      'open_halves', v.open_halves, 'path_style', v.path_style, 'decor', v.decor, 'visibility', v.visibility,
      'locked', false,
      'me', json_build_object('role', snowvill_role(v.id, auth.uid()),
              'house_id', (select h.id from snowvill_houses h where h.village_id = v.id and h.user_id = auth.uid() and auth.uid() is not null)),
      'houses', coalesce((select json_agg(snowvill_house_json(h) order by h.slot)
                          from snowvill_houses h where h.village_id = v.id), '[]'::json),
      'seats', coalesce((select json_agg(json_build_object('slot', s.slot, 'name', s.name, 'since', s.created_at) order by s.slot)
                         from snowvill_seats s where s.village_id = v.id), '[]'::json),
      'snowman', snowvill_snowman_json(v.id))
  else
    json_build_object('id', v.id, 'name', v.name, 'visibility', v.visibility, 'locked', true,
      'me', json_build_object('role', snowvill_role(v.id, auth.uid()), 'house_id', null))
  end
  from snowvill_villages v where v.id = p_village_id
$$;

revoke all on function snowvill_roll_snowman(uuid, text, text) from public;
grant execute on function snowvill_roll_snowman(uuid, text, text) to anon, authenticated;
revoke all on function snowvill_snowman_json(text) from public, anon, authenticated, service_role;
revoke all on function snowvill_get_village(text, text[]) from public;
grant execute on function snowvill_get_village(text, text[]) to anon, authenticated;
notify pgrst, 'reload schema';
