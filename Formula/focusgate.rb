class Focusgate < Formula
  desc "Low-memory notification and feed router"
  homepage "https://github.com/harshitthek/focusgate"
  head "https://github.com/harshitthek/focusgate.git", branch: "main"

  depends_on "go" => :build

  def install
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags: "-X focusgate/internal/version.Version=#{version}"), "./cmd/focusgate"
    pkgshare.install "focusgate.example.yaml"
  end

  test do
    assert_match "FocusGate", shell_output("#{bin}/focusgate version")
  end
end
