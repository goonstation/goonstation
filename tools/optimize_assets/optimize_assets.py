"""Losslessly recompress assets: oxipng for .dmi/.png, optivorbis for .ogg.

Usage: tools/bootstrap/python tools/optimize_assets/optimize_assets.py [--check] [paths...]
Without paths, every .dmi, icons/ .png, and .ogg in sound/ and browserassets/src/audio/ is processed.
--check changes nothing and fails if any file would shrink.
Needs oxipng and optivorbis on PATH.
"""

import argparse
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

DEFAULT_PATHS = ["*.dmi", "icons/*.png", "sound/*.ogg", "browserassets/src/audio/*.ogg"]
MIN_SAVING_PCT = 0.03
MIN_SAVING_BYTES = 4096


def end_granule(path):
    """Granule position of the last Ogg page, which sets how many samples the stream decodes to."""
    data = path.read_bytes()
    start = data.rfind(b"OggS") + 6
    return data[start : start + 8]


def shrink(path, tmp, check):
    out = tmp / path.as_posix().replace("/", "_")
    ogg = path.suffix.lower() == ".ogg"
    if ogg:
        cmd = ["optivorbis", "--quiet", "--vendor_string_action", "empty", "--remuxer_option", "randomize_stream_serials=false", path, out]
    else:
        cmd = ["oxipng", "--opt", "4", "--quiet", "--threads", "1", "--out", out, path]
    subprocess.run(cmd, check=True)
    old, new = path.stat().st_size, out.stat().st_size
    # optivorbis recomputes the end trim of some files, which changes how many samples they decode to.
    if old - new < max(old * MIN_SAVING_PCT, MIN_SAVING_BYTES) or ogg and end_granule(out) != end_granule(path):
        return None
    if not check:
        shutil.copyfile(out, path)
    return path, old, new


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("paths", nargs="*")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    listed = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", *(args.paths or DEFAULT_PATHS)], text=True
    )
    files = [Path(name) for name in listed.split("\0") if name.lower().endswith((".dmi", ".png", ".ogg"))]

    with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor() as pool:
        shrunk = [result for result in pool.map(lambda path: shrink(path, Path(tmp), args.check), files) if result]

    for path, old, new in shrunk:
        print(f"{path.as_posix()}: {old} -> {new} bytes")
    print(f"{len(shrunk)} of {len(files)} files {'can shrink' if args.check else 'shrank'} by {sum(old - new for _, old, new in shrunk)} bytes")
    sys.exit(args.check and bool(shrunk))


if __name__ == "__main__":
    main()
