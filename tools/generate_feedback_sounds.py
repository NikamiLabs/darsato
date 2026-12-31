"""Generate short, quiet nonverbal feedback sounds for devices without Persian TTS."""
import math
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / 'assets' / 'feedback'
ROOT.mkdir(parents=True, exist_ok=True)
RATE = 22050


def make_sound(name, start, end, duration):
    phase = 0.0
    samples = bytearray()
    count = int(RATE * duration)
    for i in range(count):
        t = i / RATE
        progress = i / count
        frequency = start + (end - start) * (progress * progress * (3 - 2 * progress))
        phase += 2 * math.pi * frequency / RATE
        envelope = min(1.0, t / .025, (duration - t) / .07)
        sample = .22 * envelope * (math.sin(phase) + .12 * math.sin(2 * phase))
        samples.extend(struct.pack('<h', int(32767 * sample)))
    with wave.open(str(ROOT / (name + '.wav')), 'wb') as output:
        output.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        output.writeframes(samples)


make_sound('happy', 520, 780, .26)
make_sound('sad', 420, 280, .32)
