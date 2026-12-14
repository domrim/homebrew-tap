class Kituserlookup < Formula
  desc "KIT AD Query Tool"
  homepage "https://gitlab.kit.edu/kit/kit-cert/tools/kituserlookup"
  url "https://gitlab.kit.edu/kit/kit-cert/tools/kituserlookup/-/archive/v2.8.0/kituserlookup-v2.8.0.tar.gz"
  sha256 "b47202fc90081f77d10ba67d4f364c48d1a2aeaf16adc7847b367ca5591e9c40"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/domrim/tap"
    manifest_sha256 "15392158d3fb0c197c8aacfbc2f74bf98c3989a8fa32cadb3f06122898a8a8ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "ff2beab18352d22a34456edd81dd23a116c2aa968c4c52f2f2bb0146c09034f6"
    sha256 cellar: :any,                 x86_64_linux: "bc6dd6b74b2a029f22d4bbae5043b00028c2386e9180b513a8b8fbd189d85301"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-s -w -extldflags '-static' -X gitlab.kit.edu/kit/kit-cert/tools/kituserlookup/v2/cmd.version=#{version} -X gitlab.kit.edu/kit/kit-cert/tools/kituserlookup/v2/cmd.date=#{Date.today}")

    generate_completions_from_executable(bin/"kituserlookup", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kituserlookup version")
  end
end
