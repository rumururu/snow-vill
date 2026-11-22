#!/usr/bin/env bash
# Local SQL check for decoration items (20261123100000_snowvill_items.sql) on a throwaway Postgres cluster (no Docker).
# Applies EVERY snowvill migration in order. The Supabase-only pieces they touch are stubbed: auth.users + auth.uid()
# (from request.jwt.claims, like PostgREST), storage.buckets, cron.schedule, vault.decrypted_secrets (empty, so the
# push triggers do nothing) and net.http_post; the pg_net `create extension` line is skipped.
# Usage: supabase/tests/items_local.sh
set -u
cd "$(dirname "$0")/.."
PORT=${SNOWVILL_TEST_PORT:-55434}
DIR=$(mktemp -d "${TMPDIR:-/tmp}/snowvill-pg.XXXXXX")
cleanup() { pg_ctl -D "$DIR/data" -m immediate stop >/dev/null 2>&1; rm -rf "$DIR"; }
trap cleanup EXIT

initdb -D "$DIR/data" -U postgres --auth=trust >/dev/null || exit 1
pg_ctl -D "$DIR/data" -o "-p $PORT -k $DIR -c listen_addresses=''" -l "$DIR/log" start -w >/dev/null || { cat "$DIR/log"; exit 1; }
PSQL=(psql -h "$DIR" -p "$PORT" -U postgres -d postgres -X -q -tA -v VERBOSITY=sqlstate)

"${PSQL[@]}" -v ON_ERROR_STOP=1 >/dev/null <<'SQL' || exit 1
create role anon nologin; create role authenticated nologin; create role service_role nologin bypassrls;
create schema extensions; create extension pgcrypto schema extensions;
grant usage on schema public, extensions to anon, authenticated, service_role;
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public grant all on functions to anon, authenticated, service_role;
alter default privileges in schema public grant all on sequences to anon, authenticated, service_role;
-- Supabase stand-ins
create schema auth; create schema storage; create schema cron; create schema vault; create schema net;
grant usage on schema auth to anon, authenticated, service_role;
create table auth.users (id uuid primary key, aud text, role text, email text, instance_id uuid);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claims', true)::json ->> 'sub', '')::uuid $$;
grant execute on function auth.uid() to anon, authenticated, service_role;
create table storage.buckets (id text primary key, name text, public boolean, file_size_limit bigint, allowed_mime_types text[]);
create table storage.objects (id uuid primary key default gen_random_uuid(), bucket_id text, name text);
create function cron.schedule(a text, b text, c text) returns bigint language sql as $$ select 1::bigint $$;
create table vault.decrypted_secrets (name text, decrypted_secret text);
create function net.http_post(url text, body jsonb default '{}', params jsonb default '{}', headers jsonb default '{}', timeout_milliseconds int default 1000)
  returns bigint language sql as $$ select 1::bigint $$;
SQL
for m in migrations/2026*_snowvill_*.sql; do
  grep -v "create extension if not exists pg_net" "$m" | PGOPTIONS="-c client_min_messages=warning" "${PSQL[@]}" -v ON_ERROR_STOP=1 >/dev/null || { echo "migration failed: $m"; exit 1; }
done

pass=0; fail=0
ok() { if [ "$1" = "$2" ]; then pass=$((pass+1)); echo "  ✅ $3"; else fail=$((fail+1)); echo "  ❌ $3 (expected [$2], got [$1])"; fi; }
# sql ROLE QUERY [USER] → value, or "ERR:<sqlstate>"; USER (uuid) = signed-in caller, as PostgREST sets it.
sql() {
  local out claims='{"role":"anon"}'
  [ -n "${3:-}" ] && claims="{\"sub\":\"$3\",\"role\":\"authenticated\"}"
  out=$("${PSQL[@]}" -c "select set_config('request.jwt.claims', '$claims', false);" -c "set role $1;" -c "$2" 2>&1 | sed 1d)
  if [[ "$out" == *ERROR:* ]]; then echo "ERR:$(echo "$out" | grep -o 'ERROR: *[0-9A-Z]*' | head -1 | awk '{print $2}')"; else echo "$out"; fi
}
j() { python3 -c "import json,sys;d=json.loads(sys.argv[1]);print(eval(sys.argv[2]))" "$1" "$2"; }

A=11111111-1111-1111-1111-111111111111
B=22222222-2222-2222-2222-222222222222
U=44444444-4444-4444-4444-444444444444
"${PSQL[@]}" -c "insert into auth.users (id) values ('$U')" >/dev/null

echo "1. every migration applies; a new village has no items"
R=$(sql anon "select snowvill_create_village('$A', '아이템 마을')"); V=$(j "$R" "d['id']"); O=$(j "$R" "d['owner_secret']")
G=$(sql anon "select snowvill_get_village('$V')")
ok "$(j "$G" "d['items']")" "[]" "get_village returns items: []"
ok "$(j "$G" "d['decor']")" "{}" "decor still returned"

