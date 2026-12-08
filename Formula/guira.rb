class Guira < Formula
  desc "RA-Oberfläche für den Teilnehmerservice der DFN-PKI"
  homepage "https://blog.pki.dfn.de/tag/guira-releases/"

  url "https://pki.pca.dfn.de/guira/guira-4.4.zip"
  sha256 "2a02b8f7f635f1baa670324b87e0f3eb760cfbb7c5baefd6f6c960831e992aa4"

  livecheck do
    url "https://blog.pki.dfn.de/feed/"
    regex(/Java RA-Oberfläche Version ?(\d+(?:\.\d+)+)/i)
    strategy :xml do |xml, regex|
      xml.get_elements("rss//channel//item//title").map { |item| item.text[regex, 1] }
    end
  end

  bottle do
    root_url "https://ghcr.io/v2/domrim/tap"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "fcf4dc0ac740246e5bc4f3b96bb79003cf3c20b3fd8291ce7d214e77d0044c80"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "552c88d996cbf1ef9a79fdf27b7718aa45f5cfcbe84376d6c6e19433231b8b6a"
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
