class AgentUsage < Formula
  desc "Tracks Claude Code usage and writes it to a file any app can read"
  homepage "https://github.com/afitzgerald/agent-usage"
  version "0.1.15"
  license "MIT"

  # The macOS zip is one universal binary; brew wants the url per CPU.
  on_macos do
    depends_on macos: :sonoma
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.15/agent-usage-v0.1.15.zip"
      sha256 "3432dedb8917cba0672381e6c0f975faf2f31f2a369627e376def12bd0f74ac2"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.15/agent-usage-v0.1.15.zip"
      sha256 "3432dedb8917cba0672381e6c0f975faf2f31f2a369627e376def12bd0f74ac2"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.15/agent-usage-v0.1.15-linux-x86_64.tar.gz"
      sha256 "2d9bcb652dbcd5cc409a6aa7b6ddcdfd1a0e40ab8e543e563c80013424f069fa"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.15/agent-usage-v0.1.15-linux-aarch64.tar.gz"
      sha256 "46d2bbba116c0997df62b9f71275e3b53cbcee3ac19ba37557ce084e05236f62"
    end
  end

  def install
    bin.install "agent-usage"
  end

  service do
    run [opt_bin/"agent-usage", "refresh"]
    run_type :interval
    # systemd timers default to one-minute accuracy, and brew can't change it.
    # A 60s interval elapses just after each coalesced wake-up and waits for
    # the next, so runs drift to every two minutes. 30s lands on every one.
    interval OS.mac? ? 60 : 30
    process_type :background
    # Linux leaves output to the journal: journalctl --user -u sh.brew.agent-usage
    if OS.mac?
      log_path "#{Dir.home}/Library/Logs/agent-usage.log"
      error_log_path "#{Dir.home}/Library/Logs/agent-usage.log"
    end
  end

  test do
    assert_match "selftest: ok", shell_output("#{bin}/agent-usage --selftest")
  end
end
