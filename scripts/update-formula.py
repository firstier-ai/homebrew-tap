#!/usr/bin/env python3
"""Rewrite Formula/firstier.rb to the version that downloads.firstier.ai/cli announces.

Nothing is written unless the minisign signature of SHA256SUMS of exactly that version is valid
for the pinned public key and its trusted comment names exactly that version. The formula is
changed in one step at the very end; an unchanged version writes nothing.

Exit codes: 0 done or nothing to do, 1 refused (message on stderr).
"""
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import urllib.request

BASE_URL = "https://downloads.firstier.ai/cli"
PUBLIC_KEY = "RWSAWzh4qnF9wwxfh7ZPlrizHkOV6mQ7Wm41RXMoYlpnlGOVq/9+SQEF"
# How often the formula names each program: the universal macOS program serves both on_arm and on_intel.
ASSETS = {"firstier-macos-universal": 2, "firstier-linux-arm64": 1, "firstier-linux-x64": 1}
VERSION = re.compile(r"^[0-9]+\.[0-9]+\.[0-9]+$")
MAX_BYTES = 64 * 1024


class Refused(Exception):
    pass


def load(feed, name):
    if feed["dir"]:
        path = os.path.join(feed["dir"], name)
        try:
            with open(path, "rb") as f:
                return f.read(MAX_BYTES + 1)[:MAX_BYTES]
        except OSError as e:
            raise Refused(f"cannot read {path}: {e}")
    url = f"{feed['base']}/{name}"
    if not url.startswith("https://"):
        raise Refused(f"{url} is not https")
    try:
        request = urllib.request.Request(url, headers={"User-Agent": "firstier-homebrew-tap-updater"})
        with urllib.request.urlopen(request, timeout=30) as r:
            return r.read(MAX_BYTES + 1)[:MAX_BYTES]
    except Exception as e:
        raise Refused(f"cannot load {url}: {e}")


def parse_version(text):
    return tuple(int(p) for p in text.split("."))


def verify_signature(sums, sig, version):
    with tempfile.TemporaryDirectory() as tmp:
        m, x = os.path.join(tmp, "SHA256SUMS"), os.path.join(tmp, "SHA256SUMS.minisig")
        with open(m, "wb") as f:
            f.write(sums)
        with open(x, "wb") as f:
            f.write(sig)
        try:
            run = subprocess.run(
                ["minisign", "-V", "-P", PUBLIC_KEY, "-x", x, "-m", m],
                capture_output=True, text=True, timeout=60,
            )
        except (OSError, subprocess.TimeoutExpired) as e:
            raise Refused(f"minisign cannot run: {e}")
    if run.returncode != 0:
        raise Refused("the signature of SHA256SUMS is not valid for the pinned key")
    comments = [l[len("Trusted comment: "):] for l in run.stdout.splitlines() if l.startswith("Trusted comment: ")]
    if comments != [f"firstier-cli v{version}"]:
        raise Refused(f"the signature is valid but not for version {version} (trusted comment: {comments})")


def read_sums(sums):
    found = {}
    for line in sums.decode("utf-8", "replace").splitlines():
        m = re.fullmatch(r"([0-9a-f]{64})  (\S+)", line)
        if m:
            found.setdefault(m.group(2), []).append(m.group(1))
    out = {}
    for asset in ASSETS:
        if len(found.get(asset, [])) != 1:
            raise Refused(f"SHA256SUMS does not name {asset} exactly once")
        out[asset] = found[asset][0]
    return out


def rewrite(text, version, sums):
    text, n = re.subn(r'(?m)^(  version ")[0-9.]+(")$', rf"\g<1>{version}\g<2>", text)
    if n != 1:
        raise Refused("the formula has no single version line")
    for asset, digest in sums.items():
        pattern = re.compile(
            r'(url "' + re.escape(BASE_URL) + r'/v)[0-9.]+(/' + re.escape(asset) + r'"\n\s*sha256 ")[0-9a-f]{64}(")'
        )
        expected = ASSETS[asset]
        text, n = pattern.subn(lambda m: f"{m.group(1)}{version}{m.group(2)}{digest}{m.group(3)}", text)
        if n != expected:
            raise Refused(f"the formula names {asset} {n} times with url and sha256, not {expected}")
    return text


def current_version(text):
    m = re.search(r'(?m)^  version "([0-9.]+)"$', text)
    if not m:
        raise Refused("the formula has no version line")
    urls = set(re.findall(r'url "' + re.escape(BASE_URL) + r'/v([0-9.]+)/', text))
    if urls != {m.group(1)}:
        raise Refused(f"the version line {m.group(1)} and the versions in the urls {sorted(urls)} differ")
    return m.group(1)


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--formula", default="Formula/firstier.rb")
    p.add_argument("--feed-dir", help="tests only: read latest.json, SHA256SUMS and SHA256SUMS.minisig from this folder")
    a = p.parse_args()
    feed = {"dir": a.feed_dir, "base": BASE_URL}
    with open(a.formula, encoding="utf-8") as f:
        text = f.read()
    have = current_version(text)
    try:
        latest = json.loads(load(feed, "latest.json"))
        version = latest["version"]
        if not isinstance(version, str) or not VERSION.fullmatch(version):
            raise Refused(f"latest.json names no x.y.z version: {version!r}")
        if version == have:
            print(f"unchanged: {have}")
            emit(False, have)
            return 0
        if parse_version(version) < parse_version(have):
            raise Refused(f"latest.json names {version}, older than {have}; a rollback is a human decision")
        prefix = "" if a.feed_dir else f"v{version}/"
        sums = load(feed, prefix + "SHA256SUMS")
        sig = load(feed, prefix + "SHA256SUMS.minisig")
        verify_signature(sums, sig, version)
        digests = read_sums(sums)
        listed = {f["name"]: f.get("sha256") for f in latest.get("files", []) if isinstance(f, dict)}
        for asset, digest in digests.items():
            if listed.get(asset) != digest:
                raise Refused(f"latest.json and the signed SHA256SUMS disagree on {asset}")
        new = rewrite(text, version, digests)
    except Refused as e:
        print(f"refused: {e}", file=sys.stderr)
        return 1
    except (ValueError, KeyError, TypeError) as e:
        print(f"refused: latest.json is not usable: {e}", file=sys.stderr)
        return 1
    tmp = a.formula + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(new)
    os.replace(tmp, a.formula)
    print(f"updated: {have} -> {version}")
    emit(True, version)
    return 0


def emit(changed, version):
    out = os.environ.get("GITHUB_OUTPUT")
    if out:
        with open(out, "a", encoding="utf-8") as f:
            f.write(f"changed={'true' if changed else 'false'}\nversion={version}\n")


if __name__ == "__main__":
    sys.exit(main())
