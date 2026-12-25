class PipeBridge < Formula
  desc "Bridge between pi extension and the Pipe iOS app"
  homepage "https://github.com/lkebin/pipe"
  version "0.1.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lkebin/pipe/releases/download/v0.1.0/pipe-bridge_0.1.0_darwin_arm64.tar.gz"
      sha256 "37bd52ea489e60fc9d38930ba65f1b5cf82df3f7a9fe87046ea88e4a9fb089ce"
    else
      url "https://github.com/lkebin/pipe/releases/download/v0.1.0/pipe-bridge_0.1.0_darwin_amd64.tar.gz"
      sha256 "004d7531e0a337a537fe4751171d98cde80eac47d33b20d4151199e68041e181"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lkebin/pipe/releases/download/v0.1.0/pipe-bridge_0.1.0_linux_arm64.tar.gz"
      sha256 "3d90669b914d7fce4565bedcab175060809c61c8ef26e3f85a47108bfcce94e0"
    else
      url "https://github.com/lkebin/pipe/releases/download/v0.1.0/pipe-bridge_0.1.0_linux_amd64.tar.gz"
      sha256 "ba67aacfa3d85342de5f7b5a33b16fb494cf28cee550a53de116ad29b0083cb6"
    end
  end

  head "https://github.com/lkebin/pipe.git", branch: "main"

  def install
    bin.install "pipe-bridge"
  end

  service do
    run [opt_bin/"pipe-bridge", "-listen", "0.0.0.0:7473"]
    keep_alive true
    log_path var/"log/pipe-bridge.log"
    error_log_path var/"log/pipe-bridge.log"
    working_dir var
    environment_variables PATH: std_service_path_env
  end

  test do
    assert_match "listen address", shell_output("#{bin}/pipe-bridge -h 2>&1")
  end
end
