-- Neighbors leave a small gift (snowman, present, cocoa, star) in front of another house in the same village.
-- * fixed stickers only (no text), one per (giver house, receiver house); sending again changes the kind
-- * the giver proves their house with its claim secret (guest) or by being the signed-in resident
-- * get_village shows each house's gifts with the giver's nickname (already public inside the village)
-- * a new gift notifies the receiver's devices through snowvill-push (same pg_net hook as move-ins)
create table if not exists snowvill_gifts (
  id bigint generated always as identity primary key,
  village_id text not null references snowvill_villages (id) on delete cascade,
  to_house uuid not null references snowvill_houses (id) on delete cascade,
  from_house uuid not null references snowvill_houses (id) on delete cascade,
  kind text not null check (kind in ('snowman', 'gift', 'cocoa', 'star')),
  created_at timestamptz not null default now(),
  unique (to_house, from_house),
  check (to_house <> from_house)
);
create index if not exists snowvill_gifts_to on snowvill_gifts (to_house);
alter table snowvill_gifts enable row level security;
revoke all on snowvill_gifts from public, anon, authenticated;
revoke all on sequence snowvill_gifts_id_seq from public, anon, authenticated;

create or replace function snowvill_house_json(h snowvill_houses)
returns json language sql stable set search_path = public as $$
  select json_build_object('id', h.id, 'slot', h.slot, 'nickname', h.nickname, 'style', h.style,
    'direction', h.direction, 'message', h.message, 'has_photo', h.photo_path is not null, 'created_at', h.created_at,
    'gifts', coalesce((select json_agg(json_build_object('kind', g.kind, 'from', f.nickname, 'from_house', g.from_house)
                                       order by g.created_at)
                       from snowvill_gifts g join snowvill_houses f on f.id = g.from_house
                       where g.to_house = h.id), '[]'::json))
$$;

create or replace function snowvill_send_gift(p_install_id uuid, p_to_house uuid, p_kind text, p_secret text)
returns json language plpgsql security definer set search_path = public, extensions, auth as $$
declare
  v_village text;
  v_from uuid;
begin
  if p_kind not in ('snowman', 'gift', 'cocoa', 'star') or char_length(coalesce(p_secret, '')) > 100 then
    raise exception 'invalid gift' using errcode = '22023';
  end if;
  perform snowvill_rate_limit(p_install_id, 'gift', 10, 100);
  select village_id into v_village from snowvill_houses where id = p_to_house;
  if v_village is null then
    return json_build_object('ok', false, 'reason', 'NOT_FOUND');
  end if;
  select h.id into v_from from snowvill_houses h
    where h.village_id = v_village
      and ((p_secret is not null and h.claim_hash = snowvill_hash(p_secret)) or (auth.uid() is not null and h.user_id = auth.uid()))
    limit 1;
  if v_from is null then
    return json_build_object('ok', false, 'reason', 'NOT_RESIDENT');
  end if;
  if v_from = p_to_house then
    return json_build_object('ok', false, 'reason', 'OWN_HOUSE');
  end if;
  insert into snowvill_gifts (village_id, to_house, from_house, kind) values (v_village, p_to_house, v_from, p_kind)
    on conflict (to_house, from_house) do update set kind = excluded.kind;
  return json_build_object('ok', true);
end $$;

-- Who to tell about a new gift: the receiving house's devices (its install, its signed-in account).
create or replace function snowvill_gift_push_targets(p_gift_id bigint)
returns json language sql stable security definer set search_path = public as $$
  select json_build_object(
    'village_id', g.village_id, 'village', v.name, 'nickname', f.nickname, 'kind', g.kind,
    'tokens', coalesce((select json_agg(json_build_object('token', t.token, 'platform', t.platform, 'lang', t.lang))
                        from snowvill_push_tokens t
                        where t.install_id = r.created_by or (r.user_id is not null and t.user_id = r.user_id)), '[]'::json))
  from snowvill_gifts g
  join snowvill_houses r on r.id = g.to_house
  join snowvill_houses f on f.id = g.from_house
  join snowvill_villages v on v.id = g.village_id
  where g.id = p_gift_id
$$;

create or replace function snowvill_gifts_push()
returns trigger language plpgsql security definer set search_path = public, extensions, vault as $$
declare
  v_secret text := (select decrypted_secret from vault.decrypted_secrets where name = 'snowvill_push_hook');
begin
  if v_secret is not null then
    perform net.http_post(
      url := 'https://hbpazldzkmkcawfppiiq.supabase.co/functions/v1/snowvill-push',
      headers := jsonb_build_object('Content-Type', 'application/json', 'Authorization', v_secret),
      body := jsonb_build_object('gift_id', new.id));
  end if;
  return new;
exception when others then
  return new;
end $$;

drop trigger if exists snowvill_gifts_push on snowvill_gifts;
create trigger snowvill_gifts_push after insert on snowvill_gifts
  for each row execute function snowvill_gifts_push();

revoke all on function snowvill_house_json(snowvill_houses) from public, anon, authenticated, service_role;
revoke all on function snowvill_send_gift(uuid, uuid, text, text) from public;
grant execute on function snowvill_send_gift(uuid, uuid, text, text) to anon, authenticated;
revoke all on function snowvill_gift_push_targets(bigint) from public, anon, authenticated;
grant execute on function snowvill_gift_push_targets(bigint) to service_role;
revoke all on function snowvill_gifts_push() from public, anon, authenticated;
