class Firstier < Formula
  desc "Checks what AI coding agents do before they do it"
  homepage "https://firstier.ai"
  version "0.1.140"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.140/firstier-macos-universal"
      sha256 "2f6ce775025450a26153841f0a23bc4a464f255384034989f9d363a8b23d07d5"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.140/firstier-macos-universal"
      sha256 "2f6ce775025450a26153841f0a23bc4a464f255384034989f9d363a8b23d07d5"
    end
  end

  on_linux do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.140/firstier-linux-arm64"
      sha256 "96d3bb56ec92a6713e083bce7a13cd38130c751711d4c466aecc58181cf2c418"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.140/firstier-linux-x64"
      sha256 "87e0457bf1a5b0453a5d9c4e5878da29d2f4fb3c4e0b6dbc40ef4fb86258c464"
    end
  end

  def install
    bin.install Dir["firstier-*"].first => "firstier"
  end

  def caveats
    <<~EOS
      Sign in, then enter the hook into Claude Code:
        firstier login
        firstier setup

      `brew uninstall` does not remove the hook entries in the settings of Claude Code
      and Codex, nor your sign-in. Remove them BEFORE you uninstall:
        firstier setup codex --remove
        firstier setup --remove
        firstier logout

      Update with `brew upgrade firstier`, then run `firstier setup` again: the hook
      names the path of the installed program, and that path can change with the version.
      `firstier update` does not replace a Homebrew installation.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/firstier --version")
    assert_match "Not signed in", shell_output("#{bin}/firstier status", 1)
  end
end
