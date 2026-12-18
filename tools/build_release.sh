#!/bin/bash
set -euo pipefail
PROJECT_DIR=$(cd "$(dirname "$0")/.." && pwd)
BUILD_DIR=$(mktemp -d "${TMPDIR:-/tmp}/spyshooter-release.XXXXXX")
trap 'rm -rf "$BUILD_DIR"' EXIT
IDENTITY="${SPYSHOOTER_SIGN_IDENTITY:--}"
TEAM_ID="${SPYSHOOTER_SIGN_TEAM_ID:-}"
if [ "$IDENTITY" != '-' ] && [ -z "$TEAM_ID" ]; then
  echo 'SPYSHOOTER_SIGN_TEAM_ID is required for Developer ID release builds.' >&2
  exit 1
fi
export SPYSHOOTER_SIGN_IDENTITY="$IDENTITY"
export SPYSHOOTER_SIGN_TEAM_ID="$TEAM_ID"
uv run --no-project --python 3.12 python "$PROJECT_DIR/tools/download_release_sources.py"
rsync -a --exclude='.git' --exclude='.venv' --exclude='release' --exclude='build' --exclude='dist' --exclude='__pycache__' --exclude='.pytest_cache' --exclude='.augment' --exclude='*.private.sh' --exclude='/assets/*.png' --exclude='/assets/*.icns' "$PROJECT_DIR/" "$BUILD_DIR/"
(cd "$BUILD_DIR" && uv sync --locked --group desktop --group dev --no-editable --python 3.12)
PYTHON_BIN="$BUILD_DIR/.venv/bin/python"
"$PYTHON_BIN" -c 'import sys; assert sys.version_info[:3] == (3, 12, 15), "Review native-library notices before changing the Python runtime"'
for package_version in 'openssl@3 3.5.9' 'xz 5.8.4' 'mpdecimal 4.0.1' 'sqlite 3.54.0'; do
  package=${package_version% *}
  if [ "$(brew list --versions "$package")" != "$package_version" ]; then
    echo "Review native-library notices and update the expected version: $package_version" >&2
    exit 1
  fi
done
PYTHONDONTWRITEBYTECODE=1 SPYSHOOTER_KEYCHAIN_DISABLE=1 PYTHONPATH="$BUILD_DIR" "$PYTHON_BIN" -c 'from spyshooter._integrity import verify_integrity; r=verify_integrity(); print(r.describe()); raise SystemExit(not r.ok)'
(cd "$BUILD_DIR/desktop" && "$PYTHON_BIN" setup.py py2app)
APP="$BUILD_DIR/desktop/dist/SpyShooter.app"
cp "$BUILD_DIR/desktop/spyshooter" "$APP/Contents/Resources/spyshooter-cli"
chmod +x "$APP/Contents/Resources/spyshooter-cli"
"$PYTHON_BIN" "$PROJECT_DIR/tools/embed_runtime_dependencies.py" "$APP"
"$PYTHON_BIN" "$PROJECT_DIR/tools/prune_qt_bundle.py" "$APP"
mkdir -p "$APP/Contents/Resources/ThirdPartyLicenses/sources"
cp "$PROJECT_DIR"/release/source/*.tar.* "$PROJECT_DIR/release/source/SHA256SUMS" "$APP/Contents/Resources/ThirdPartyLicenses/sources/"
if ! file "$APP/Contents/MacOS/SpyShooter" | grep -q 'Mach-O'; then
  echo 'The GUI executable was overwritten or is not a Mach-O binary.' >&2
  exit 1
fi
# py2app can leave trailing bytes on the copied xz library; use the verified
# local Homebrew library if its bundled copy fails signature verification.
LIB="$APP/Contents/Frameworks/liblzma.5.dylib"
if [ -f "$LIB" ] && ! codesign --verify "$LIB" >/dev/null 2>&1; then
  cp "$(brew --prefix xz)/lib/liblzma.5.dylib" "$LIB"
fi
"$PYTHON_BIN" "$PROJECT_DIR/tools/sign_resources.py" "$APP"
if [ "$IDENTITY" = '-' ]; then
  echo 'Creating an ad hoc signed build for local testing only.'
  codesign --force --deep --sign - "$APP"
else
  codesign --force --deep --options runtime --timestamp --sign "$IDENTITY" "$APP"
fi
codesign --verify --deep --strict "$APP"
mkdir -p "$PROJECT_DIR/release"
VERSION=$(cd "$PROJECT_DIR" && "$PYTHON_BIN" -c 'import pathlib,tomllib; print(tomllib.loads(pathlib.Path("pyproject.toml").read_text())["project"]["version"])')
ARCHIVE="$PROJECT_DIR/release/SpyShooter-$VERSION.zip"
if [ -e "$ARCHIVE" ]; then
  echo "Refusing to overwrite existing archive: $ARCHIVE" >&2
  exit 1
fi
(cd "$BUILD_DIR/desktop/dist" && /usr/bin/zip -qry -X "$ARCHIVE" SpyShooter.app)
printf 'Created %s. Update and retest the cask checksum before using it.\n' "$ARCHIVE"
