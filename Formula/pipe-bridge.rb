class PipeBridge < Formula
  desc "Bridge between pi extension and the Pipe iOS app"
  homepage "https://github.com/lkebin/pipe"
  version "0.1.2"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lkebin/pipe/releases/download/v0.1.2/pipe-bridge_0.1.2_darwin_arm64.tar.gz"
      sha256 "1578be219ccbcfdc63076fed67ec3fadfd9cd30c7cbff7e667efce3eb829c59f"
    else
      url "https://github.com/lkebin/pipe/releases/download/v0.1.2/pipe-bridge_0.1.2_darwin_amd64.tar.gz"
      sha256 "b101094a650eed419fafb619508c4d0983ca17aa699d825644946505596e4f3e"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lkebin/pipe/releases/download/v0.1.2/pipe-bridge_0.1.2_linux_arm64.tar.gz"
      sha256 "c2b1216aea920b59f860ef99b0a3db6007e923cd7738d9cd5bd93187f4684012"
    else
      url "https://github.com/lkebin/pipe/releases/download/v0.1.2/pipe-bridge_0.1.2_linux_amd64.tar.gz"
      sha256 "1700ae61a77f7b8cf6dd341a54feb1f762b7a5a1793ea0c3ba844d5c0c54893b"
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
