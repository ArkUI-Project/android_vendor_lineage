#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Reproduce the fuxi ArkUI haptic bank with no external inputs."""
import argparse
import math
import json
from pathlib import Path

# Samples per half cycle at 24 kHz, then peak per full cycle.
BANK = {
    1: (70, [72, 92, 32]),           # click
    2: (74, [50, 90, 76, 38, 14]),   # thud
    3: (69, [25, 52, 78, 52, 25]),   # spin
    4: (68, [16, 36, 64, 90]),       # quick rise
    5: (72, [12, 20, 32, 48, 66, 84]),  # slow rise
    6: (68, [84, 44, 16]),           # quick fall
    7: (66, [83, 22]),               # tick
    8: (73, [62, 40]),               # low tick
    21: (67, [49]),                  # texture
}


def synthesize(half, peaks):
    samples = []
    for peak in peaks:
        arc = [round(peak * math.sin(math.pi * i / (half - 1))) for i in range(half)]
        samples.extend(arc)
        samples.extend(-x for x in arc)
    if sum(samples) or max(map(abs, samples)) > 95 or len(samples) > 960:
        raise ValueError("Invalid haptic envelope")
    return bytes(x & 255 for x in samples)


def tuned(key, options):
    """Manual 24 kHz carrier trim. A phase reversal is not closed-loop braking."""
    half, peaks = BANK[key]
    original = synthesize(half, peaks)
    if not options:
        return original
    allowed = {'frequencyHz', 'trimHz', 'reversePercent', 'reverseMs'}
    if not isinstance(options, dict) or options.keys() - allowed or any(
            type(v) is not int for v in options.values()):
        raise ValueError(f"Invalid options for primitive {key}")
    trim = options.get('trimHz', 0)
    hz = options.get('frequencyHz', 12000 / half) + trim
    reverse = options.get('reversePercent', 0)
    tail = options.get('reverseMs', 0) * 24
    if not (155 <= hz <= 190 and abs(trim) <= 10 and 0 <= reverse <= 40
            and 0 <= tail <= min(144, len(original) // 2) and bool(reverse) == bool(tail)):
        raise ValueError(f"Invalid tuning for primitive {key}")
    if not tail and hz == 12000 / half:
        return original
    # Preserve the HAL duration and sample count. Window the phase transition.
    end = len(original) - tail
    samples = []
    for i in range(len(original)):
        if i < end:
            gain = peaks[i * len(peaks) // end]
            edge = min(i, end - 1 - i)
        else:
            gain = -max(peaks) * reverse / 100
            edge = min(i - end, len(original) - 1 - i)
        samples.append(round(gain * min(1, edge / 12) * math.sin(math.tau * hz * i / 24000)))
    # Cancel DC without raising peak or energy above the original bank.
    bias = sum(samples) / (len(samples) - 2)
    for i in range(1, len(samples) - 1):
        samples[i] -= bias
    budget = sum(min(v, 256 - v) ** 2 for v in original)
    gain = min(1, 92 / max(map(abs, samples)), math.sqrt(budget / sum(v*v for v in samples)))
    samples = [round(v * gain * .96) for v in samples]
    error = sum(samples)
    for i in range(1, len(samples) - 1):
        if not error:
            break
        delta = 1 if error > 0 else -1
        samples[i] -= delta
        error -= delta
    if error or max(map(abs, samples)) > 95 or sum(v*v for v in samples) > budget:
        raise ValueError("Invalid tuned envelope")
    return bytes(v & 255 for v in samples)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--profile", type=Path,
                        help='JSON by primitive ID, e.g. {"1":{"frequencyHz":170,"trimHz":2,'
                             '"reversePercent":15,"reverseMs":2}}')
    args = parser.parse_args()
    profile = json.loads(args.profile.read_text()) if args.profile else {}
    if not isinstance(profile, dict) or profile.keys() - set(map(str, BANK)):
        parser.error("Expected an object keyed by primitive ID")
    bank = {k: tuned(k, profile.get(str(k))) for k in BANK}
    folder = Path(__file__).resolve().parent / "waves"
    if not args.check:
        folder.mkdir(exist_ok=True)
    for key, spec in BANK.items():
        target = folder / f"ark_{key}.bin"
        data = bank[key]
        if args.check:
            if target.read_bytes() != data:
                raise SystemExit(f"Wave mismatch: {target}")
        else:
            target.write_bytes(data)
        print(key, len(data), len(data) // 24 + 1)


if __name__ == "__main__":
    main()
