---
name: verify
description: Really run this project to confirm a change works, beyond the unit tests. Use before saying a task is done, and whenever asked to check, try or demo a change.
---

# Verify a change by running it

1. Run `bash scripts/check.sh`. If it fails, fix the code, not the checks.
2. Run the offline demo: `.venv/bin/python -m exoplanet.demo`. It should find the injected transit at about 3.0 days with an SNR far above 10.
3. Run it on real TESS data from MAST: `.venv/bin/python -m exoplanet.demo --tic 261136679 --sector 1` (Pi Mensae). It should find Pi Mensae c at about 6.27 days. Run it from a scratch folder, because lightkurve writes downloads to the current folder and its cache.
4. Exercise the exact thing the task changed, plus one nearby thing that could break. For a model change: train on a small set of stars, then report precision and recall on held-out stars (split by TIC ID) and say how many stars and light curves you used.
5. Use only MAST and the NASA Exoplanet Archive for data, and only the fake values in `test.env` for settings. If a download fails, say so; don't swap in made-up data and call it real.
6. Report what you ran and what you saw, including anything you couldn't check and why.
