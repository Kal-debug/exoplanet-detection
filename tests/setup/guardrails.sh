#!/usr/bin/env bash
# Checks that the session guardrails are still in place, so a change can't quietly switch them off.
# Run by scripts/check.sh. Each failure prints what broke.
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 2
fail=0
bad() { echo "    guardrail: $*"; fail=1; }

# Scripts still parse
for f in scripts/check.sh .claude/hooks/on-stop.sh; do
  bash -n "$f" || bad "$f has a syntax error"
done

# The hook does nothing outside a cloud session
CLAUDE_CODE_REMOTE= bash .claude/hooks/on-stop.sh >/dev/null 2>&1 || bad "on-stop.sh should exit 0 outside a cloud session"

# Settings: the Stop hook and the deny rules that matter are still there
python3 - <<'PY' || fail=1
import json, sys
try:
    s = json.load(open(".claude/settings.json"))
except Exception as e:
    print(f"    guardrail: .claude/settings.json does not parse: {e}"); sys.exit(1)
ok = True
def bad(msg):
    global ok; ok = False; print(f"    guardrail: {msg}")
stop = [h for g in s.get("hooks", {}).get("Stop", []) for h in g.get("hooks", [])]
if not any(h.get("command") == "bash" and any("on-stop.sh" in a for a in h.get("args", [])) for h in stop):
    bad("Stop hook that runs .claude/hooks/on-stop.sh is missing")
deny = s.get("permissions", {}).get("deny", [])
for rule in ["Read(./.env)", "Edit(./scripts/check.sh)", "Edit(./.claude/hooks/**)",
             "Edit(./.claude/settings.json)", "Edit(./tests/acceptance/**)", "Bash(git reset --hard *)"]:
    if rule not in deny:
        bad(f"deny rule {rule} is missing")
sys.exit(0 if ok else 1)
PY

# test.env holds fake values only: every value must start with fake, test, localhost or http://localhost
if [ -f test.env ]; then
  while IFS='=' read -r key value; do
    case "$key" in ''|\#*) continue ;; esac
    case "$value" in fake*|test*|localhost*|http://localhost*|http://127.0.0.1*|'') ;;
      *) bad "test.env: $key does not look fake (values must start with fake, test or localhost)";;
    esac
  done < test.env
fi

exit $fail
