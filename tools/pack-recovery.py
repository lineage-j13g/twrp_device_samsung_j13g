#!/usr/bin/env python3
"""Pack a legacy SM-J100H boot image and enforce the recovery partition limit."""
import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile

IMAGE_LIMIT = 16 * 1024 * 1024
SAMSUNG_FOOTER = b"SEANDROIDENFORCE\n"


def main():
    parser = argparse.ArgumentParser(add_help=False)
    parser.add_argument("-o", "--output", required=True, type=Path)
    options, arguments = parser.parse_known_args()
    packer = Path(__file__).with_name("mkbootimg-legacy.py")

    with tempfile.TemporaryDirectory(dir=options.output.parent) as temp_dir:
        image = Path(temp_dir, "recovery.img")
        subprocess.run(
            [sys.executable, str(packer), *arguments, "--output", str(image)],
            check=True,
        )
        with image.open("ab") as output:
            output.write(SAMSUNG_FOOTER)
        size = image.stat().st_size
        if size > IMAGE_LIMIT:
            raise SystemExit(f"Recovery image is {size} bytes. Partition limit is {IMAGE_LIMIT} bytes.")
        os.replace(image, options.output)


if __name__ == "__main__":
    main()
