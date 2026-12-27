require_relative "../require/macfuse"

class GcsfuseMac < Formula
  desc "User-space file system for interacting with Google Cloud"
  homepage "https://github.com/googlecloudplatform/gcsfuse"
  url "https://github.com/GoogleCloudPlatform/gcsfuse/archive/refs/tags/v4.2.0.tar.gz"
  sha256 "d728c9ce4f81d432f825cb1068bddb89c6d883a990b00b26b1f6f29c1ca70eaf"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/gcsfuse.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/gromgit/fuse"
    manifest_sha256 "364fac73f88c95c52f1ec4d6d8ac96bc3c45ccf96ba645240356da3ae3a37f43"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "428196010ceeaddcfe36cddb5aa0510110a09a95bd4934d9b907cf83cb106f49"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5b8e381d7fa1a9d6bcfa3529aaecaf80b2990acd17753fde030c308231f5267f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cc285b3027c03763249b947ae8cd413b41baf79f5d113459a335325d58cfad67"
  end

  depends_on "go" => :build
  depends_on MacfuseRequirement
  depends_on :macos

  # Remove stuff that fails compilation:-
  # 1. Linux-only syscalls
  # 2. O_DIRECT support (jacobsa/fuse exports different interfaces across platforms)
  patch do
    file "Patches/gcsfuse/3.13.0.patch"
    type :unofficial
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    setup_fuse

    # `build_gcsfuse` builds with its own temporary GOPATH;
    # keep using the module cache populated in `fetch`.
    ENV["GOMODCACHE"] = "#{ENV.fetch("GOPATH")}/pkg/mod"

    # Build the build_gcsfuse tool.
    system "go", "build", "./tools/build_gcsfuse"

    # Use that tool to build gcsfuse itself.
    gcsfuse_version = build.head? ? Utils.git_short_head : version.to_s
    system "./build_gcsfuse", buildpath, prefix, gcsfuse_version
  end

  def caveats
    <<~EOS
      Upstream doesn't actively support macOS (https://github.com/GoogleCloudPlatform/gcsfuse/issues/1299).
    EOS
  end

  test do
    system bin/"gcsfuse", "--help"
    system "#{sbin}/mount_gcsfuse", "--help"
  end
end
