-- Reserved spots ("하늘 자리"): the village owner keeps an empty lot for a named friend and sends that friend a
-- personal link (/v/?id=…&seat=<code>). Only that link can move into the lot; everyone else sees the name tag.
-- * the code is not a secret worth hashing (it only unlocks one empty lot and shows a nickname the village
--   already shows), but get_village never returns it; the owner gets it back by reserving the same lot again
-- * public villages only (a private village already decides who may come in)
-- * claim_house keeps its signature (shipped apps call it) and refuses a reserved lot with SEAT_RESERVED
create table if not exists snowvill_seats (
  village_id text not null references snowvill_villages (id) on delete cascade,
  slot smallint not null check (slot between 0 and 59),
  name text not null check (char_length(name) between 1 and 10),
  code text not null unique,
  created_at timestamptz not null default now(),
  primary key (village_id, slot)
);
alter table snowvill_seats enable row level security;
revoke all on snowvill_seats from public, anon, authenticated;

create or replace function snowvill_new_seat_code()
returns text language plpgsql volatile set search_path = public, extensions as $$
declare
  alphabet constant text := 'abcdefghijkmnopqrstuvwxyz23456789';
  b bytea;
  v text;
begin
  loop
    b := gen_random_bytes(8);
    v := '';
    for i in 0..7 loop
      v := v || substr(alphabet, (get_byte(b, i) % 33) + 1, 1);
    end loop;
    exit when not exists (select 1 from snowvill_seats where code = v);
  end loop;
  return v;
end $$;

-- ---------------------------------------------------------------- moving in

create or replace function snowvill_claim_core(
  p_install_id uuid, p_village_id text, p_slot int, p_nickname text, p_style text, p_message text, p_direction int,
  p_seat text)
returns json language plpgsql security definer set search_path = public, extensions as $$
declare
  v_nick text := snowvill_clean_text(p_nickname, false);
  v_msg text := snowvill_clean_text(p_message, true);
  v_secret text;
  v_house snowvill_houses;
  v_capacity smallint;
  v_open int;
  v_seat text;
begin
  if p_slot is null or p_slot not between 0 and 59
     or char_length(v_nick) not between 1 and 10
     or p_style is null or not snowvill_valid_style(p_style)
     or p_direction is null or p_direction not between 0 and 3
     or char_length(v_msg) > 60 then
    raise exception 'invalid house input' using errcode = '22023';
  end if;
  perform snowvill_rate_limit(p_install_id, 'claim', 6, 60);

  select capacity, open_halves into v_capacity, v_open from snowvill_villages where id = p_village_id for update;
  if not found then
    return json_build_object('ok', false, 'reason', 'NOT_FOUND');
  end if;
  if not snowvill_slot_open(v_open, p_slot) then
    return json_build_object('ok', false, 'reason', 'SLOT_LOCKED');
  end if;
  select code into v_seat from snowvill_seats where village_id = p_village_id and slot = p_slot;
  if v_seat is not null and v_seat is distinct from p_seat then
    return json_build_object('ok', false, 'reason', 'SEAT_RESERVED');
  end if;
  if exists (select 1 from snowvill_houses where village_id = p_village_id and created_by = p_install_id) then
    return json_build_object('ok', false, 'reason', 'ALREADY_JOINED');
  end if;
  if (select count(*) from snowvill_houses where village_id = p_village_id) >= v_capacity then
    return json_build_object('ok', false, 'reason', 'VILLAGE_FULL');
  end if;

  v_secret := snowvill_new_secret();
  insert into snowvill_houses (village_id, slot, nickname, style, message, direction, claim_hash, created_by)
    values (p_village_id, p_slot, v_nick, p_style, v_msg, p_direction::smallint, snowvill_hash(v_secret), p_install_id)
    on conflict (village_id, slot) do nothing
    returning * into v_house;
  if v_house.id is null then
    return json_build_object('ok', false, 'reason', 'SLOT_TAKEN');
  end if;
  delete from snowvill_seats where village_id = p_village_id and slot = p_slot;
  return json_build_object('ok', true, 'claim_secret', v_secret, 'house', snowvill_house_json(v_house));
end $$;

create or replace function snowvill_claim_house(
  p_install_id uuid, p_village_id text, p_slot int, p_nickname text, p_style text, p_message text, p_direction int)
returns json language sql security definer set search_path = public as $$
  select snowvill_claim_core(p_install_id, p_village_id, p_slot, p_nickname, p_style, p_message, p_direction, null)
$$;

-- Move into the lot kept for you: the lot comes from the code.
create or replace function snowvill_claim_seat(
  p_install_id uuid, p_village_id text, p_seat text, p_nickname text, p_style text, p_message text, p_direction int)
returns json language plpgsql security definer set search_path = public as $$
declare
  v_slot smallint;
begin
  select slot into v_slot from snowvill_seats where village_id = p_village_id and code = p_seat;
  if v_slot is null then
    return json_build_object('ok', false, 'reason', 'SEAT_GONE');
  end if;
  return snowvill_claim_core(p_install_id, p_village_id, v_slot, p_nickname, p_style, p_message, p_direction, p_seat);
end $$;

