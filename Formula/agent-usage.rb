class AgentUsage < Formula
  desc "Tracks Claude Code usage and writes it to a file any app can read"
  homepage "https://github.com/afitzgerald/agent-usage"
  version "0.1.16"
  license "MIT"

  # The macOS zip is one universal binary; brew wants the url per CPU.
  on_macos do
    depends_on macos: :sonoma
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.16/agent-usage-v0.1.16.zip"
      sha256 "12bcf0129fe1f0352c1c3e1d4990bca2cdd0b89b95e373c4035a817b2a97ff59"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.16/agent-usage-v0.1.16.zip"
      sha256 "12bcf0129fe1f0352c1c3e1d4990bca2cdd0b89b95e373c4035a817b2a97ff59"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.16/agent-usage-v0.1.16-linux-x86_64.tar.gz"
      sha256 "aaf1292b2f9c39c9529bc7fe58e268ea081690315aad49745556b08b6922facd"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.16/agent-usage-v0.1.16-linux-aarch64.tar.gz"
      sha256 "45803eb1aafd2ab01d396615afa9705e26ef640a36308f5b8e7b2a820531c0e3"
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
