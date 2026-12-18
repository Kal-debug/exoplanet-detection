#!/usr/bin/env bash
# scripts/check.sh: every check that decides whether work is done.
# The stop hook, CI and people all run this same file. It exits 0 only if every step passes.
# Works from a fresh clone on Ubuntu: it installs what it needs and starts its own services.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

# Fake values only. Real keys never belong in this repo (see test.env).
if [ -f test.env ]; then set -a; . ./test.env; set +a; fi
export CI=true

failed=()
step() {
  local name=$1; shift
  echo "==> $name"
  if "$@"; then echo "    ok"; else echo "    FAILED: $name"; failed+=("$name"); fi
}
has_npm_script() { node -e "process.exit(require('./package.json').scripts?.['$1'] ? 0 : 1)" 2>/dev/null; }

# --- Services ----------------------------------------------------------------------------
# Start anything the tests need (database, queue...) here and stop it on exit, e.g.:
#   docker compose -f compose.test.yaml up -d --wait
#   trap 'docker compose -f compose.test.yaml down -v' EXIT
# Point tests at these local services through test.env, never at real ones.

# --- The setup itself ----------------------------------------------------------------------
for t in tests/setup/*.sh; do
  [ -e "$t" ] && step "setup: $(basename "$t" .sh)" bash "$t"
done

# --- Node ----------------------------------------------------------------------------------
if [ -f package.json ]; then
  if [ ! -d node_modules ]; then
    if [ -f package-lock.json ]; then step "npm ci" npm ci --no-audit --no-fund
    else step "npm install" npm install --no-audit --no-fund; fi
  fi
  has_npm_script lint      && step "npm run lint"      npm run lint
  has_npm_script typecheck && step "npm run typecheck" npm run typecheck
  has_npm_script test      && step "npm test"          npm test
  has_npm_script build     && step "npm run build"     npm run build
fi

# --- Python --------------------------------------------------------------------------------
if [ -f pyproject.toml ] || [ -f requirements.txt ]; then
  if [ ! -d .venv ]; then
    step "python venv" python3 -m venv .venv
    if [ -f requirements.txt ]; then step "pip install" .venv/bin/pip install -q -r requirements.txt
    else step "pip install" .venv/bin/pip install -q -e '.[dev]'; fi
  fi
  if [ -x .venv/bin/ruff ]; then
    step "ruff check"  .venv/bin/ruff check .
    step "ruff format" .venv/bin/ruff format --check .
  fi
  step "pytest" .venv/bin/python -m pytest -q
fi

# --- Result --------------------------------------------------------------------------------
if [ ${#failed[@]} -gt 0 ]; then
  echo
  echo "check.sh: ${#failed[@]} step(s) failed:"
  printf '  - %s\n' "${failed[@]}"
  exit 1
fi
echo
echo "check.sh: all checks passed"
