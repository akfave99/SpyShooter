# SpyShooter Homebrew tap

This directory is prepared as the contents of the future
`akfave99/homebrew-spyshooter` repository. The cask points to the matching
versioned archive in `akfave99/SpyShooter` and verifies its SHA-256.

**The tap and release do not exist yet.** Once the owner publishes both the
release archive and this tap, users can install on Apple Silicon with macOS 26
or later:

```sh
brew tap akfave99/spyshooter
brew install --cask akfave99/spyshooter/spyshooter
```

On each release, upload the exact signed archive, confirm its public HTTPS URL,
and update both `version` and `sha256`. Test installation, launch, update, and
uninstall before calling the release available. The current release candidate
is signed but not notarized; macOS may ask users to approve its first launch.
Uninstall preserves the user's collected data and Keychain items.
