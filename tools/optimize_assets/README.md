# optimize_assets

Losslessly recompresses icons with oxipng and sounds with optivorbis.
Files are only rewritten when it shrinks by at least 3% and 4 KiB.

Download [oxipng](https://github.com/oxipng/oxipng/releases) and [optivorbis](https://github.com/OptiVorbis/OptiVorbis/releases) and put both on your PATH. Then, from the repo root:

```sh
tools/bootstrap/python tools/optimize_assets/optimize_assets.py
tools/bootstrap/python tools/optimize_assets/optimize_assets.py --check # or, change nothing
```
