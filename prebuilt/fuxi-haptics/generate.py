#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Reproduce the fuxi ArkUI haptic bank with no external inputs."""
import argparse
import math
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


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    folder = Path(__file__).resolve().parent / "waves"
    if not args.check:
        folder.mkdir(exist_ok=True)
    for key, spec in BANK.items():
        target = folder / f"ark_{key}.bin"
        data = synthesize(*spec)
        if args.check:
            if target.read_bytes() != data:
                raise SystemExit(f"Wave mismatch: {target}")
        else:
            target.write_bytes(data)
        print(key, len(data), len(data) // 24 + 1)


if __name__ == "__main__":
    main()
