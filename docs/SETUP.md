# Setting up a new project from this template

The template sets up the repo side. The steps below are the parts that live outside the repo, so a new project needs them once.
Checked against Claude Code 2.1.352 (December 2026).

## 1. Fill in the repo (in the first session)

- `CLAUDE.md`: write the "About this project" section. Keep it to what the code can't show.
- `scripts/check.sh`: add a services section if tests need a database or queue. Node and Python projects are detected on their own.
- `test.env`: fake values for every variable the app reads.
- `.claude/skills/verify/SKILL.md`: how to start the app and what to try.
- `.github/CODEOWNERS`: add the project's risky paths (migrations, auth, payments, deploy config).
- `.claude/settings.json`: add deny rules for the project's own deploy or data tools.

## 2. Your own settings, on your computer (`~/.claude/settings.json`)

Sessions can't edit this file and it doesn't come along to the cloud. Merge in:

```json
{
  "autoMode": {
    "environment": [
      "$defaults",
      "Trusted source control: github.com/Kal-debug and its repositories",
      "Trusted data sources: NASA MAST (mast.stsci.edu, archive.stsci.edu) and the NASA Exoplanet Archive"
    ]
  },
  "permissions": {
    "deny": [
      "Read(~/.ssh/**)",
      "Read(~/.aws/**)",
      "Read(~/.config/gh/**)",
      "Read(~/.npmrc)",
      "Read(~/.claude.json)"
    ]
  },
  "sandbox": {
    "enabled": true,
    "failIfUnavailable": true,
    "allowUnsandboxedCommands": false,
    "autoAllowBashIfSandboxed": false
  }
}
```

- Also add a `sandbox.credentials.envVars` entry with mode `"deny"` for every token your shell exports (run `env | cut -d= -f1` to list the names; for example `GITHUB_TOKEN`, `SUPABASE_ACCESS_TOKEN`, `VERCEL_TOKEN`). This version takes object entries with a `mode` of `"deny"` or `"mask"`, but the exact field names couldn't be confirmed, so run `/doctor` afterwards: it flags any entry it can't read.
- Never put the test runner in `sandbox.excludedCommands`.
- Skip the sandbox block on native Windows (WSL is fine).
- If you have old `permissions.allow` rules you no longer need, remove them: allow rules skip the auto mode classifier.

Then run, in Claude Code on your computer: `/doctor prompt-audit`, `/permissions` (to review what's left), and `/auto-mode-setup`.

## 3. Cloud environment (claude.ai → Claude Code → Environments)

Already created: **exoplanet-detection** (personal).

- **Network:** Limited, package managers and MCP servers allowed, plus exactly `mast.stsci.edu`, `archive.stsci.edu` (TESS light curves) and `exoplanetarchive.ipac.caltech.edu` (TOI labels). No keys are needed: public TESS data is open.
- **Setup script:** creates `.venv` and installs the project with its dev tools (about 25 seconds).
- **Environment variables:** `APP_ENV=test`, the same fake value as `test.env`.
- **If you add hosts later** (for example a GPU service or experiment tracker), add only that host, and put any real key in as a network secret scoped to it.

## 4. GitHub (repo Settings)

- **Branch rules for `main`:** require a pull request, require the status check `check`, require conversations resolved, require branches up to date, and don't allow bypassing (include administrators). On a free account these are only available for **public** repos. For private ones, the stop hook, CI and the deny rules are the guard.
- **Code owner review:** skip while you work alone.
- **Deploy keys:** put them in a GitHub environment (Settings → Environments) limited to the `main` branch, never in plain repository secrets.
- **Claude reviewer:** run `/install-github-app` in Claude Code and pick this repo. It adds the review workflow and its secret, and the reviewer reads `REVIEW.md`.
- **Deploys:** if Vercel (or anything else) deploys on merge to `main`, the branch rules above are what stand between a pull request and production.

## 5. Project instructions (if you use Projects)

Cloud threads don't load the repo's deny rules or hooks, so paste this into the project's instructions:

> Done means `bash scripts/check.sh` passes, the acceptance tests for the task pass unchanged, and the work is on its own branch with a pull request that is not merged.
> Off limits: deploying, publishing, merging, real keys or production data, and editing `scripts/check.sh`, `tests/`, `.claude/` or `.github/`. If something blocks you, stop and say what it is.

## 6. First task

1. Write the acceptance tests for the task in `tests/acceptance/` and review them yourself before any code changes.
2. Copy `prompts/first-task.txt`, fill it in, and start a cloud session with it.
