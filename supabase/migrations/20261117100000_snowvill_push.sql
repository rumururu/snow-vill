-- Push notification to a village owner when a friend moves in (app only).
-- * the app registers its device token with snowvill_set_push_token (install id, signed-in user if any)
-- * a new house fires snowvill-push (Edge Function) through pg_net; the function asks
--   snowvill_push_targets for the owner's devices and sends FCM (Android) / APNs (iOS)
-- * the hook secret lives in Vault (name snowvill_push_hook) and in the function's SNOWVILL_PUSH_HOOK
-- Tokens hold no personal data beyond the device token; deleting the account or the app's data removes them.
create extension if not exists pg_net with schema extensions;

create table if not exists snowvill_push_tokens (
  token text primary key check (char_length(token) between 20 and 4096),
  platform text not null check (platform in ('ios', 'android')),
  install_id uuid not null,
  user_id uuid references auth.users (id) on delete cascade,
  lang text not null default 'en' check (lang ~ '^[a-z]{2}$'),
  updated_at timestamptz not null default now()
);
create index if not exists snowvill_push_tokens_install on snowvill_push_tokens (install_id);
create index if not exists snowvill_push_tokens_user on snowvill_push_tokens (user_id);
alter table snowvill_push_tokens enable row level security;
revoke all on snowvill_push_tokens from public, anon, authenticated;

-- One token per install and platform; a signed-in caller's account is attached so the owner hears
-- about their villages on every device they signed in on.
create or replace function snowvill_set_push_token(p_install_id uuid, p_platform text, p_token text, p_lang text)
returns void language plpgsql security definer set search_path = public, auth as $$
declare
  v_lang text := case when p_lang ~ '^[a-z]{2}$' then p_lang else 'en' end;
begin
  if p_platform not in ('ios', 'android') or p_token is null or char_length(p_token) not between 20 and 4096
     or p_token !~ '^[A-Za-z0-9_:.\-]+$' then
    raise exception 'invalid token' using errcode = '22023';
  end if;
  perform snowvill_rate_limit(p_install_id, 'push_token', 5, 30);
  delete from snowvill_push_tokens where install_id = p_install_id and platform = p_platform and token <> p_token;
  insert into snowvill_push_tokens (token, platform, install_id, user_id, lang)
    values (p_token, p_platform, p_install_id, auth.uid(), v_lang)
    on conflict (token) do update set platform = excluded.platform, install_id = excluded.install_id,
      user_id = excluded.user_id, lang = excluded.lang, updated_at = now();
end $$;

-- Who to tell about a new house: the village owner's devices, unless the owner built it.
create or replace function snowvill_push_targets(p_house_id uuid)
returns json language sql stable security definer set search_path = public as $$
  select json_build_object(
    'village_id', v.id, 'village', v.name, 'nickname', h.nickname,
    'tokens', coalesce((select json_agg(json_build_object('token', t.token, 'platform', t.platform, 'lang', t.lang))
                        from snowvill_push_tokens t
                        where t.install_id = v.created_by or (v.owner_user is not null and t.user_id = v.owner_user)), '[]'::json))
  from snowvill_houses h join snowvill_villages v on v.id = h.village_id
  where h.id = p_house_id
    and h.created_by <> v.created_by
    and (v.owner_user is null or h.user_id is distinct from v.owner_user)
$$;

create or replace function snowvill_drop_push_tokens(p_tokens text[])
returns void language sql security definer set search_path = public as $$
  delete from snowvill_push_tokens where token = any (p_tokens)
$$;

create or replace function snowvill_drop_push_install(p_install_id uuid)
returns void language sql security definer set search_path = public as $$
  delete from snowvill_push_tokens where install_id = p_install_id
$$;

create or replace function snowvill_houses_push()
returns trigger language plpgsql security definer set search_path = public, extensions, vault as $$
declare
  v_secret text := (select decrypted_secret from vault.decrypted_secrets where name = 'snowvill_push_hook');
begin
  if v_secret is not null then
    perform net.http_post(
      url := 'https://hbpazldzkmkcawfppiiq.supabase.co/functions/v1/snowvill-push',
      headers := jsonb_build_object('Content-Type', 'application/json', 'Authorization', v_secret),
      body := jsonb_build_object('house_id', new.id));
  end if;
  return new;
exception when others then
  return new; -- a failed notification never blocks moving in
end $$;

drop trigger if exists snowvill_houses_push on snowvill_houses;
create trigger snowvill_houses_push after insert on snowvill_houses
  for each row execute function snowvill_houses_push();

-- Account deletion also forgets the account's devices (tokens tied to the user cascade too).
create or replace function snowvill_delete_account(p_user uuid)
returns setof text language plpgsql security definer set search_path = public, auth as $$
begin
  return query
    select h.photo_path from snowvill_houses h join snowvill_villages v on v.id = h.village_id
    where (v.owner_user = p_user or h.user_id = p_user) and h.photo_path is not null;
  delete from snowvill_push_tokens where user_id = p_user;
  delete from snowvill_villages where owner_user = p_user;
  delete from snowvill_houses where user_id = p_user;
  delete from snowvill_members where user_id = p_user;
  delete from auth.users where id = p_user;
end $$;

revoke all on function snowvill_set_push_token(uuid, text, text, text) from public;
grant execute on function snowvill_set_push_token(uuid, text, text, text) to anon, authenticated;
revoke all on function snowvill_push_targets(uuid) from public, anon, authenticated;
revoke all on function snowvill_drop_push_tokens(text[]) from public, anon, authenticated;
revoke all on function snowvill_drop_push_install(uuid) from public, anon, authenticated;
revoke all on function snowvill_houses_push() from public, anon, authenticated;
grant execute on function snowvill_push_targets(uuid) to service_role;
grant execute on function snowvill_drop_push_tokens(text[]) to service_role;
grant execute on function snowvill_drop_push_install(uuid) to service_role;
