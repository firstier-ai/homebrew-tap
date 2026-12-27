# homebrew-tap

Homebrew tap for the Firstier CLI (`firstier`), for macOS and Linux (x86_64 and arm64).

## Install

```sh
brew install firstier-ai/tap/firstier
firstier --version
```

The formula downloads the program for your system from `https://downloads.firstier.ai/cli/` and checks its SHA-256. That sum is
written into the formula and is checked by Homebrew on every install.

## Sign in and set up

```sh
firstier login
firstier setup
```

`firstier setup` enters the Firstier hook into Claude Code. `firstier setup codex` does the same for Codex. `firstier verify` says
whether the protection holds on this machine.

## Update

```sh
brew update
brew upgrade firstier
```

Since 0.1.141, `firstier setup` enters the link that Homebrew keeps (`<prefix>/bin/firstier`) into the hook, not the folder of one
version, so the entry stays valid after `brew upgrade`. An entry made by an older version names the folder of that version, which
`brew upgrade` removes, and then the hook does not protect you. Run `firstier setup` once more after upgrading from such a version;
`firstier verify` shows whether the hook works.

`firstier update` does not replace a program that Homebrew installed; it names `brew upgrade firstier`. This tap follows
new versions: a branch with the new version and sums is prepared after the signature of the version has been checked (see below),
and a maintainer merges it. `brew upgrade` brings the new version once that is merged.

## Remove

`brew uninstall` removes only the program. It leaves the hook entries in the settings of Claude Code and Codex, and your sign-in.
Take them out first:

```sh
firstier setup codex --remove
firstier setup --remove
firstier logout
brew uninstall firstier
```

## How the formula is kept current

- `scripts/update-formula.py` reads `latest.json` and `SHA256SUMS` from the public address, verifies the
  [minisign](https://jedisct1.github.io/minisign/) signature of `SHA256SUMS` with the public key of the Firstier CLI
  (`RWSAWzh4qnF9wwxfh7ZPlrizHkOV6mQ7Wm41RXMoYlpnlGOVq/9+SQEF`) and its trusted comment for exactly that version, and only then rewrites
  the version, the addresses and the sums. A bad signature, a sum that disagrees, or an older version stops it without a change.
- `.github/workflows/update-formula.yml` runs it daily, installs and tests the new formula on macOS and Linux, and
  pushes a branch for a pull request. It never writes to `main`.
- `.github/workflows/ci.yml` runs on every pull request: `brew style`, `brew audit --strict`, install, test and uninstall on macOS and
  Linux, and the tests of the update script.

## Security

Report a security issue in the CLI, in this formula or in the download address privately, with "Report a vulnerability" on the
[Security tab](https://github.com/firstier-ai/homebrew-tap/security) of this repository. Do not open a public issue for it.

## License

The formulae in this repository are provided as they are. The Firstier CLI is proprietary software of Firstier AI Governance GmbH; its
use is governed by your agreement with Firstier.
