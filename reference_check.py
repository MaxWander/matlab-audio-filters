"""Check the MATLAB demo's filter architecture independently in SciPy."""

import numpy as np
from scipy import signal


def main():
    sample_rate = 16_000
    tones = np.array([850, 3500, 4000])
    t = np.arange(4 * sample_rate) / sample_rate
    source = np.sin(2 * np.pi * t[:, None] * tones) @ [0.35, 0.22, 0.18]
    order, critical = signal.cheb2ord(1800, 2300, 1, 55, fs=sample_rate)
    sos = signal.cheby2(order, 55, critical, output="sos", fs=sample_rate)
    filtered = signal.sosfilt(sos, source)
    for stop_tone in tones[1:]:
        omega = 2 * np.pi * stop_tone / sample_rate
        alpha = np.sin(omega) / (2 * 18)
        middle = -2 * np.cos(omega)
        filtered = signal.lfilter(
            [1, middle, 1], [1 + alpha, middle, 1 - alpha], filtered
        )

    length = 2 * sample_rate
    basis = np.exp(-2j * np.pi * t[-length:, None] * tones)
    before = 2 / length * np.abs(source[-length:] @ basis)
    after = 2 / length * np.abs(filtered[-length:] @ basis)
    change = 20 * np.log10(np.maximum(after / before, 1e-6))
    if abs(change[0]) >= 1 or np.any(change[1:] >= -50):
        raise SystemExit("Filter targets not met")
    print("Frequency_Hz,Before,After,Change_dB")
    for f, i, o, delta in zip(tones, before, after, change):
        print(f"{f},{i:.8g},{o:.8g},{delta:.2f}")


if __name__ == "__main__":
    main()
