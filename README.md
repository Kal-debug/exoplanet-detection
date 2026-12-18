# exoplanet-detection

Trains a model on NASA TESS light curves (star brightness over time) to spot the small dips when a planet passes its star, and to tell real planets from noise.

## Quick start

```bash
python3 -m venv .venv && .venv/bin/pip install -e '.[dev]'
bash scripts/check.sh                                   # every check: guardrails, lint, tests
.venv/bin/python -m exoplanet.demo                      # transit search on a synthetic light curve
.venv/bin/python -m exoplanet.demo --tic 261136679      # on real TESS data (Pi Mensae), from MAST
```

## Data sources

- Light curves: [MAST](https://mast.stsci.edu) via [lightkurve](https://docs.lightkurve.org).
- Labels: TESS Objects of Interest dispositions from the [NASA Exoplanet Archive](https://exoplanetarchive.ipac.caltech.edu).

## Working with Claude

This repo is set up for long-running Claude Code cloud sessions: `scripts/check.sh` is the definition of done, a stop hook runs it before a session finishes, and CI runs it on every pull request. See `CLAUDE.md` for the rules and `docs/SETUP.md` for the setup outside the repo.
