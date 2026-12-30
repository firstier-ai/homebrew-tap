class Firstier < Formula
  desc "Checks what AI coding agents do before they do it"
  homepage "https://firstier.ai"
  version "0.1.148"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.148/firstier-macos-universal"
      sha256 "fb30459813ed06ba3b615068294e4bfaec5dfcb0aaf202ba14764371bfb858dd"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.148/firstier-macos-universal"
      sha256 "fb30459813ed06ba3b615068294e4bfaec5dfcb0aaf202ba14764371bfb858dd"
    end
  end

  on_linux do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.148/firstier-linux-arm64"
      sha256 "1c15bfaf004d9572e2048e71423769f7558fdfbfec3548acae6fb234c92edc7b"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.148/firstier-linux-x64"
      sha256 "6ad1b3a0681b51b2f2f2d837b573f64317fa6544dfff3357b67e2fa6db39c6e6"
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
