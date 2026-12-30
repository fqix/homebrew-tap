cask "theseus" do
  arch arm: "arm64", intel: "amd64"

  version "0.12.4"
  sha256 arm:   "62187a69c24d71c278df41a243e983582c975ce3383eeec0826d1976b539a348",
         intel: "7e289e1898237965a125ed9599130a598f24a0cc625cee18dc738d5808352fe7"

  url "https://github.com/fqix/theseus/releases/download/v#{version}/theseus-#{version}-macos-#{arch}.dmg"
  name "Theseus"
  desc "Kubernetes desktop app with an MCP server for AI agents"
  homepage "https://fqix.github.io/theseus/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "Theseus.app"

  # Theseus has no Developer ID signature yet, so Gatekeeper would block its first launch.
  # Like the project's install script, drop the quarantine attribute; the download has been
  # checked against sha256 by then.
  preflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{staged_path}}/Theseus.app"]
  end

  uninstall quit: "io.github.fqix.theseus"

  # The service of the cluster network stays on uninstall, which also runs before each upgrade.
  zap launchctl: "io.github.fqix.theseus.tun",
      delete:    [
        "/Library/LaunchDaemons/io.github.fqix.theseus.tun.plist",
        "/Library/PrivilegedHelperTools/io.github.fqix.theseus.tun",
        "/var/log/theseus-tun.log",
      ],
      trash:     [
        "~/.theseus",
        "~/Library/Application Support/theseus",
        "~/Library/Caches/io.github.fqix.theseus",
        "~/Library/Caches/theseus",
        "~/Library/Preferences/io.github.fqix.theseus.plist",
        "~/Library/WebKit/io.github.fqix.theseus",
      ]

  caveats <<~EOS
    Theseus is not signed with an Apple Developer ID. This cask removes the
    quarantine attribute from it, so macOS does not check it on first launch.
  EOS
end
