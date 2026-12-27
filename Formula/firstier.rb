class Firstier < Formula
  desc "Checks what AI coding agents do before they do it"
  homepage "https://firstier.ai"
  version "0.1.141"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.141/firstier-macos-universal"
      sha256 "2c12e4e8b790200fd4f37fb7a8ed7839061e79ef244a423022809c0abb50fb96"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.141/firstier-macos-universal"
      sha256 "2c12e4e8b790200fd4f37fb7a8ed7839061e79ef244a423022809c0abb50fb96"
    end
  end

  on_linux do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.141/firstier-linux-arm64"
      sha256 "177d7844c1e493dcc62f728f97fcce1b9182745f705ea77aa963cdfcc9dd1326"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.141/firstier-linux-x64"
      sha256 "2f23fa939ff43b4d11cbc00b413fc7856648bfecb0737fc8350c0856114c053f"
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
