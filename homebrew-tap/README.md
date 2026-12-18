# SpyShooter Homebrew tap

This directory is prepared for the `akfave99/homebrew-spyshooter` repository.
The cask points to the matching versioned archive in `akfave99/SpyShooter` and
verifies its SHA-256.

**The public tap and release are not available yet.** Once the owner publishes
both the release archive and this tap, users can install on Apple Silicon with
macOS 26 or later:

```sh
brew tap akfave99/spyshooter
brew install --cask akfave99/spyshooter/spyshooter
```

The current 0.1.4 cask refers to an older candidate with dependency advisories;
it must be updated and retested against a corrected build before publication.
On each release, upload the exact signed archive, confirm its public HTTPS URL,
and update both `version` and `sha256`. Test installation, launch, update, and
uninstall before calling the release available. The current release candidate
is signed but not notarized; macOS may ask users to approve its first launch.
Uninstall preserves the user's collected data and Keychain items.
