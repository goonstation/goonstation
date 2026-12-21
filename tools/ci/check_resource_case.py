"""
Fail when code or maps spell a resource path with different letter case than the file on disk.
"""

import os
import re
import subprocess
import sys
from functools import cache
from pathlib import Path

EXTS = r"\.(?:dmi|png|ogg|wav|mid|mod|s3m|xm|it|ttf)"
RESOURCE = re.compile(rf"""'([^'\n\[\]]+{EXTS})'|"((?:sound|icons|browserassets)/[^"\n\[\]]+{EXTS})\"""", re.IGNORECASE)


@cache
def listing(directory):
    return {name.lower(): name for name in os.listdir(directory)} if os.path.isdir(directory) else {}


def on_disk(path):
    """The on-disk spelling of a repo-relative path"""
    parts = []
    for part in path.split("/"):
        name = listing(os.path.join(".", *parts)).get(part.lower())
        if name is None:
            return None
        parts.append(name)
    return "/".join(parts)


def main():
    sources = subprocess.run(
        ["git", "ls-files", "-z", "--recurse-submodules", "--", "*.dm", "*.dme", "*.dmm", "*.dmf"],
        capture_output=True, text=True, check=True,
    ).stdout
    errors = 0
    for source in filter(None, sources.split("\0")):
        text = Path(source).read_text(encoding="utf-8", errors="replace")
        for match in RESOURCE.finditer(text):
            path = (match[1] or match[2]).replace("\\", "/")
            actual = on_disk(path)
            if actual and actual != path:
                line = text.count("\n", 0, match.start()) + 1
                print(f"{source}:{line}: {path} should be {actual}")
                errors += 1
    sys.exit(errors > 0)


if __name__ == "__main__":
    main()
