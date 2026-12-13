# Separating a tone from narrowband interference

This MATLAB experiment uses a low-pass filter and two notches to preserve an 850 Hz tone in the presence of two known interferers. I built a second implementation in Python to check the design independently.

![Reference amplitudes before and after the filter at the three test frequencies](examples/tone-levels.svg)

## Reference results

The [SciPy reference](reference_check.py) reproduced the [stored levels](examples/tone-levels.csv) on a four-second synthetic signal sampled at 16 kHz. The analysis uses the last two seconds to exclude the initial transient.

| Component | Input amplitude | Output amplitude | Relative level change |
| --- | ---: | ---: | ---: |
| 850 Hz · signal | 0.35 | 0.349959 | Less than 0.01 dB in magnitude |
| 3,500 Hz · interference | 0.22 | Below reporting floor | ≤ −120 dB |
| 4,000 Hz · interference | 0.18 | Below reporting floor | ≤ −120 dB |

The dB calculation clamps the amplitude ratio at 10⁻⁶. The two −120 dB values are a reporting limit at exact synthetic frequencies. They do not measure analog noise rejection. The MATLAB run is still unverified.

## Filter design

```mermaid
flowchart TD
    X["Three sinusoids at 16 kHz sample rate"] --> L["Chebyshev II low-pass · second-order sections"]
    L --> A["3,500 Hz notch"]
    A --> B["4,000 Hz notch"]
    X --> M["Compare tone amplitudes over the final 2 s"]
    B --> M
    M --> C["CSV metrics and spectrum"]
```

The low-pass design uses a 1.8 kHz passband edge, a 2.3 kHz stopband edge, 1 dB maximum passband loss and 55 dB minimum stopband attenuation. Each notch uses a quality factor of 18. Both implementations check for less than 1 dB of absolute change at 850 Hz and more than 50 dB attenuation at each interferer.

## Reproduce the experiment

**MATLAB** requires the Signal Processing Toolbox. Run from the repository root.

```matlab
metrics = filter_demo('output');
disp(metrics);
```

The [MATLAB function](filter_demo.m) writes `input.wav`, `filtered.wav`, `tone-levels.csv` and `spectrum.png` to `output/`.

**Independent check** using Python 3.14, NumPy 2.5.5 and SciPy 1.18.1 in a virtual environment.

```sh
python -m pip install -r requirements-reference.txt
python reference_check.py
```

The script prints CSV rows to the terminal and exits with an error if a target is missed. Both implementations synthesize their input on a computer. No audio interface is required.

## What I learned

Placing a notch directly on a synthetic tone can produce an impressive number while saying little about a drifting noise source. The next step is to move each interferer away from its design frequency and measure the degradation.

- [TODO: Run MATLAB, record the release and toolbox version, and compare the unrounded amplitudes with the SciPy reference.]
- [TODO: Add a frequency-sweep plot and a short before-and-after audio demo from a recording cleared for publication.]

I adapted the filter concepts from a school exercise and created a new test signal and evaluation for this repository. [MIT license](LICENSE).
