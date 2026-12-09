# Homebrew formula for derm, rendered by packaging/homebrew/render.mjs from a
# release's SHA256SUMS. It goes in aetiusgular/homebrew-tap as Formula/derm.rb.
#
# Prebuilt binaries from the GitHub release: the macOS zip (universal, signed,
# notarized) and the Linux x86_64 musl tarball. Homebrew marks only casks as
# quarantined (Library/Homebrew/cask/download.rb), so Gatekeeper does not check
# these. The daemon is not started by the install: `brew services start derm`.
class Derm < Formula
  desc "Gate, boundary and audit around any coding agent"
  homepage "https://github.com/aetiusgular/derm"
  license "MIT"

  # One universal zip for both; brew style allows url only under on_arm and
  # on_intel inside on_macos (FormulaAudit/ComponentsOrder).
  on_macos do
    on_arm do
      url "https://github.com/aetiusgular/derm/releases/download/v0.1.4/derm-0.1.4-macos.zip"
      sha256 "b20f86b4573d808a479d497957e9b7e1e226758545fbb2bd959d51f0141bde93"
    end
    on_intel do
      url "https://github.com/aetiusgular/derm/releases/download/v0.1.4/derm-0.1.4-macos.zip"
      sha256 "b20f86b4573d808a479d497957e9b7e1e226758545fbb2bd959d51f0141bde93"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/aetiusgular/derm/releases/download/v0.1.4/derm-0.1.4-x86_64-unknown-linux-musl.tar.gz"
      sha256 "baa16b25bad0f3ba70df0fb29cecdfab2ffb167daf60b367b3f135f3dead8bfd"
    end
  end

  def install
    bin.install "derm", "derm-daemon"
    bin.install "derm-audit-feed" if OS.linux?
    doc.install "README.md", "NOTICE"
  end

  # Runs as you. The daemon makes its folder 0700 and its files 0600 itself;
  # Homebrew's service block has no umask, unlike the plist in the zip.
  service do
    run [opt_bin/"derm-daemon", "--foreground"]
    keep_alive true
    process_type :background
    error_log_path var/"log/derm-daemon.log"
  end

  test do
    assert_equal "derm #{version}", shell_output("#{bin}/derm --version").strip
  end
end
