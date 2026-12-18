cask "spyshooter" do
  version "0.1.5"
  sha256 "b88720d80e399981acc1afd917440f86df51b2cc9061d0fdb5a6a5a663b98461"

  url "https://github.com/akfave99/SpyShooter/releases/download/v#{version}/SpyShooter-#{version}.zip"
  name "SpyShooter"
  desc "Local process findings and security evidence viewer"
  homepage "https://github.com/akfave99/SpyShooter"

  depends_on macos: :tahoe
  depends_on arch: :arm64

  app "SpyShooter.app"
  binary "#{appdir}/SpyShooter.app/Contents/Resources/spyshooter-cli", target: "spyshooter"
end
