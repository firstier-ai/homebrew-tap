class Firstier < Formula
  desc "Checks what AI coding agents do before they do it"
  homepage "https://firstier.ai"
  version "0.1.139"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.139/firstier-macos-universal"
      sha256 "2a00d849aea6d63d56decf98512cdbad35514f8e258f3bd1c8fabaf2200b0462"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.139/firstier-macos-universal"
      sha256 "2a00d849aea6d63d56decf98512cdbad35514f8e258f3bd1c8fabaf2200b0462"
    end
  end

  on_linux do
    on_arm do
      url "https://downloads.firstier.ai/cli/v0.1.139/firstier-linux-arm64"
      sha256 "8b2c61553d0db74f1fb9243b90c6b865b423704af05285bf3cc788284922b7c7"
    end
    on_intel do
      url "https://downloads.firstier.ai/cli/v0.1.139/firstier-linux-x64"
      sha256 "ef53579e5ca09141776038a90697616c398c77c60e7d5aef26d5fddedf5bd732"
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
