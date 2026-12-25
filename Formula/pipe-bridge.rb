class PipeBridge < Formula
  desc "Bridge between pi extension and the Pipe iOS app"
  homepage "https://github.com/lkebin/pipe"
  url "https://github.com/lkebin/pipe/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "d24ff63af522df4801ce4bd9156153ce2f9f4595b9a05ce6c788baa7a750b640"
  license "MIT"
  head "https://github.com/lkebin/pipe.git", branch: "main"

  depends_on "go" => :build

  def install
    cd "bridge" do
      system "go", "build", *std_go_args(ldflags: "-s -w"), "-o", bin/"pipe-bridge", "."
    end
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
