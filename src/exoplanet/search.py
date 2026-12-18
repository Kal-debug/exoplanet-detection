"""Transit search on a single light curve."""

from __future__ import annotations

from dataclasses import dataclass

import numpy as np
from astropy.timeseries import BoxLeastSquares


@dataclass
class TransitCandidate:
    period: float
    t0: float
    duration: float
    depth: float
    power: float


def find_transit(
    time: np.ndarray,
    flux: np.ndarray,
    min_period: float = 0.5,
    max_period: float = 13.0,
    durations: tuple[float, ...] = (0.04, 0.08, 0.12, 0.2),
) -> TransitCandidate:
    """Return the strongest box-shaped dip found by Box Least Squares."""
    mask = np.isfinite(time) & np.isfinite(flux)
    t, f = time[mask], flux[mask]
    # Per-point error from the robust scatter, so the SNR objective is in real units.
    sigma = 1.4826 * np.median(np.abs(f - np.median(f)))
    bls = BoxLeastSquares(t, f, dy=np.full_like(f, sigma))
    periods = np.exp(np.linspace(np.log(min_period), np.log(max_period), 20000))
    result = bls.power(periods, list(durations), objective="snr")
    best = int(np.argmax(result.power))
    return TransitCandidate(
        period=float(result.period[best]),
        t0=float(result.transit_time[best]),
        duration=float(result.duration[best]),
        depth=float(result.depth[best]),
        power=float(result.power[best]),
    )
