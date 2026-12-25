class PipeBridge < Formula
  desc "Bridge between pi extension and the Pipe iOS app"
  homepage "https://github.com/lkebin/pipe"
  version "0.1.3"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/lkebin/pipe/releases/download/v0.1.3/pipe-bridge_0.1.3_darwin_arm64.tar.gz"
      sha256 "69a323bb02347cec71953963381ff2a90e6fe7e2202adb02801c7f00cb806a36"
    else
      url "https://github.com/lkebin/pipe/releases/download/v0.1.3/pipe-bridge_0.1.3_darwin_amd64.tar.gz"
      sha256 "de153e11061a88de35d2f46a9b26fee17b30e0f6853ccdfc1bd68f60d0e1575d"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/lkebin/pipe/releases/download/v0.1.3/pipe-bridge_0.1.3_linux_arm64.tar.gz"
      sha256 "c0ad753501c9ba6be67d3bab056c289bfd84662b4742afb8d21b7c23ae250e65"
    else
      url "https://github.com/lkebin/pipe/releases/download/v0.1.3/pipe-bridge_0.1.3_linux_amd64.tar.gz"
      sha256 "a270f1dce9a1f4ca713f7256309812c24e9df342f06867c27491cc74acdda434"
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
