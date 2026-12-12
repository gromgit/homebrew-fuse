require_relative "../require/macfuse"

class GcsfuseMac < Formula
  desc "User-space file system for interacting with Google Cloud"
  homepage "https://github.com/googlecloudplatform/gcsfuse"
  url "https://github.com/GoogleCloudPlatform/gcsfuse/archive/refs/tags/v4.1.0.tar.gz"
  sha256 "2601612034c72989c219cfafb1654c3e996e7b0ff03dec32e8258497d8539685"
  license "Apache-2.0"
  head "https://github.com/GoogleCloudPlatform/gcsfuse.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/gromgit/fuse"
    manifest_sha256 "32632664aee1b647b8ee1468afefb6c91352bfd6017b15d147727a8f54da099a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d9761f39e48a7e3c3cf23dff07ec6be23096156e47af98ab83933789834806fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a131214495c8e720abbb01f9e33b484567ba2de4fd3d9e522eff79a3fab9e95"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bde36246f7fa261957de97097a61b7c0d88cfed6fdf4cf835b0f3b6833129131"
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
