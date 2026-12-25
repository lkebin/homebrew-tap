#!/usr/bin/env python3
"""Update Formula/pipe-bridge.rb to a new lkebin/pipe release.

Usage: bump_pipe_bridge.py <version-without-v> <tag>
Downloads the release assets to compute sha256, then rewrites the formula's
version, URLs and checksums in place. Prints "updated" or "unchanged".
"""
import hashlib
import re
import sys
import urllib.request

REPO = "lkebin/pipe"
FORMULA = "Formula/pipe-bridge.rb"
PLATFORMS = ("darwin_arm64", "darwin_amd64", "linux_arm64", "linux_amd64")


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__, file=sys.stderr)
        return 2
    version, tag = sys.argv[1], sys.argv[2]
    base = f"https://github.com/{REPO}/releases/download/{tag}"

    shas = {}
    for plat in PLATFORMS:
        name = f"pipe-bridge_{version}_{plat}.tar.gz"
        url = f"{base}/{name}"
        with urllib.request.urlopen(url) as resp:
            shas[plat] = hashlib.sha256(resp.read()).hexdigest()

    text = open(FORMULA).read()
    lines = text.splitlines()
    out = []
    i = 0
    pat = re.compile(r"pipe-bridge_[^\"]+_(darwin_arm64|darwin_amd64|linux_arm64|linux_amd64)\.tar\.gz")
    while i < len(lines):
        line = lines[i]
        m = pat.search(line)
        if f'url "https://github.com/{REPO}/releases/download/' in line and m:
            plat = m.group(1)
            indent = line[: len(line) - len(line.lstrip())]
            out.append(f'{indent}url "{base}/pipe-bridge_{version}_{plat}.tar.gz"')
            i += 1
            if i < len(lines) and "sha256" in lines[i]:
                sha_indent = lines[i][: len(lines[i]) - len(lines[i].lstrip())]
                out.append(f'{sha_indent}sha256 "{shas[plat]}"')
                i += 1
            continue
        out.append(line)
        i += 1
    new_text = re.sub(r'version "[^"]+"', f'version "{version}"', "\n".join(out), count=1) + "\n"
    if new_text == text:
        print("unchanged")
        return 0
    open(FORMULA, "w").write(new_text)
    print("updated")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
