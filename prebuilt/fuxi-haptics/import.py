#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Import checked 24 kHz fuxi samples from an extracted HyperOS ODM firmware directory."""
import argparse
import hashlib
from pathlib import Path

SAMPLES = {4: ('6_ringTone1_P_RTP.bin', '1fb7dd108a2eb909eb30a3e72e8438b4faa5a41f8ad4d8b887210ff13578ad81'),
 6: ('7_ringTone2_P_RTP.bin', 'b3b7bdf7740f75237caf2d293255365e7c437f306239b9af8598e3110351dfcd'),
 7: ('9_ringTone4_P_RTP.bin', '1b5b30498458f6f7166b6d524846f774927e20969b6e5b546f3018db56dcf42d'),
 8: ('8_ringTone3_P_RTP.bin', 'aa67575f8a9ad41979e235b96d0f2e06aeb87b4fef7924dd7ce7938122cd978d')}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("firmware", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    output = Path(__file__).resolve().parent
    waves = {0: bytes(1)}  # NOOP must not fall back to a click.
    for primitive, (name, expected) in SAMPLES.items():
        data = (args.firmware / name).read_bytes()
        if hashlib.sha256(data).hexdigest() != expected:
            raise SystemExit(f"Unexpected fuxi waveform: {name}")
        waves[primitive] = data
    for primitive, data in waves.items():
        path = output / f"primitive_effect_{primitive}.bin"
        if args.check or path.exists():
            if path.read_bytes() != data:
                raise SystemExit(f"Unexpected local file: {path}")
        else:
            with path.open("xb") as stream:
                stream.write(data)
        print(path.name, len(data), "samples", len(data) // 24 + 1, "ms")


if __name__ == "__main__":
    main()
