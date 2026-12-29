class Firstier < Formula
  desc "Checks what AI coding agents do before they do it"
  homepage "https://firstier.ai"
  version "0.1.146"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.146/firstier-macos-universal"
      sha256 "7e5f5606811c6d122b1cb15a718ee7490c62132af8083739b943bb7daffc09bb"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.146/firstier-macos-universal"
      sha256 "7e5f5606811c6d122b1cb15a718ee7490c62132af8083739b943bb7daffc09bb"
    end
  end

  on_linux do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.146/firstier-linux-arm64"
      sha256 "8f5bf7deec58f52ea718146484f3b0563663d95ea4676af36dcb3d8f1973528b"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.146/firstier-linux-x64"
      sha256 "a41c64c6bfa734c3b47de01686a34cbc8ec8004d632d1a57a16ccc50a1d2ac35"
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
