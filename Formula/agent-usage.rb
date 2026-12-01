class AgentUsage < Formula
  desc "Tracks Claude Code usage and writes it to a file any app can read"
  homepage "https://github.com/afitzgerald/agent-usage"
  version "0.1.11"
  license "MIT"

  # The macOS zip is one universal binary; brew wants the url per CPU.
  on_macos do
    depends_on macos: :sonoma
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.11/agent-usage-v0.1.11.zip"
      sha256 "a657c79fba3bcca3545bbdcad9832442354cebe1ea9d40fa9d13a49547f5b7b9"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.11/agent-usage-v0.1.11.zip"
      sha256 "a657c79fba3bcca3545bbdcad9832442354cebe1ea9d40fa9d13a49547f5b7b9"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.11/agent-usage-v0.1.11-linux-x86_64.tar.gz"
      sha256 "1e12292689265d014131531c33bf74ce08961bc5b5ac65ef88027048184e4d58"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.11/agent-usage-v0.1.11-linux-aarch64.tar.gz"
      sha256 "79fcbc0f94d9414cccb3dc2a57067ce9a7224d78e7c2124a53173fd9764928fa"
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
