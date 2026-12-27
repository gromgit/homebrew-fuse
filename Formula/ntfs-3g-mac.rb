require_relative "../require/macfuse"

class Ntfs3gMac < Formula
  desc "Read-write NTFS driver for FUSE"
  homepage "https://www.tuxera.com/community/open-source-ntfs-3g/"
  # tuxera.com returns 403 to CI runners, so use the GitHub tag tarball instead
  url "https://github.com/tuxera/ntfs-3g/archive/refs/tags/2026.12.17.tar.gz"
  sha256 "ef5265214fb71bcd3afebc03f6b2da613431d15c6500c3135a2dcf45591e026a"
  license all_of: ["GPL-2.0-or-later", "LGPL-2.0-or-later"]
  head "https://github.com/tuxera/ntfs-3g.git", branch: "edge"

  livecheck do
    url :head
    strategy :github_latest
  end

  bottle do
    root_url "https://ghcr.io/v2/gromgit/fuse"
    manifest_sha256 "13fee18c5a4cd2549556393bd491bd851a46b7d257fd7a89b4f8bede25056f22"
    sha256 cellar: :any, arm64_golden_gate: "f368af9ed75e0971740c426d26e91a88874cc412a9ef5ad2d3230b001abeeb42"
    sha256 cellar: :any, arm64_tahoe:       "23bb2044edefa34bcf1eed6e2d840f9b2510bb2a6cf932c027711fbb6d9f88cc"
    sha256 cellar: :any, arm64_sequoia:     "37b80dafc8e8f500e1fb7c888d77612e0391af504302b17b9e68acbdc187232e"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libgcrypt" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build
  depends_on "coreutils" => :test
  depends_on "gettext"
  depends_on MacfuseRequirement
  depends_on :macos

  def install
    # Waiting for FUSE 3 to be supported: https://github.com/tuxera/ntfs-3g/issues/54
    setup_fuse
    ENV.append "LDFLAGS", "-lintl"

    args = %W[
      --exec-prefix=#{prefix}
      --mandir=#{man}
      --with-fuse=external
      --enable-extras
      --disable-fuse3
    ]

    system "./autogen.sh"
    # Workaround for hardcoded /sbin in ntfsprogs
    inreplace Dir["{ntfsprogs,src}/Makefile.in"], "$(DESTDIR)/sbin/", "$(DESTDIR)#{sbin}/"
    system "./configure", *args, *std_configure_args
    system "make"
    system "make", "install"

    # Install a script that can be used to enable automount
    File.open("#{sbin}/mount_ntfs", File::CREAT|File::TRUNC|File::RDWR, 0755) do |f|
      f.puts <<~EOS
        #!/bin/bash

        VOLUME_NAME="${@:$#}"
        VOLUME_NAME=${VOLUME_NAME#/Volumes/}
        USER_ID=#{Process.uid}
        GROUP_ID=#{Process.gid}

        if [ "$(/usr/bin/stat -f %u /dev/console)" -ne 0 ]; then
          USER_ID=$(/usr/bin/stat -f %u /dev/console)
          GROUP_ID=$(/usr/bin/stat -f %g /dev/console)
        fi

        #{opt_bin}/ntfs-3g \\
          -o volname="${VOLUME_NAME}" \\
          -o local \\
          -o negative_vncache \\
          -o auto_xattr \\
          -o auto_cache \\
          -o noatime \\
          -o windows_names \\
          -o streams_interface=openxattr \\
          -o inherit \\
          -o uid="$USER_ID" \\
          -o gid="$GROUP_ID" \\
          -o allow_other \\
          -o big_writes \\
          "$@" >> /var/log/mount-ntfs-3g.log 2>&1

        exit $?;
      EOS
    end
  end

  test do
    # create a small raw image, format and check it
    ntfs_raw = testpath/"ntfs.raw"
    system Formula["coreutils"].libexec/"gnubin/truncate", "--size=10M", ntfs_raw
    ntfs_label_input = "Homebrew"
    system sbin/"mkntfs", "--force", "--fast", "--label", ntfs_label_input, ntfs_raw
    system bin/"ntfsfix", "--no-action", ntfs_raw
    ntfs_label_output = shell_output("#{sbin}/ntfslabel #{ntfs_raw}")
    assert_match ntfs_label_input, ntfs_label_output
  end
end
