# Homebrew formula for derm, rendered by packaging/homebrew/render.mjs from a
# release's SHA256SUMS. It goes in aetiusgular/homebrew-tap as Formula/derm.rb.
#
# Prebuilt binaries from the GitHub release: the macOS zip (universal, signed,
# notarized) and the Linux x86_64 musl tarball. Homebrew marks only casks as
# quarantined (Library/Homebrew/cask/download.rb), so Gatekeeper does not check
# these. The daemon is not started by the install: `brew services start derm`.
#
# On a Mac the formula also installs a Linux derm for the machine's
# architecture as libexec/kit/derm-linux-<arch>, from the same release's
# Linux tarball. `derm run --boundary sbx` carries it into the sandbox's
# Linux VM as the agent's gate (crates/derm-cli/src/run/boundary/kit.rs,
# vm_derm_off_linux, which looks beside the install). It never runs on the
# Mac itself.
class Derm < Formula
  desc "Gate, boundary and audit around any coding agent"
  homepage "https://github.com/aetiusgular/derm"
  license "MIT"

  # One universal zip for both; brew style allows url only under on_arm and
  # on_intel inside on_macos (FormulaAudit/ComponentsOrder).
  on_macos do
    on_arm do
      url "https://github.com/aetiusgular/derm/releases/download/v0.2.0/derm-0.2.0-macos.zip"
      sha256 "6ac605ed493ab8f9f84f123ce3390d9f4905a110b2427a88ec21ab204452ff61"

      resource "vm-derm" do
        url "https://github.com/aetiusgular/derm/releases/download/v0.2.0/derm-0.2.0-aarch64-unknown-linux-musl.tar.gz"
        sha256 "97f372cc831de9a611636b4cff3d8f3228c60cf159e6bdf5ca623b451886af53"
      end
    end
    on_intel do
      url "https://github.com/aetiusgular/derm/releases/download/v0.2.0/derm-0.2.0-macos.zip"
      sha256 "6ac605ed493ab8f9f84f123ce3390d9f4905a110b2427a88ec21ab204452ff61"

      resource "vm-derm" do
        url "https://github.com/aetiusgular/derm/releases/download/v0.2.0/derm-0.2.0-x86_64-unknown-linux-musl.tar.gz"
        sha256 "e25feb7c16249177e1e572dae0fb5b915e0fb7e1a641d7c164d410fb71bce07e"
      end
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/aetiusgular/derm/releases/download/v0.2.0/derm-0.2.0-x86_64-unknown-linux-musl.tar.gz"
      sha256 "e25feb7c16249177e1e572dae0fb5b915e0fb7e1a641d7c164d410fb71bce07e"
    end
  end

  def install
    bin.install "derm", "derm-daemon"
    bin.install "derm-audit-feed" if OS.linux?
    doc.install "README.md", "NOTICE"
    return unless OS.mac?

    # The gate for the sbx VM: derm from the Linux tarball, under the name
    # derm looks for beside its own install.
    vm_arch = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    resource("vm-derm").stage do
      (libexec/"kit").install "derm" => "derm-linux-#{vm_arch}"
    end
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
    if OS.mac?
      vm_arch = Hardware::CPU.arm? ? "aarch64" : "x86_64"
      assert_predicate libexec/"kit/derm-linux-#{vm_arch}", :executable?
    end
  end
end
