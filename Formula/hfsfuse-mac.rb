require_relative "../require/macfuse"

class HfsfuseMac < Formula
  desc "FUSE driver for HFS+ filesystems (read-only)"
  homepage "https://github.com/0x09/hfsfuse"
  url "https://github.com/0x09/hfsfuse/releases/download/0.479/hfsfuse-0.479.tar.gz"
  sha256 "76ef636b7efd5014983b4da7f9e3651b6726ed828c8ad9ad2ca0bbd65f8a6550"
  license all_of: ["BSD-2-Clause", "MIT"]
  head "https://github.com/0x09/hfsfuse.git", branch: "master"

  bottle do
    root_url "https://ghcr.io/v2/gromgit/fuse"
    sha256 cellar: :any, arm64_tahoe:   "f8725b64d0011757f604ceeac28b0c0899b3609397bb1ab7acb6bca7d2e8d517"
    sha256 cellar: :any, arm64_sequoia: "a03cd998233b96666393a8b9a838643a45a0181d836b7cffd1ada4a1e146f30a"
  end

  depends_on "libarchive"
  depends_on "lzfse"
  depends_on MacfuseRequirement
  depends_on :macos

  def install
    setup_fuse
    system "make", "install", "prefix=#{prefix}"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/hfsfuse --version 2>&1")
    system bin/"hfsdump"
  end
end
