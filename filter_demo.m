function metrics = filter_demo(outputDir)
%FILTER_DEMO Filter a reproducible synthetic audio signal.
% Requires MATLAB and Signal Processing Toolbox.

if nargin < 1
    outputDir = 'output';
end
if ~isfolder(outputDir)
    mkdir(outputDir);
end

sampleRate = 16000;
t = (0:4 * sampleRate - 1)' / sampleRate;
frequencies = [850; 3500; 4000];
amplitudes = [0.35; 0.22; 0.18];
inputSignal = sin(2 * pi * t * frequencies.') * amplitudes;

% Design the Chebyshev-II low-pass and apply second-order sections.
nyquist = sampleRate / 2;
[order, critical] = cheb2ord(1800 / nyquist, 2300 / nyquist, 1, 55);
[z, p, k] = cheby2(order, 55, critical, 'low');
sections = zp2sos(z, p, k);
filtered = sosfilt(sections, inputSignal);

for stopTone = frequencies(2:end).'
    omega = 2 * pi * stopTone / sampleRate;
    alpha = sin(omega) / (2 * 18);
    b = [1, -2 * cos(omega), 1];
    a = [1 + alpha, -2 * cos(omega), 1 - alpha];
    filtered = filter(b, a, filtered);
end

% Measure the last two seconds, outside the startup transient.
tail = numel(t) - 2 * sampleRate + 1:numel(t);
reference = exp(-2i * pi * t(tail) * frequencies.');
before = 2 / numel(tail) * abs(inputSignal(tail).' * reference).';
after = 2 / numel(tail) * abs(filtered(tail).' * reference).';
change = 20 * log10(max(after ./ before, 1e-6));
metrics = table(frequencies, before, after, change, 'VariableNames', ...
    {'Frequency_Hz', 'Before', 'After', 'Change_dB'});
assert(abs(change(1)) < 1 && all(change(2:3) < -50), ...
    'The filter did not meet the demonstration targets.');

writetable(metrics, fullfile(outputDir, 'tone-levels.csv'));
audiowrite(fullfile(outputDir, 'input.wav'), inputSignal, sampleRate);
audiowrite(fullfile(outputDir, 'filtered.wav'), filtered, sampleRate);

bin = (0:floor(numel(tail) / 2)).';
hz = bin * sampleRate / numel(tail);
inputSpectrum = abs(fft(inputSignal(tail)));
outputSpectrum = abs(fft(filtered(tail)));
scale = 2 / numel(tail);
figureHandle = figure('Visible', 'off', 'Color', 'white');
plot(hz, 20 * log10(max(scale * inputSpectrum(bin + 1), 1e-6)), ...
    'LineWidth', 1.15);
hold on;
plot(hz, 20 * log10(max(scale * outputSpectrum(bin + 1), 1e-6)), ...
    'LineWidth', 1.15);
xlim([0, 5000]);
ylim([-120, 0]);
grid on;
xlabel('Frequenz [Hz]');
ylabel('Amplitude [dBFS]');
title('Spektrum vor und nach der Filterung');
legend('Eingang', 'Gefiltert', 'Location', 'northeast');
exportgraphics(figureHandle, fullfile(outputDir, 'spectrum.png'), 'Resolution', 150);
close(figureHandle);
end
