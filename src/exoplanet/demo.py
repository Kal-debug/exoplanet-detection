"""Run the transit search on a synthetic or a real TESS light curve.

python -m exoplanet.demo                       # synthetic, offline
python -m exoplanet.demo --tic 261136679       # real TESS data from MAST (needs network)
"""

from __future__ import annotations

import argparse

import numpy as np

from exoplanet.search import find_transit
from exoplanet.synthetic import box_transit_lightcurve


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--tic", help="TESS Input Catalog ID to download from MAST")
    parser.add_argument("--sector", type=int, help="TESS sector (default: first available)")
    args = parser.parse_args()

    if args.tic:
        import lightkurve as lk

        search = lk.search_lightcurve(
            f"TIC {args.tic}", mission="TESS", author="SPOC", exptime=120, sector=args.sector
        )
        if len(search) == 0:
            raise SystemExit(f"No 2-minute SPOC light curve found for TIC {args.tic}")
        lc = search[0].download().remove_nans().normalize().flatten(window_length=901)
        time, flux = np.asarray(lc.time.value), np.asarray(lc.flux.value)
        print(f"TIC {args.tic}, sector {lc.sector}: {len(time)} cadences")
    else:
        time, flux = box_transit_lightcurve()
        print("Synthetic light curve: period 3.0 d, depth 0.005")

    c = find_transit(time, flux)
    print(
        f"Best candidate: period {c.period:.4f} d, t0 {c.t0:.4f}, duration {c.duration:.3f} d, "
        f"depth {c.depth:.5f}, SNR {c.power:.1f}"
    )


if __name__ == "__main__":
    main()
