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
    manifest_sha256 "a428d9fe83c1263b29e9da54d51faebc64a5a05b2bdfadf97f595179f61e017d"
    sha256 cellar: :any, arm64_golden_gate: "47f739e6d6859ad225a54e51da863a5dedc715121adc59f4b729f5cfa016fb90"
    sha256 cellar: :any, arm64_tahoe:       "3e389f9a39509b2c55e0d198030c30d90697bc6c1e2f43f1f4f65080de973794"
    sha256 cellar: :any, arm64_sequoia:     "8adc5229da0227a65c590f6c7ae9e05c3bbddb2cc24b831a329d30797c4b396b"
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
