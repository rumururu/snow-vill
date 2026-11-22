-- Decoration items (docs/13-decor-items.md, owner 2026-11-22): the village owner places up to 12 items from a
-- fixed list (existing sprites) in the look editor. Works in every village, free ones included. Residents and
-- visitors see them; only the owner (owner secret or signed-in owner) changes them, with the path style and the
-- moved decorations in one call.
--
-- villages.items: [ { "k": <kind>, "at": [i, j] }, … ] — ground tiles, same coordinates as decor; at most 12;
--   kinds: lamp, bench, sled, snowman_lantern, bush, signpost, fir, pines, rock; |i|, |j| ≤ 40. Objects carry
--   only "k" and "at". Placement rules (not on a house, path, landmark or another decoration, inside an opened
--   district or on the plaza) are checked by the clients; the server only bounds the shape (same as decor).

alter table snowvill_villages add column if not exists items jsonb not null default '[]'::jsonb
  check (jsonb_typeof(items) = 'array');

create or replace function snowvill_valid_items(p jsonb)
returns boolean language plpgsql immutable set search_path = public as $$
declare
  e jsonb;
begin
  if p is null or jsonb_typeof(p) <> 'array' or jsonb_array_length(p) > 12 then
    return false;
  end if;
  for e in select value from jsonb_array_elements(p) loop
    if jsonb_typeof(e) <> 'object' then
      return false;
    end if;
    if exists (select 1 from jsonb_object_keys(e) k where k not in ('k', 'at')) then
      return false;
    end if;
    if jsonb_typeof(e -> 'k') is distinct from 'string'
       or (e ->> 'k') not in ('lamp', 'bench', 'sled', 'snowman_lantern', 'bush', 'signpost', 'fir', 'pines', 'rock') then
      return false;
    end if;
    if jsonb_typeof(e -> 'at') is distinct from 'array' or jsonb_array_length(e -> 'at') <> 2 then
      return false;
    end if;
    if jsonb_typeof(e -> 'at' -> 0) <> 'number' or jsonb_typeof(e -> 'at' -> 1) <> 'number' then
      return false;
    end if;
    if abs((e -> 'at' ->> 0)::numeric) > 40 or abs((e -> 'at' ->> 1)::numeric) > 40 then
      return false;
    end if;
  end loop;
  return true;
end $$;

-- ---------------------------------------------------------------- owner look: + items

-- The old 5-argument version is replaced (keeping both would make 5-argument calls ambiguous). Callers that
-- still send 5 arguments (older app builds) reach this one: p_items defaults to null = keep the current items.
drop function if exists snowvill_set_village_look(uuid, text, text, text, jsonb);

create or replace function snowvill_set_village_look(
  p_install_id uuid, p_village_id text, p_owner_secret text, p_path_style text, p_decor jsonb, p_items jsonb default null)
returns json language plpgsql security definer set search_path = public, extensions as $$
declare
  v_hash bytea;
  v_owner uuid;
  v_items jsonb;
begin
  if p_items is not null and jsonb_typeof(p_items) = 'null' then
    p_items := null;
  end if;
  if p_path_style is null or p_path_style not in ('dirt', 'stones', 'brick', 'snow')
     or p_decor is null or not snowvill_valid_decor(p_decor)
     or (p_items is not null and not snowvill_valid_items(p_items))
     or char_length(coalesce(p_owner_secret, '')) > 100 then
    raise exception 'invalid look input' using errcode = '22023';
  end if;
  perform snowvill_rate_limit(p_install_id, 'look', 10, 200);
  select owner_hash, owner_user into v_hash, v_owner from snowvill_villages where id = p_village_id for update;
  if not found then
    return json_build_object('ok', false, 'reason', 'NOT_FOUND');
  end if;
  if not (v_hash = snowvill_hash(p_owner_secret) or (auth.uid() is not null and v_owner = auth.uid())) then
    return json_build_object('ok', false, 'reason', 'FORBIDDEN');
  end if;
  update snowvill_villages set path_style = p_path_style, decor = p_decor, items = coalesce(p_items, items)
    where id = p_village_id
    returning items into v_items;
  return json_build_object('ok', true, 'path_style', p_path_style, 'decor', p_decor, 'items', v_items);
end $$;

-- ---------------------------------------------------------------- village fetch: + items

-- Same as 20261122100000_snowvill_snowman.sql, plus 'items'.
create or replace function snowvill_get_village(p_village_id text, p_secrets text[] default null)
returns json language sql stable security definer set search_path = public as $$
  select case when snowvill_can_view(v.id, auth.uid(), p_secrets) then
    json_build_object('id', v.id, 'name', v.name, 'created_at', v.created_at, 'capacity', v.capacity,
      'open_halves', v.open_halves, 'path_style', v.path_style, 'decor', v.decor, 'items', v.items, 'visibility', v.visibility,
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

revoke all on function snowvill_valid_items(jsonb) from public, anon, authenticated, service_role;
revoke all on function snowvill_set_village_look(uuid, text, text, text, jsonb, jsonb) from public;
grant execute on function snowvill_set_village_look(uuid, text, text, text, jsonb, jsonb) to anon, authenticated;
revoke all on function snowvill_get_village(text, text[]) from public;
grant execute on function snowvill_get_village(text, text[]) to anon, authenticated;
notify pgrst, 'reload schema';
