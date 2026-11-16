"""Puts the push hook secret (keychain snowvill-push-hook / service supabase) into Vault as snowvill_push_hook.
The trigger snowvill_houses_push sends it to the snowvill-push Edge Function, which compares it with
SNOWVILL_PUSH_HOOK. Prints only "ok" or the HTTP error, never the secret."""
import json, subprocess, sys, urllib.request

ref = sys.argv[1]
kc = lambda a, s: subprocess.run(["security", "find-generic-password", "-a", a, "-s", s, "-w"], capture_output=True, text=True, check=True).stdout.strip()
tok, hook = kc("snow-village-mgmt-token", "supabase"), kc("snowvill-push-hook", "supabase")
lit = "'" + hook.replace("'", "''") + "'"
sql = (f"do $h$ begin if exists (select 1 from vault.secrets where name = 'snowvill_push_hook') then "
       f"perform vault.update_secret((select id from vault.secrets where name = 'snowvill_push_hook'), {lit}); "
       f"else perform vault.create_secret({lit}, 'snowvill_push_hook'); end if; end $h$")
req = urllib.request.Request(f"https://api.supabase.com/v1/projects/{ref}/database/query", method="POST",
                             data=json.dumps({"query": sql}).encode(),
                             headers={"Authorization": f"Bearer {tok}", "Content-Type": "application/json"})
try:
    urllib.request.urlopen(req, timeout=60).read()
    print("ok")
except urllib.error.HTTPError as e:
    print("HTTP", e.code, e.read()[:200])
