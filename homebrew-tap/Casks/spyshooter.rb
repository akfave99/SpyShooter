# Unpublished 0.1.4 candidate: update after rebuilding with patched dependencies.
cask "spyshooter" do
  version "0.1.4"
  sha256 "6cc0ce9390d990617e46d2e73599d95c475b88181ab889b9444b2ea4255e867a"

  url "https://github.com/akfave99/SpyShooter/releases/download/v#{version}/SpyShooter-#{version}.zip"
  name "SpyShooter"
  desc "Local process findings and security evidence viewer"
  homepage "https://github.com/akfave99/SpyShooter"

  depends_on macos: :tahoe
  depends_on arch: :arm64

  app "SpyShooter.app"
  binary "#{appdir}/SpyShooter.app/Contents/Resources/spyshooter-cli", target: "spyshooter"
end
