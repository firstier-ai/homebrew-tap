class Firstier < Formula
  desc "Checks what AI coding agents do before they do it"
  homepage "https://firstier.ai"
  version "0.1.144"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.144/firstier-macos-universal"
      sha256 "07ea453110c95ec397eb7b5b2f5ffeb945971aefa5a5a051a34167cfb2a23289"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.144/firstier-macos-universal"
      sha256 "07ea453110c95ec397eb7b5b2f5ffeb945971aefa5a5a051a34167cfb2a23289"
    end
  end

  on_linux do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.144/firstier-linux-arm64"
      sha256 "d73d49928f801cf0857383940e4dce06af1e6cf026d3c565a52a64137eebae28"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.144/firstier-linux-x64"
      sha256 "bc407e13b216e3fe1f53d37bde1526a20347dc47c6232c8db6a620679de1cc8d"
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
