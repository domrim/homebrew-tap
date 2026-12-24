class Guira < Formula
  desc "RA-Oberfläche für den Teilnehmerservice der DFN-PKI"
  homepage "https://blog.pki.dfn.de/tag/guira-releases/"

  url "https://pki.pca.dfn.de/guira/guira-4.4.1.zip"
  sha256 "f06bc9b0028b353a232eb6f1854157af958040fd2cc488656f103fa0867e4d4f"

  livecheck do
    url "https://blog.pki.dfn.de/feed/"
    regex(/Java RA-Oberfläche Version ?(\d+(?:\.\d+)+)/i)
    strategy :xml do |xml, regex|
      xml.get_elements("rss//channel//item//title").map { |item| item.text[regex, 1] }
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/domrim/tap"
    manifest_sha256 "e9b5e12d63a735fe560624b7cf3e1e6e3ec9e56b4848f41578afb862df312bd9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "09aace2b2bbcf06377ff3e46663df4ea1945c2f8689c47d1b15b86f659b5005c"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "dfd3580bb99018569685f8d0ab4ca7b6f5721c1e25eca0695f0b317797204f95"
  end

  depends_on "openjdk"

  def install
    prefix.install "guira.jar"
    libexec.install Dir["lib/*"]
    bin.install "guira-macosx.command" => "guira"

    inreplace bin/"guira" do |s|
      s.gsub!("./lib", libexec)
      s.sub!(/^dir=.*$/, "dir=#{opt_prefix}")
      s.sub!(/^# JAVA_HOME=.*$/, "JAVA_HOME=#{HOMEBREW_PREFIX}/opt/openjdk")
    end

    inreplace libexec/"guira-env.txt" do |s|
      s.gsub!("./lib", libexec)
    end
  end

  test do
    # no useful test is possible
    system "true"
  end
end
