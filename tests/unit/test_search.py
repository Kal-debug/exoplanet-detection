import numpy as np
import pytest

from exoplanet.search import find_transit
from exoplanet.synthetic import box_transit_lightcurve


def test_recovers_injected_transit():
    time, flux = box_transit_lightcurve(period=3.0, depth=0.005, noise=0.001)
    c = find_transit(time, flux)
    assert c.period == pytest.approx(3.0, rel=0.01)
    assert c.depth == pytest.approx(0.005, rel=0.2)


def test_flat_noise_gives_weak_signal():
    time, flux = box_transit_lightcurve(depth=0.0, noise=0.001)
    noise_only = find_transit(time, flux)
    time, flux = box_transit_lightcurve(depth=0.005, noise=0.001)
    real = find_transit(time, flux)
    assert real.power > 3 * noise_only.power


def test_ignores_nans():
    time, flux = box_transit_lightcurve()
    flux[::50] = np.nan
    assert find_transit(time, flux).period == pytest.approx(3.0, rel=0.01)
