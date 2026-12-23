class AgentUsage < Formula
  desc "Tracks Claude Code usage and writes it to a file any app can read"
  homepage "https://github.com/afitzgerald/agent-usage"
  version "0.1.13"
  license "MIT"

  # The macOS zip is one universal binary; brew wants the url per CPU.
  on_macos do
    depends_on macos: :sonoma
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.13/agent-usage-v0.1.13.zip"
      sha256 "9970dc329c3d2ab3b92154092209a16c1cb128de444a631b633071f8011ca63c"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.13/agent-usage-v0.1.13.zip"
      sha256 "9970dc329c3d2ab3b92154092209a16c1cb128de444a631b633071f8011ca63c"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.13/agent-usage-v0.1.13-linux-x86_64.tar.gz"
      sha256 "60c838c3d90302c054e90befa26a8efa9d06a783711aa0730f86d38272126868"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.13/agent-usage-v0.1.13-linux-aarch64.tar.gz"
      sha256 "de5559b8e241cb834e4e21a21ef8f37af7b29757d02c6bc652aa1366e5ccf3d7"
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
