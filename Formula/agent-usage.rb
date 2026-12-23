class AgentUsage < Formula
  desc "Tracks Claude Code usage and writes it to a file any app can read"
  homepage "https://github.com/afitzgerald/agent-usage"
  version "0.1.14"
  license "MIT"

  # The macOS zip is one universal binary; brew wants the url per CPU.
  on_macos do
    depends_on macos: :sonoma
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.14/agent-usage-v0.1.14.zip"
      sha256 "c65bdf53a844304bf933730a0d82b461d2ed795e347d62e498fc96618b80dcf7"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.14/agent-usage-v0.1.14.zip"
      sha256 "c65bdf53a844304bf933730a0d82b461d2ed795e347d62e498fc96618b80dcf7"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.14/agent-usage-v0.1.14-linux-x86_64.tar.gz"
      sha256 "8c6820789566f2e831abe796ac9b5f953b22e645cb08627fdac38615db953b58"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.14/agent-usage-v0.1.14-linux-aarch64.tar.gz"
      sha256 "05507b27f0282425611d22fb0aca6a71097c54ffe42ce0757823d6179b0d3403"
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
