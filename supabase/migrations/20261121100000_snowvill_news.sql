-- "Since you last looked" and following up on kept spots.
-- * gifts in a house now carry their time ('at'), so a returning resident hears about new gifts at their door
-- * seats carry 'since' (when the owner kept the lot), so the owner sees how long a friend has not come
-- * a move-in through a kept spot is marked (houses.from_seat), so the owner's push says
--   "{friend} moved into the spot you kept" instead of the plain move-in message
alter table snowvill_houses add column if not exists from_seat boolean not null default false;

create or replace function snowvill_house_json(h snowvill_houses)
returns json language sql stable set search_path = public as $$
  select json_build_object('id', h.id, 'slot', h.slot, 'nickname', h.nickname, 'style', h.style,
    'direction', h.direction, 'message', h.message, 'has_photo', h.photo_path is not null, 'created_at', h.created_at,
    'gifts', coalesce((select json_agg(json_build_object('kind', g.kind, 'from', f.nickname, 'from_house', g.from_house,
                                                         'at', g.created_at)
                                       order by g.created_at)
                       from snowvill_gifts g join snowvill_houses f on f.id = g.from_house
                       where g.to_house = h.id), '[]'::json))
$$;

-- Same as 20261120100000_snowvill_seats.sql, plus from_seat on the new house.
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
  insert into snowvill_houses (village_id, slot, nickname, style, message, direction, claim_hash, created_by, from_seat)
    values (p_village_id, p_slot, v_nick, p_style, v_msg, p_direction::smallint, snowvill_hash(v_secret), p_install_id,
            v_seat is not null)
    on conflict (village_id, slot) do nothing
    returning * into v_house;
  if v_house.id is null then
    return json_build_object('ok', false, 'reason', 'SLOT_TAKEN');
  end if;
  delete from snowvill_seats where village_id = p_village_id and slot = p_slot;
  return json_build_object('ok', true, 'claim_secret', v_secret, 'house', snowvill_house_json(v_house));
end $$;

create or replace function snowvill_push_targets(p_house_id uuid)
returns json language sql stable security definer set search_path = public as $$
  select json_build_object(
    'village_id', v.id, 'village', v.name, 'nickname', h.nickname, 'seat', h.from_seat,
    'tokens', coalesce((select json_agg(json_build_object('token', t.token, 'platform', t.platform, 'lang', t.lang))
                        from snowvill_push_tokens t
                        where t.install_id = v.created_by or (v.owner_user is not null and t.user_id = v.owner_user)), '[]'::json))
  from snowvill_houses h join snowvill_villages v on v.id = h.village_id
  where h.id = p_house_id
    and h.created_by <> v.created_by
    and (v.owner_user is null or h.user_id is distinct from v.owner_user)
$$;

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
                         from snowvill_seats s where s.village_id = v.id), '[]'::json))
  else
    json_build_object('id', v.id, 'name', v.name, 'visibility', v.visibility, 'locked', true,
      'me', json_build_object('role', snowvill_role(v.id, auth.uid()), 'house_id', null))
  end
  from snowvill_villages v where v.id = p_village_id
$$;

revoke all on function snowvill_house_json(snowvill_houses) from public, anon, authenticated, service_role;
revoke all on function snowvill_claim_core(uuid, text, int, text, text, text, int, text) from public, anon, authenticated, service_role;
revoke all on function snowvill_push_targets(uuid) from public, anon, authenticated;
grant execute on function snowvill_push_targets(uuid) to service_role;
revoke all on function snowvill_get_village(text, text[]) from public;
grant execute on function snowvill_get_village(text, text[]) to anon, authenticated;
notify pgrst, 'reload schema';
