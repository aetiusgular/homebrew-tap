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
      url "https://github.com/aetiusgular/derm/releases/download/v0.2.1/derm-0.2.1-macos.zip"
      sha256 "d58584def27404bf3ec05719d4c4301cb677fa45774dd8a407218f060acbcff6"

      resource "vm-derm" do
        url "https://github.com/aetiusgular/derm/releases/download/v0.2.1/derm-0.2.1-aarch64-unknown-linux-musl.tar.gz"
        sha256 "0608a1f44b2f5e70b74a9891510f2a73b61c4e20199e1c65045715cfce2e076b"
      end
    end
    on_intel do
      url "https://github.com/aetiusgular/derm/releases/download/v0.2.1/derm-0.2.1-macos.zip"
      sha256 "d58584def27404bf3ec05719d4c4301cb677fa45774dd8a407218f060acbcff6"

      resource "vm-derm" do
        url "https://github.com/aetiusgular/derm/releases/download/v0.2.1/derm-0.2.1-x86_64-unknown-linux-musl.tar.gz"
        sha256 "c311dde5ccf17008212e3c60ed55bbbc6012321b8a48ac8d6e4c6a56effe2e19"
      end
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/aetiusgular/derm/releases/download/v0.2.1/derm-0.2.1-x86_64-unknown-linux-musl.tar.gz"
      sha256 "c311dde5ccf17008212e3c60ed55bbbc6012321b8a48ac8d6e4c6a56effe2e19"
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
