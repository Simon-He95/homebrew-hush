# Rendered by scripts/publish-macos.sh into the public tap repository (Casks/hush.rb).
# The slots below are filled from the checksums of the assets that were just staged. Each one is a whole
# block rather than a word, because a cask may only name a build the release actually carries: an
# `on_intel` url pointing at an asset nobody uploaded is a 404 that arrives as a Homebrew error. A slot
# left unfilled makes the publish step refuse before anything is pushed.
#
# Two stanza spellings are Homebrew-version-specific and were both wrong here until the cask was loaded
# by brew's own DSL (scripts/dist/cask-dsl-check.rb) rather than merely parsed with `ruby -c`:
#   * the per-architecture checksum keywords are `arm:` and `intel:`. `arm64:` is not a keyword the
#     stanza accepts (cask/dsl.rb#sha256), so the file raised `unknown keyword: :arm64` at load.
#   * `depends_on macos: ">= :ventura"` is deprecated in favour of the bare version symbol.
cask "hush" do
  version "0.1.0"
  sha256 arm: "da4de07694521e0f8eaf24af7bdece903131fa56dc0d1c50123a7ba46804ea3f"

  on_arm do
    url "https://github.com/Simon-He95/hush-releases/releases/download/v#{version}/hush-#{version}-arm64.zip"
  end

  name "Hush"
  desc "Local-first messaging workbench with an embedded browser"
  homepage "https://github.com/Simon-He95/hush"

  livecheck do
    url "https://github.com/Simon-He95/hush-releases/releases"
    strategy :github_latest
  end

  depends_on macos: :ventura
  # The Intel build is not published for this version, so an x86_64 Mac is told that out
  # loud instead of being sent to a url that does not exist. Drop this line when amd64 is staged.
  depends_on arch: :arm64

  # Ad hoc signed and not notarized, which is exactly why this cask is a usable channel: Homebrew
  # downloads with its own client, the file carries no com.apple.quarantine, and Gatekeeper never
  # assesses it. A browser download of the same .dmg does get blocked.
  app "Hush.app"

  uninstall quit: "dev.localagent.desktop"

  # ~/.local-agent is deliberately absent: it holds the browser profiles, website login sessions,
  # artifacts and conversations. Wiping them as a side effect of --zap is not what a person means by
  # "remove the app", so it stays a manual step.
  zap trash: [
        "~/Library/Preferences/dev.localagent.desktop.plist",
        "~/Library/WebKit/dev.localagent.desktop",
      ]
end
