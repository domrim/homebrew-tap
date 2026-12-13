class ElementProfiles < Formula
  desc "Manage per-account Element (Matrix) profile applications with custom icons"
  homepage "https://gitlab.com/collective-ai-slop/element-profiles"
  url "https://gitlab.com/collective-ai-slop/element-profiles/-/archive/v0.6.0/element-profiles-v0.6.0.tar.gz"
  sha256 "a079fe1491f253d67d03a358711d1a28cae3aa51d0558c36c53076a6047a4e09"
  head "https://gitlab.com/collective-ai-slop/element-profiles.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/domrim/tap"
    manifest_sha256 "7db93d441b0c5a23540ecdd491c81ed006dc46884ed9905a2235e45fb98f026b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe: "599ce4e0fa628509700b23a6c1cd8a3601881bc15950f0a9b2be39a4c3c4c929"
  end

  depends_on xcode: :build
  depends_on :macos
  uses_from_macos "swift", since: :tahoe # Swift 6.2

  def install
    chdir "ElementProfiles" do
      system "swift", "build", "--disable-sandbox", "-c", "release"
      bin.install ".build/release/element-profiles"
    end

    generate_completions_from_executable(bin/"element-profiles", "--generate-completion-script")
  end

  test do
    assert_match "Manage Element profile applications.", shell_output("#{bin}/element-profiles --help")
  end
end
