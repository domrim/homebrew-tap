class Kituserlookup < Formula
  desc "KIT AD Query Tool"
  homepage "https://gitlab.kit.edu/kit/kit-cert/tools/kituserlookup"
  url "https://gitlab.kit.edu/kit/kit-cert/tools/kituserlookup/-/archive/v2.8.0/kituserlookup-v2.8.0.tar.gz"
  sha256 "b47202fc90081f77d10ba67d4f364c48d1a2aeaf16adc7847b367ca5591e9c40"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/domrim/tap"
    manifest_sha256 "426f3f05fa7b24983dfc87589ae93b5e123ab2fc5c7ad2bd8834d7c80b3d3890"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "666b33b93503c6c1012111681634a181f05ad62c913f368cb28e67177d2b8e5d"
    sha256 cellar: :any,                 x86_64_linux: "51e0214b1059ceb023cbeec4061b5a57152d0664af6db39aed2a00b29d66bd29"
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
