class AgentUsage < Formula
  desc "Tracks Claude Code usage and writes it to a file any app can read"
  homepage "https://github.com/afitzgerald/agent-usage"
  version "0.1.17"
  license "MIT"

  # The macOS zip is one universal binary; brew wants the url per CPU.
  on_macos do
    depends_on macos: :sonoma
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.17/agent-usage-v0.1.17.zip"
      sha256 "df36cbebf621f414b70d808953da671e69510a891ad1f5a7c4351dc0a05644ea"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.17/agent-usage-v0.1.17.zip"
      sha256 "df36cbebf621f414b70d808953da671e69510a891ad1f5a7c4351dc0a05644ea"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.17/agent-usage-v0.1.17-linux-x86_64.tar.gz"
      sha256 "3c6477f56663ae9fa3120bff0f74683872ec621bdec87c36de80f1e8138b1dc0"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.17/agent-usage-v0.1.17-linux-aarch64.tar.gz"
      sha256 "ec24a895deb51be52334517076e330ea6278deee360cc5c3a09af13b646c0aaf"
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
