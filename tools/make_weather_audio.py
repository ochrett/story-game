"""Generates the storm audio used by the atmosphere.

Two cues are produced, both mono 44.1 kHz 16-bit like the rest of audio/:

* sfx_thunder      - a close bolt: sharp crack, then a rolling body.
* sfx_thunder_distant - the same storm heard across the valley: no crack,
  only a long low rumble that swells and fades.

Run:  python tools/make_weather_audio.py
"""

import math
import os
import random
import struct
import wave

RATE = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIO = os.path.join(ROOT, "audio")


def lowpass(samples, cutoff, rate=RATE):
    """One-pole low pass; cheap, but it is exactly the dull roar wanted here."""
    alpha = 1.0 - math.exp(-2.0 * math.pi * cutoff / rate)
    out = []
    prev = 0.0
    for s in samples:
        prev += alpha * (s - prev)
        out.append(prev)
    return out


def highpass(samples, cutoff, rate=RATE):
    low = lowpass(samples, cutoff, rate)
    return [a - b for a, b in zip(samples, low)]


def noise(count, rng):
    return [rng.uniform(-1.0, 1.0) for _ in range(count)]


def brown(count, rng):
    out = []
    value = 0.0
    for _ in range(count):
        value = (value + rng.uniform(-1.0, 1.0) * 0.08) * 0.997
        out.append(value)
    return out


def mix_into(dest, src, gain, offset=0):
    for i, s in enumerate(src):
        j = offset + i
        if 0 <= j < len(dest):
            dest[j] += s * gain


def normalise(samples, peak=0.92):
    top = max((abs(s) for s in samples), default=0.0)
    if top < 1e-6:
        return samples
    scale = peak / top
    return [s * scale for s in samples]


def write(name, samples):
    path = os.path.join(AUDIO, name)
    data = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples)
    with wave.open(path, "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(data)
    print("wrote", path, round(len(samples) / RATE, 2), "s")


def close_thunder(rng):
    length = int(RATE * 3.4)
    out = [0.0] * length

    # The crack: a bright noise burst that is gone almost immediately.
    crack_len = int(RATE * 0.42)
    crack = highpass(noise(crack_len, rng), 900.0)
    for i in range(crack_len):
        t = i / RATE
        # two-stage decay so it snaps instead of fading
        env = math.exp(-t * 22.0) + 0.35 * math.exp(-t * 6.0)
        out[i] += crack[i] * env * 0.85

    # The body: a rolling brown-noise rumble with slow swell.
    body = brown(int(RATE * 3.2), rng)
    body = lowpass(lowpass(body, 220.0), 160.0)
    for i, s in enumerate(body):
        t = i / RATE
        swell = math.exp(-t * 1.35) * (1.0 - math.exp(-t * 9.0))
        wobble = 0.72 + 0.28 * math.sin(t * 5.4 + 0.7) * math.sin(t * 1.9)
        out[int(RATE * 0.05) + i] += s * swell * wobble * 9.0

    # A second, softer roll a moment later sells the echo across the valley.
    echo = lowpass(brown(int(RATE * 2.0), rng), 130.0)
    for i, s in enumerate(echo):
        t = i / RATE
        env = math.exp(-t * 1.1) * (1.0 - math.exp(-t * 3.0))
        out[int(RATE * 0.75) + i] += s * env * 5.0

    return normalise(out)


def distant_thunder(rng):
    length = int(RATE * 4.2)
    out = [0.0] * length
    for layer, (delay, cutoff, gain) in enumerate([(0.0, 120.0, 1.0), (0.55, 90.0, 0.7), (1.4, 70.0, 0.45)]):
        span = int(RATE * (3.4 - delay))
        src = lowpass(brown(span, rng), cutoff)
        for i, s in enumerate(src):
            t = i / RATE
            env = math.exp(-t * 0.85) * (1.0 - math.exp(-t * 2.2))
            out[int(RATE * delay) + i] += s * env * gain * 7.0
    return normalise(out, 0.55)


def main():
    rng = random.Random(7412)
    write("sfx_thunder.wav", close_thunder(rng))
    write("sfx_thunder_distant.wav", distant_thunder(rng))


if __name__ == "__main__":
    main()