echo "2. owner places items with the look (one call)"
ITEMS='[{"k":"lamp","at":[9.5,7.25]},{"k":"snowman_lantern","at":[-40,40]},{"k":"fir","at":[8,11]}]'
R=$(sql anon "select snowvill_set_village_look('$A', '$V', '$O', 'brick', '{\"d0-decor0\": [7, 9]}', '$ITEMS')")
ok "$(j "$R" "(d['ok'], d['items'])")" "(True, [{'k': 'lamp', 'at': [9.5, 7.25]}, {'k': 'snowman_lantern', 'at': [-40, 40]}, {'k': 'fir', 'at': [8, 11]}])" "saved and returned"
G=$(sql anon "select snowvill_get_village('$V')")
ok "$(j "$G" "(d['path_style'], d['decor'], [x['k'] for x in d['items']])")" "('brick', {'d0-decor0': [7, 9]}, ['lamp', 'snowman_lantern', 'fir'])" "stored with path style and decor"

echo "3. the old 5-argument call keeps the items; null keeps; [] clears"
ok "$(j "$(sql anon "select snowvill_set_village_look('$A', '$V', '$O', 'snow', '{}')")" "(d['ok'], len(d['items']))")" "(True, 3)" "5 arguments → items kept"
ok "$(j "$(sql anon "select snowvill_set_village_look('$A', '$V', '$O', 'snow', '{}', null)")" "len(d['items'])")" 3 "SQL null → items kept"
ok "$(j "$(sql anon "select snowvill_set_village_look('$A', '$V', '$O', 'snow', '{}', 'null'::jsonb)")" "len(d['items'])")" 3 "JSON null → items kept"
ok "$(j "$(sql anon "select snowvill_get_village('$V')")" "(d['path_style'], len(d['items']))")" "('snow', 3)" "path style changed, items kept"
ok "$(j "$(sql anon "select snowvill_set_village_look('$A', '$V', '$O', 'snow', '{}', '[]')")" "d['items']")" "[]" "[] removes every item"

echo "4. limits and shape (22023)"
TWELVE=$(python3 -c "import json;print(json.dumps([{'k':'rock','at':[n,n]} for n in range(12)]))")
THIRTEEN=$(python3 -c "import json;print(json.dumps([{'k':'rock','at':[n,n]} for n in range(13)]))")
ok "$(j "$(sql anon "select snowvill_set_village_look('$A', '$V', '$O', 'snow', '{}', '$TWELVE')")" "len(d['items'])")" 12 "12 items ok"
ok "$(sql anon "select snowvill_set_village_look('$A', '$V', '$O', 'snow', '{}', '$THIRTEEN')")" "ERR:22023" "13 items → 22023"
bad() { ok "$(sql anon "select snowvill_set_village_look('$A', '$V', '$O', 'snow', '{}', '$1')")" "ERR:22023" "$2"; }
bad '[{"k":"castle","at":[1,1]}]' "unknown kind → 22023"
bad '[{"k":"rock","at":[41,0]}]' "coordinate out of range → 22023"
bad '[{"k":"rock","at":[1,2,3]}]' "three coordinates → 22023"
bad '[{"k":"rock","at":["1",2]}]' "string coordinate → 22023"
bad '[{"k":"rock","at":[1,2],"color":"red"}]' "extra field → 22023"
bad '[{"k":"rock"}]' "missing spot → 22023"
bad '[{"k":1,"at":[1,2]}]' "kind not a string → 22023"
bad '["rock"]' "entry not an object → 22023"
bad '{"k":"rock","at":[1,2]}' "items not an array → 22023"
ok "$(j "$(sql anon "select snowvill_get_village('$V')")" "len(d['items'])")" 12 "rejected calls leave the items"

echo "5. owner only"
ok "$(j "$(sql anon "select snowvill_set_village_look('$B', '$V', 'wrong-secret', 'snow', '{}', '[]')")" "d['reason']")" FORBIDDEN "wrong secret → FORBIDDEN"
ok "$(j "$(sql anon "select snowvill_get_village('$V')")" "len(d['items'])")" 12 "items unchanged"
R=$(sql authenticated "select snowvill_create_village('$B', '계정 마을')" "$U"); VU=$(j "$R" "d['id']")
ok "$(j "$(sql authenticated "select snowvill_set_village_look('$B', '$VU', null, 'dirt', '{}', '[{\"k\":\"sled\",\"at\":[9,9]}]')" "$U")" "d['ok']")" True "signed-in owner, no secret"
ok "$(j "$(sql authenticated "select snowvill_set_village_look('$B', '$VU', null, 'dirt', '{}', '[]')" "$A")" "d['reason']")" FORBIDDEN "another signed-in user → FORBIDDEN"
ok "$(j "$(sql anon "select snowvill_get_village('$VU')")" "d['items']")" "[{'k': 'sled', 'at': [9, 9]}]" "visitors see the items"

echo "6. privileges"
ok "$(sql anon "select snowvill_valid_items('[]')")" "ERR:42501" "validator not callable by anon"
ok "$(sql authenticated "select snowvill_valid_items('[]')")" "ERR:42501" "validator not callable by authenticated"
ok "$("${PSQL[@]}" -c "select count(*) from pg_proc where proname = 'snowvill_set_village_look'")" 1 "one set_village_look (no ambiguous overload)"
ok "$("${PSQL[@]}" -c "update snowvill_villages set items='{}' where id='$V'" 2>&1 | grep -o 23514)" 23514 "column check rejects a non-array"

echo "result: $pass passed, $fail failed"
[ "$fail" = 0 ]
