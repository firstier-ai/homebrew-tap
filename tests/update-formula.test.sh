#!/usr/bin/env bash
# Counter-checks of scripts/update-formula.py against a signed snapshot of version 0.1.139 (tests/fixtures/v0.1.139).
# Needs python3 and minisign on the path. Reads nothing from the network.
set -u
root="$(cd "$(dirname "$0")/.." && pwd)"
fix="$root/tests/fixtures/v0.1.139"
script="$root/scripts/update-formula.py"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failed=0

ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; failed=1; }

feed() { # feed <name>: a fresh feed folder with the genuine files
  rm -rf "$work/$1"; mkdir -p "$work/$1"; cp "$fix/SHA256SUMS" "$fix/SHA256SUMS.minisig" "$fix/latest.json" "$work/$1/"
}
old_formula() { # an old formula: version 0.1.100 and sums that are not the real ones
  sed -e 's/0\.1\.139/0.1.100/g' -e 's/sha256 "[0-9a-f]\{64\}"/sha256 "0000000000000000000000000000000000000000000000000000000000000000"/' "$root/Formula/firstier.rb" > "$work/$1.rb"
}
run() { python3 -I "$script" --formula "$work/$1.rb" --feed-dir "$work/$2"; }

# 1. A newer signed version rewrites version, urls and sums to exactly the committed formula.
feed f1; old_formula t1
run t1 f1 > "$work/out1" 2>&1 && cmp -s "$work/t1.rb" "$root/Formula/firstier.rb" && ok "newer signed version rewrites the formula" || { bad "newer signed version rewrites the formula"; cat "$work/out1"; }

# 2. An unchanged version writes nothing (same bytes, no temporary file) and says so.
cp "$root/Formula/firstier.rb" "$work/t2.rb"; cp "$work/t2.rb" "$work/t2.before"
out="$(run t2 f1 2>&1)"; rc=$?
[ $rc -eq 0 ] && cmp -s "$work/t2.rb" "$work/t2.before" && [ ! -e "$work/t2.rb.tmp" ] && echo "$out" | grep -q '^unchanged' && ok "unchanged version writes nothing" || bad "unchanged version writes nothing"
out="$(GITHUB_OUTPUT="$work/gho" run t2 f1 2>&1)"; grep -qx 'changed=false' "$work/gho" && ok "unchanged version reports changed=false" || bad "unchanged version reports changed=false"

refused() { # refused <label> <formula> <feed> <reason>: exit 1, the reason in the message, the formula untouched
  local rc
  cp "$work/$2.rb" "$work/$2.before"
  run "$2" "$3" > "$work/out" 2>&1; rc=$?
  [ $rc -eq 1 ] && grep -q "^refused: .*$4" "$work/out" && cmp -s "$work/$2.rb" "$work/$2.before" && [ ! -e "$work/$2.rb.tmp" ] && ok "$1" || { bad "$1 (exit $rc)"; cat "$work/out"; }
}

# 3. A changed SHA256SUMS (one sum altered) fails the signature.
feed f3; old_formula t3; sed -i.bak 's/^ef53579e/ef53579f/' "$work/f3/SHA256SUMS"
refused "altered SHA256SUMS is refused" t3 f3 "signature of SHA256SUMS is not valid"

# 4. A signature that is not the one of the pinned key (made by another key) is refused.
feed f4; old_formula t4
( cd "$work" && printf '\n' | minisign -G -W -p other.pub -s other.key -f > /dev/null 2>&1 && minisign -S -s other.key -x f4/SHA256SUMS.minisig -m f4/SHA256SUMS -t "firstier-cli v0.1.139" > /dev/null 2>&1 )
[ -s "$work/f4/SHA256SUMS.minisig" ] && refused "signature of another key is refused" t4 f4 "signature of SHA256SUMS is not valid" || bad "could not make a signature of another key"

# 5. A garbage signature is refused.
feed f5; old_formula t5; echo garbage > "$work/f5/SHA256SUMS.minisig"
refused "garbage signature is refused" t5 f5 "signature of SHA256SUMS is not valid"

# 6. A valid signature of 0.1.139 under a latest.json that names another version is refused (trusted comment).
feed f6; old_formula t6; sed -i.bak 's/"version": "0.1.139"/"version": "0.1.140"/' "$work/f6/latest.json"
refused "signature of another version is refused" t6 f6 "not for version 0.1.140"

# 7. latest.json that disagrees with the signed sums is refused.
feed f7; old_formula t7; sed -i.bak 's/ef53579e5ca09141/ef53579e5ca09142/' "$work/f7/latest.json"
refused "latest.json against signed sums is refused" t7 f7 "disagree on firstier-linux-x64"

# 8. A version older than the formula is refused.
feed f8; cp "$root/Formula/firstier.rb" "$work/t8.rb"; sed -i.bak 's/^  version "0.1.139"/  version "0.1.200"/' "$work/t8.rb"
refused "downgrade is refused" t8 f8 "older than"

# 9. A version that is no x.y.z is refused.
feed f9; old_formula t9; sed -i.bak 's/"version": "0.1.139"/"version": "0.1.139\\nrm -rf"/' "$work/f9/latest.json"
refused "version with other text is refused" t9 f9 "no x.y.z version"

exit $failed
