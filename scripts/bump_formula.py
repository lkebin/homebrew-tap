#!/usr/bin/env python3
"""Bump Homebrew formulae in this tap from their upstream GitHub releases.

Usage: bump_formula.py [formula ...]   (no arguments = all configured formulae)

FORMULAE maps a formula name to its upstream repo and release asset naming.
For each formula this script:
  * reads the latest GitHub release tag of the upstream repo
  * compares it with the `version "x.y.z"` in Formula/<formula>.rb
  * if newer, downloads the per-platform release assets, computes sha256,
    rewrites version/url/sha256 in the formula, and prints "bumped ..."
  * otherwise prints "up-to-date ..."
"""
import hashlib
import json
import os
import re
import sys
import urllib.request

FORMULA = "Formula/{name}.rb"

FORMULAE = {
    "pipe-bridge": {
        "repo": "lkebin/pipe",
        "asset": "pipe-bridge_{version}_{platform}.tar.gz",
        "platforms": ["darwin_arm64", "darwin_amd64", "linux_arm64", "linux_amd64"],
    },
}


def gh_get(url: str):
    headers = {"Accept": "application/vnd.github+json"}
    token = os.environ.get("GH_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req) as resp:
        return json.loads(resp.read().decode())


def download(url: str) -> bytes:
    headers = {}
    token = os.environ.get("GH_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(url, headers=headers)
    with urllib.request.urlopen(req) as resp:
        return resp.read()


def version_key(v: str):
    parts = re.findall(r"\d+|[A-Za-z]+", v)
    return [(0, int(p)) if p.isdigit() else (1, p) for p in parts]


def bump(name: str) -> str:
    cfg = FORMULAE[name]
    repo = cfg["repo"]
    rel = gh_get(f"https://api.github.com/repos/{repo}/releases/latest")
    tag = rel["tag_name"]
    version = tag.lstrip("v")

    path = FORMULA.format(name=name)
    text = open(path).read()
    m = re.search(r'^  version "([^"]+)"', text, re.M)
    if not m:
        raise SystemExit(f"{path}: no version line found")
    current = m.group(1)
    if version == current or version_key(version) <= version_key(current):
        return f"up-to-date {name} {current}"

    base = f"https://github.com/{repo}/releases/download/{tag}"
    shas = {}
    for plat in cfg["platforms"]:
        asset = cfg["asset"].format(version=version, platform=plat)
        shas[plat] = hashlib.sha256(download(f"{base}/{asset}")).hexdigest()

    lines = text.splitlines()
    out = []
    i = 0
    asset_re = re.compile(r"_(" + "|".join(re.escape(p) for p in cfg["platforms"]) + r")\.tar\.gz")
    while i < len(lines):
        line = lines[i]
        m = asset_re.search(line)
        if f'url "https://github.com/{repo}/releases/download/' in line and m:
            plat = m.group(1)
            asset = cfg["asset"].format(version=version, platform=plat)
            indent = line[: len(line) - len(line.lstrip())]
            out.append(f'{indent}url "{base}/{asset}"')
            i += 1
            if i < len(lines) and "sha256" in lines[i]:
                sha_indent = lines[i][: len(lines[i]) - len(lines[i].lstrip())]
                out.append(f'{sha_indent}sha256 "{shas[plat]}"')
                i += 1
            continue
        out.append(line)
        i += 1
    new_text = re.sub(r'^  version "[^"]+"', f'  version "{version}"', "\n".join(out), count=1, flags=re.M) + "\n"
    open(path, "w").write(new_text)
    return f"bumped {name} {current} -> {version}"


def main() -> int:
    targets = sys.argv[1:] or list(FORMULAE)
    rc = 0
    for name in targets:
        if name not in FORMULAE:
            print(f"unknown formula: {name} (known: {', '.join(FORMULAE)})", file=sys.stderr)
            rc = 1
            continue
        print(bump(name))
    return rc


if __name__ == "__main__":
    raise SystemExit(main())
