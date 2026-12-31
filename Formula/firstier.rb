class Firstier < Formula
  desc "Checks what AI coding agents do before they do it"
  homepage "https://firstier.ai"
  version "0.1.149"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.149/firstier-macos-universal"
      sha256 "24e7ccdac9b01219701a2277c78f82defd25eb97006182a15bbd6d58a65b9da3"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.149/firstier-macos-universal"
      sha256 "24e7ccdac9b01219701a2277c78f82defd25eb97006182a15bbd6d58a65b9da3"
    end
  end

  on_linux do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.149/firstier-linux-arm64"
      sha256 "e5764eb321b692d51d8c5c7e6bd7ecbb07fa4593ff9649bfebdcb2943cd0aa64"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.149/firstier-linux-x64"
      sha256 "e0ed7643ec8c766232f7e9420ed4ca106f67fa9c141aaf3e25fde0f81ffd36d2"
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
