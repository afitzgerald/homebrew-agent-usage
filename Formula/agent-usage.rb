class AgentUsage < Formula
  desc "Tracks Claude Code usage and writes it to a file any app can read"
  homepage "https://github.com/afitzgerald/agent-usage"
  version "0.1.18"
  license "MIT"

  # The macOS zip is one universal binary; brew wants the url per CPU.
  on_macos do
    depends_on macos: :sonoma
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.18/agent-usage-v0.1.18.zip"
      sha256 "ea9678f7d3c64f071134d8f605e2be9f949ea5389681c7f9f3acbcde33287947"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.18/agent-usage-v0.1.18.zip"
      sha256 "ea9678f7d3c64f071134d8f605e2be9f949ea5389681c7f9f3acbcde33287947"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.18/agent-usage-v0.1.18-linux-x86_64.tar.gz"
      sha256 "50c02add2ccf529101c2a68781ca0dfeb647c070f97b431a19b4e3b7648fb0fe"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.18/agent-usage-v0.1.18-linux-aarch64.tar.gz"
      sha256 "7c43551a2f0efb4359fa399657f8c3bd7bc0a53cda7012d4a2f293a0367eee6b"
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