-- What a personal link stands for (invite screen, link previews): the lot and the friend's name.
create or replace function snowvill_seat_lookup(p_village_id text, p_seat text)
returns json language sql stable security definer set search_path = public as $$
  select json_build_object('slot', s.slot, 'name', s.name)
  from snowvill_seats s join snowvill_villages v on v.id = s.village_id
  where s.village_id = p_village_id and s.code = p_seat and v.visibility = 'public'
$$;

-- ---------------------------------------------------------------- owner: keep / let go of a lot

create or replace function snowvill_owner_ok(p_village_id text, p_owner_secret text)
returns boolean language sql stable security definer set search_path = public, extensions as $$
  select coalesce((select owner_hash = snowvill_hash(p_owner_secret) or (auth.uid() is not null and owner_user = auth.uid())
                   from snowvill_villages where id = p_village_id), false)
$$;

-- Reserving the same lot again renames it and returns the same code (the owner's "copy link again").
create or replace function snowvill_set_seat(
  p_install_id uuid, p_village_id text, p_owner_secret text, p_slot int, p_name text)
returns json language plpgsql security definer set search_path = public, extensions as $$
declare
  v_name text := snowvill_clean_text(p_name, false);
  v_village snowvill_villages;
  v_code text;
begin
  if p_slot is null or p_slot not between 0 and 59 or char_length(v_name) not between 1 and 10
     or char_length(coalesce(p_owner_secret, '')) > 100 then
    raise exception 'invalid seat input' using errcode = '22023';
  end if;
  perform snowvill_rate_limit(p_install_id, 'seat', 20, 200);
  select * into v_village from snowvill_villages where id = p_village_id for update;
  if not found then
    return json_build_object('ok', false, 'reason', 'NOT_FOUND');
  end if;
  if not snowvill_owner_ok(p_village_id, p_owner_secret) then
    return json_build_object('ok', false, 'reason', 'FORBIDDEN');
  end if;
  if v_village.visibility = 'private' then
    return json_build_object('ok', false, 'reason', 'PRIVATE');
  end if;
  if not snowvill_slot_open(v_village.open_halves, p_slot) then
    return json_build_object('ok', false, 'reason', 'SLOT_LOCKED');
  end if;
  if exists (select 1 from snowvill_houses where village_id = p_village_id and slot = p_slot) then
    return json_build_object('ok', false, 'reason', 'SLOT_TAKEN');
  end if;
  insert into snowvill_seats (village_id, slot, name, code)
    values (p_village_id, p_slot, v_name, snowvill_new_seat_code())
    on conflict (village_id, slot) do update set name = excluded.name
    returning code into v_code;
  return json_build_object('ok', true, 'slot', p_slot, 'name', v_name, 'code', v_code);
end $$;

create or replace function snowvill_clear_seat(p_install_id uuid, p_village_id text, p_owner_secret text, p_slot int)
returns json language plpgsql security definer set search_path = public, extensions as $$
begin
  if char_length(coalesce(p_owner_secret, '')) > 100 then
    raise exception 'invalid seat input' using errcode = '22023';
  end if;
  perform snowvill_rate_limit(p_install_id, 'seat', 20, 200);
  if not snowvill_owner_ok(p_village_id, p_owner_secret) then
    return json_build_object('ok', false, 'reason', 'FORBIDDEN');
  end if;
  delete from snowvill_seats where village_id = p_village_id and slot = p_slot;
  return json_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------- reading a village (+ seats, never codes)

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
      'seats', coalesce((select json_agg(json_build_object('slot', s.slot, 'name', s.name) order by s.slot)
                         from snowvill_seats s where s.village_id = v.id), '[]'::json))
  else
    json_build_object('id', v.id, 'name', v.name, 'visibility', v.visibility, 'locked', true,
      'me', json_build_object('role', snowvill_role(v.id, auth.uid()), 'house_id', null))
  end
  from snowvill_villages v where v.id = p_village_id
$$;

revoke all on function snowvill_new_seat_code() from public, anon, authenticated, service_role;
revoke all on function snowvill_claim_core(uuid, text, int, text, text, text, int, text) from public, anon, authenticated, service_role;
revoke all on function snowvill_owner_ok(text, text) from public, anon, authenticated, service_role;
revoke all on function snowvill_claim_house(uuid, text, int, text, text, text, int) from public;
revoke all on function snowvill_claim_seat(uuid, text, text, text, text, text, int) from public;
revoke all on function snowvill_seat_lookup(text, text) from public;
revoke all on function snowvill_set_seat(uuid, text, text, int, text) from public;
revoke all on function snowvill_clear_seat(uuid, text, text, int) from public;
revoke all on function snowvill_get_village(text, text[]) from public;
grant execute on function snowvill_claim_house(uuid, text, int, text, text, text, int) to anon, authenticated;
grant execute on function snowvill_claim_seat(uuid, text, text, text, text, text, int) to anon, authenticated;
grant execute on function snowvill_seat_lookup(text, text) to anon, authenticated;
grant execute on function snowvill_set_seat(uuid, text, text, int, text) to anon, authenticated;
grant execute on function snowvill_clear_seat(uuid, text, text, int) to anon, authenticated;
grant execute on function snowvill_get_village(text, text[]) to anon, authenticated;
notify pgrst, 'reload schema';
