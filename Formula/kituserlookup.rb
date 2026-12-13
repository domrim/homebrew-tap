class Kituserlookup < Formula
  desc "KIT AD Query Tool"
  homepage "https://gitlab.kit.edu/kit/kit-cert/tools/kituserlookup"
  url "https://gitlab.kit.edu/kit/kit-cert/tools/kituserlookup/-/archive/v2.7.0/kituserlookup-v2.7.0.tar.gz"
  sha256 "467c687bc5108770f21db1f85edcc43298302ec1bfdae5968c38c00fd58422dc"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/domrim/tap"
    manifest_sha256 "abc30b2e02305e3c0d4c1d184823647857c9d3775cf08951b1c259a0ab34ccc9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "b0c068db2c34df6c19631e5ad213bff38261847ce83bd3f43eb0e0022d22e4b9"
    sha256 cellar: :any,                 x86_64_linux: "c38dfe5df30767e2982b89dd7ff4eafbb09db5286ebc5f84995ef34e16c35698"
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
