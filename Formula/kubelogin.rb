class Kubelogin < Formula
  desc "OpenID Connect authentication plugin for kubectl"
  homepage "https://github.com/int128/kubelogin"
  url "https://github.com/int128/kubelogin/archive/refs/tags/v1.36.5.tar.gz"
  sha256 "c22864749dfc7d299ec18bead6e32501de6f278fcb0d82781feb63d65f3d80ed"
  license "Apache-2.0"
  head "https://github.com/int128/kubelogin.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/domrim/tap"
    manifest_sha256 "f0b051cacc7fd065ce1bc54fa157439a8eeede7e68641fe6bde88766ed74420a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "e092f50dd34ea20afc026fd823c4b9480158873d9ab248b148df5f5d97a55dcf"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "6053fefa4e25aa6691b8506b30970a893a990bd3ba628b7c02c1d3ba8785ac04"
  end

  depends_on "go" => :build
  depends_on "kubernetes-cli" => :test

  # `test do` block performs OIDC discovery against samples.auth0.com
  patch do
    url "https://github.com/twobiers/kubelogin/commit/8844bfcb08dbd28a565139f0761d6c053466a7a1.patch?full_index=1"
    sha256 "4f7f12efeca47fd72e507bee953d006d80bef2f46b5d3dafecb56d869cbd2094"
  end

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"kubectl-oidc_login")

    generate_completions_from_executable(bin/"kubectl-oidc_login", shell_parameter_format: :cobra)
  end

  test do
    version_output = shell_output("#{bin}/kubectl-oidc_login --version")
    assert_match version.to_s, version_output

    assert_equal version_output, shell_output("kubectl oidc-login --version")

    # Connect to non-existant OIDC endpoint
    get_token_output = shell_output("kubectl oidc-login get-token " \
                                    "--oidc-issuer-url=https://fake.domain.invalid/ " \
                                    "--oidc-client-id=test-invalid" \
                                    "--skip-open-browser 2>&1 || :")
    assert_match "fake.domain.invalid/.well-known/openid-configuration", get_token_output
    assert_match "no such host", get_token_output

    # Connect to real test OIDC endpoint, with invalid client-id
    # This is a public test server: https://openidconnect.net
    get_token_output = shell_output("kubectl oidc-login get-token " \
                                    "--oidc-issuer-url=https://samples.auth0.com/ " \
                                    "--oidc-client-id=test-invalid " \
                                    "--skip-open-browser --authentication-timeout-sec 1 2>&1 || :")
    assert_match "Please visit the following URL in your browser: http://localhost", get_token_output
    assert_match "authorization error: context deadline exceeded", get_token_output
  end
end
