# Review guide

A failure here means: the change doesn't do what its pull request says, it breaks something that worked, it can lose or leak data (real keys, user data, production writes), or it weakens a guardrail (`scripts/check.sh`, `tests/`, `.claude/`, `.github/`).

- Give a file and line for every finding, and say what goes wrong and when. No evidence, no finding.
- Skip anything CI already checks: tests, lint, types, build and formatting all run in `scripts/check.sh`.
- Report at most five nits, and label them as nits. Leave them out if there's a real problem to focus on.
- Flag any edit to the guardrail files above, even if it looks harmless.
