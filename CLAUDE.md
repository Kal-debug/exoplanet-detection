# CLAUDE.md

Run every check with `bash scripts/check.sh`. It's the same command the stop hook and CI run, so work isn't done until it passes.

## About this project
Trains a model on NASA TESS light curves (star brightness over time) to find the small, periodic dips a passing planet makes, and to tell real planets from noise and look-alikes (eclipsing binaries, stellar variability, instrument systematics). Solo research project: nothing is deployed and nobody else depends on it.

- Data comes from MAST (light curves, via `lightkurve`) and the NASA Exoplanet Archive (TOI dispositions such as KP/CP = planet, FP = false positive). The cloud environment allows only those two hosts plus package registries.
- `src/exoplanet/synthetic.py` makes light curves with a known injected transit. Tests use it because they run with sockets disabled (`pytest-socket`), so they never download.
- `python -m exoplanet.demo --tic 261136679 --sector 1` should find Pi Mensae c at about 6.27 days. It's a quick sanity check against real data.

## Rules
- Work on a branch and open a pull request. Never push to or merge into `main`. `main` is the record of reviewed work, and the repo is public, so a person decides what lands there.
- Use only the fake values in `test.env` for tests and local runs, and never add real keys or tokens to the repo. Real keys can only reach the real systems, and anything committed stays in git history.
- Don't change `scripts/check.sh`, `tests/acceptance/`, `tests/setup/`, `.claude/` or `.github/` to make a check pass. They define what "done" means. If one of them looks wrong, stop and say why.
- Don't deploy, publish, run migrations against a real database, or delete data. These can't be undone from a session. If a task seems to need one, describe the step and leave it to a person.
- Split train, validation and test sets by star (TIC ID), never by light curve or sector. The same star appears in many sectors, so a random split leaks the answer and makes the model look better than it is.
- Downloaded data goes in `data/` and trained models in `models/`. Both are git-ignored, because FITS files and checkpoints are large and can be re-made. Record how to re-make them (the query, the seed) in code instead.
- Report model quality with precision and recall on the held-out test stars, not accuracy. Real planets are rare, so a model that says "noise" every time scores high accuracy and finds nothing.
- If you can't reach something you need (a host, a key, a service), say what's blocking you instead of working around it. A workaround hides the real problem.
