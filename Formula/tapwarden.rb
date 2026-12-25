class Tapwarden < Formula
  desc "SSH agent for Bitwarden/Vaultwarden with a Touch ID prompt on every signature"
  homepage "https://github.com/7a6163/tapwarden"
  version "0.4.0"
  license "MIT"

  depends_on :macos

  on_macos do
    on_arm do
      url "https://github.com/7a6163/tapwarden/releases/download/v#{version}/tapwarden-v#{version}-aarch64-apple-darwin"
      sha256 "b7a181216545279d7bf5f97b19f911d99de2cd9c7a721f7c9dd2e2044870222c"
    end
    on_intel do
      url "https://github.com/7a6163/tapwarden/archive/refs/tags/v#{version}.tar.gz"
      sha256 "76f96e31289c0e3b2e6dd3eb72164ba463976661ed1dcf0b9f91989abb330853"
      depends_on "rust" => :build
    end
  end

  def install
    if Hardware::CPU.arm?
      binary = "tapwarden-v#{version}-aarch64-apple-darwin"
      chmod 0755, binary
      bin.install binary => "tapwarden"
    else
      system "cargo", "install", *std_cargo_args
    end
  end

  def caveats
    <<~EOS
      Configure a backend, then install the launch agent:
        tapwarden setup
        tapwarden start

      After upgrades the macOS keychain may re-prompt once for access
      (the unsigned binary changed).

      Upgrading from 0.2.x: the agent socket moved out of $TMPDIR. Re-run
      `tapwarden start` and update IdentityAgent in ~/.ssh/config to the
      path it prints.

      Upgrading from 0.3.x: requests through agent forwarding (ssh -A) are
      now refused unless authorization.allow_forwarded is set to true.
    EOS
  end

  test do
    assert_match "tapwarden", shell_output("#{bin}/tapwarden --help")
  end
end
