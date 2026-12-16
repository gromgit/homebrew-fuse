require_relative "../require/macfuse"

class GitfsMac < Formula
  desc "Version controlled file system"
  homepage "https://www.presslabs.com/gitfs"
  url "https://github.com/vtemian/gitfs/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "3e8361d5bd40f216eced1977d718727d4b9a81957dc670e669c89bb9721d3537"
  license "Apache-2.0"
  head "https://github.com/vtemian/gitfs.git", branch: "main"

  bottle do
    root_url "https://ghcr.io/v2/gromgit/fuse"
    sha256 cellar: :any, arm64_sequoia: "e48dd7b94f4ff6bbec3b51fa4c607a04bdb2338267315d3da988c1d9f6254bd5"
    sha256 cellar: :any, arm64_sonoma:  "903d6859b1d8cb7d0fa54ee4294e6bd3c57d796495b4850ba4cb50b6c5bf7d63"
  end

  depends_on "pkg-config" => :build
  depends_on "rust" => :build
  depends_on MacfuseRequirement
  depends_on :macos
  depends_on "openssl@3"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    setup_fuse3
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "gitfs #{version}", shell_output("#{bin}/gitfs --version")
  end
end
