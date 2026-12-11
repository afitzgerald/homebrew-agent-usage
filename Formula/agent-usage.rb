class AgentUsage < Formula
  desc "Tracks Claude Code usage and writes it to a file any app can read"
  homepage "https://github.com/afitzgerald/agent-usage"
  version "0.1.12"
  license "MIT"

  # The macOS zip is one universal binary; brew wants the url per CPU.
  on_macos do
    depends_on macos: :sonoma
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.12/agent-usage-v0.1.12.zip"
      sha256 "5a8c7074af271dedf8d2dfbac75229de6b3519be0e012518848bb8774ff3929c"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.12/agent-usage-v0.1.12.zip"
      sha256 "5a8c7074af271dedf8d2dfbac75229de6b3519be0e012518848bb8774ff3929c"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.12/agent-usage-v0.1.12-linux-x86_64.tar.gz"
      sha256 "3ef394e0132172c2c48af2e0e52a2967339497c2cfa7c0786282a271adf2c4fc"
    end
    on_arm do
      url "https://github.com/afitzgerald/agent-usage/releases/download/v0.1.12/agent-usage-v0.1.12-linux-aarch64.tar.gz"
      sha256 "7be3c23777b368a3ab7fc04c29c2a078cbb92bc75dc277912b411b42a237c958"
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
