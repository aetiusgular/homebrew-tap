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
  version "0.1.0"
  license "MIT"

  # One universal zip for both; brew style allows url only under on_arm and
  # on_intel inside on_macos (FormulaAudit/ComponentsOrder).
  on_macos do
    on_arm do
      url "https://github.com/aetiusgular/derm/releases/download/v0.1.0/derm-0.1.0-macos.zip"
      sha256 "e8095777b01869e2ad6d227dc0ba57622ce3d890286c78e1b0364346cc2ed3cf"
    end
    on_intel do
      url "https://github.com/aetiusgular/derm/releases/download/v0.1.0/derm-0.1.0-macos.zip"
      sha256 "e8095777b01869e2ad6d227dc0ba57622ce3d890286c78e1b0364346cc2ed3cf"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/aetiusgular/derm/releases/download/v0.1.0/derm-0.1.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "9746262eb5d76d78c3dad2fb3a9a860debcf2104ab3088048b465835a7358811"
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
