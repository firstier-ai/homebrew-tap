class Firstier < Formula
  desc "Checks what AI coding agents do before they do it"
  homepage "https://firstier.ai"
  version "0.1.147"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.147/firstier-macos-universal"
      sha256 "af7cbcd1c8ca4ec9439dd8083d4f4e047abad8ab75df61874a82646aa07e0c8b"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.147/firstier-macos-universal"
      sha256 "af7cbcd1c8ca4ec9439dd8083d4f4e047abad8ab75df61874a82646aa07e0c8b"
    end
  end

  on_linux do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.147/firstier-linux-arm64"
      sha256 "34cdb3796cba40745e81cf393305498e09c45a033651a943451f8d6ae526eb6b"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.147/firstier-linux-x64"
      sha256 "24a94fb4dea1ac18c0388c6255f86d03b4c0dffb94ec168167a6996eb383533e"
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

      Update with `brew upgrade firstier`. The hook entry names the link of Homebrew,
      so it stays valid. If `firstier verify` reports a missing program after an
      upgrade (an entry made by a version before 0.1.141), run `firstier setup` again.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/firstier --version")
    assert_match "Not signed in", shell_output("#{bin}/firstier status", 1)
  end
end
