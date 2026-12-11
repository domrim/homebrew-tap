class IpcalcNg < Formula
  desc "Modern IPv4/IPv6 ipcalc tool"
  homepage "https://gitlab.com/ipcalc/ipcalc"
  url "https://gitlab.com/ipcalc/ipcalc/-/archive/1.2.1/ipcalc-1.2.1.tar.gz"
  sha256 "59d6d96340a0bc4e06509a60995a126a10417c5dd4065b010f69f052a0a5c6ba"
  license "GPL-2.0-or-later"

  bottle do
    root_url "https://ghcr.io/v2/domrim/tap"
    manifest_sha256 "b7dc73c1630df262cdd603775195e4ac9e26cfc2431c1b9545f658ecf7e8cadd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "d0a3d5be3e82cc708ab7a627fe0c71989c98ec69df532ecfcb871c99ddefbbb0"
    sha256 cellar: :any,                 x86_64_linux: "65b8fc47b2f9a27d80d0ea2fa4c2472c479d9da8254139895dd36389d5ddc07a"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build

  conflicts_with "ipcalc", because: "ipcalc also ships a ipcalc binary"

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    assert_match "Documentation", shell_output("#{bin}/ipcalc 2001:db8::/32")
    assert_match "Documentation", shell_output("#{bin}/ipcalc 192.0.2.0/24")
  end
end
