#!/usr/bin/env bash
# Real brew: install the formula of 0.1.140, enter the hook, upgrade to the formula of this checkout, and follow where the hook entry
# points. Then enter the hook with the new version and upgrade once more (the same program under a new version folder), as every later
# upgrade will. Needs brew with the tap firstier-ai/tap pointing at this checkout; changes Formula/firstier.rb in it and puts it back.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
formula="$root/Formula/firstier.rb"
saved="$(mktemp)"
cp "$formula" "$saved"
trap 'cp "$saved" "$formula"; rm -f "$saved"' EXIT
prefix="$(brew --prefix)"
work="$(mktemp -d)"
export CLAUDE_CONFIG_DIR="$work/claude" FIRSTIER_CLI_HOME="$work/state"
mkdir -p "$CLAUDE_CONFIG_DIR"
entry() { grep -h '"command":' "$CLAUDE_CONFIG_DIR/settings.json" | sed 's/.*: "\(.*\)",*/\1/' | sort -u; }
program_ok() { firstier verify --json | grep -o '"check":"program","ok":[a-z]*' | head -1; }
new="$(sed -n 's/^  version "\(.*\)"$/\1/p' "$formula")"

echo "== install 0.1.140"
cp "$root/tests/fixtures/v0.1.140/firstier.rb" "$formula"
brew install --formula firstier-ai/tap/firstier
[[ "$(firstier --version)" == *0.1.140* ]]
firstier setup || true
old_entry="$(entry)"
echo "entry made by 0.1.140: $old_entry"

echo "== upgrade to $new"
cp "$saved" "$formula"
brew upgrade --formula firstier-ai/tap/firstier
[[ "$(firstier --version)" == *"$new"* ]]
if [ -e "$old_entry" ]; then echo "the entry of 0.1.140 still resolves: $old_entry"; else echo "the entry of 0.1.140 no longer resolves (expected: Homebrew removed its version folder)"; fi
echo "verify: $(program_ok)"

echo "== setup with $new"
firstier setup || true
entry_now="$(entry)"
echo "entry made by $new: $entry_now"
[ "$entry_now" = "$prefix/bin/firstier" ] || { echo "FAIL: the entry is not the link of Homebrew"; exit 1; }
[[ "$(program_ok)" == *true* ]] || { echo "FAIL: the program of the hook cannot be started"; exit 1; }

echo "== upgrade again, new version folder"
sed -e "s/^  version \"$new\"/  version \"$new.1\"/" "$saved" > "$formula"
brew upgrade --formula firstier-ai/tap/firstier
[ "$(entry)" = "$entry_now" ] || { echo "FAIL: the entry changed"; exit 1; }
[ -x "$entry_now" ] || { echo "FAIL: the entry does not resolve after the upgrade"; exit 1; }
[[ "$(program_ok)" == *true* ]] || { echo "FAIL: the hook does not work after the upgrade"; exit 1; }
echo "ok: the entry $entry_now survives an upgrade"

echo "== remove"
firstier setup --remove || true
brew uninstall --force --formula firstier-ai/tap/firstier
[ ! -e "$prefix/Cellar/firstier" ] || { echo "FAIL: a version folder is left"; exit 1; }
hash -r
if command -v firstier > /dev/null 2>&1; then echo "FAIL: firstier is still on the path"; exit 1; fi
