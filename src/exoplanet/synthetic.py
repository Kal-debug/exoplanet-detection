"""Synthetic light curves with a known transit, so tests and demos run offline."""

from __future__ import annotations

import numpy as np


def box_transit_lightcurve(
    period: float = 3.0,
    duration: float = 0.1,
    depth: float = 0.005,
    t0: float = 1.0,
    baseline: float = 27.0,
    cadence: float = 2.0 / 60 / 24,
    noise: float = 0.001,
    seed: int = 0,
) -> tuple[np.ndarray, np.ndarray]:
    """Return (time in days, normalized flux) with a box-shaped transit.

    Defaults roughly match one TESS sector at 2-minute cadence.
    """
    rng = np.random.default_rng(seed)
    time = np.arange(0.0, baseline, cadence)
    flux = np.ones_like(time)
    phase = (time - t0 + 0.5 * period) % period - 0.5 * period
    flux[np.abs(phase) < duration / 2] -= depth
    flux += rng.normal(0.0, noise, time.size)
    return time, flux
