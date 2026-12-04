require_relative "../require/macfuse"

class GcsfuseMac < Formula
  desc "User-space file system for interacting with Google Cloud"
  homepage "https://github.com/googlecloudplatform/gcsfuse"
  url "https://github.com/GoogleCloudPlatform/gcsfuse/archive/refs/tags/v4.0.0.tar.gz"
  sha256 "c464b321e541713839d0fa72f7122b82c1460b2d2a721c55a8bb4e4ee04860ef"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/gcsfuse.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/gromgit/fuse"
    manifest_sha256 "3ec2af5afdc661b5775ae41c88c29250ca4437f8da04529cf5dbb8cbbb6d0829"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c102405409959968a447eab77a9b103a2af60af5e80a4ad797da110c045ba35"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "95e7e929610070368be49681583d14238315e863f4e7f3a3c6fac1fe279ee5c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac889e20c228f61e05f2873aa08e7f8a644f5e61bffa5530214b5439b2041f27"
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
