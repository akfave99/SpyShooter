cask "spyshooter" do
  version "0.1.5"
  sha256 "f1d0ba1ece05fe5354830648aca4e2ee85afe7919825c72f35d1284e849685be"

  url "https://github.com/akfave99/SpyShooter/releases/download/v#{version}/SpyShooter-#{version}.zip"
  name "SpyShooter"
  desc "Local process findings and security evidence viewer"
  homepage "https://github.com/akfave99/SpyShooter"

  depends_on macos: :tahoe
  depends_on arch: :arm64

  app "SpyShooter.app"
  binary "#{appdir}/SpyShooter.app/Contents/Resources/spyshooter-cli", target: "spyshooter"
end
