#!/bin/bash
# The packaging and signing the check did before this change: one electron-builder run per version.
set -euo pipefail
node scripts/installer-environment.ts
SECONDS=0
for VERSION in $(node -p 'Object.values(require("./tests/fixtures/installed-updates/versions.json")).join(" ")'); do
  OUTPUT="$RUNNER_TEMP/old-package-$VERSION"
  pnpm exec electron-builder --mac dir --universal --publish never -c.mac.notarize=false \
    -c.mac.identity="$SIGN_IDENTITY" -c.mac.hardenedRuntime=false \
    -c.extraMetadata.version="$VERSION" -c.mac.bundleShortVersion="${VERSION%%-*}" \
    -c.mac.bundleVersion="${VERSION%%-*}" -c.directories.output="$OUTPUT"
  codesign --verify --deep --strict "$OUTPUT/mac-universal/Infinitary.app"
  rm -rf "$OUTPUT"
  echo "Old way: $VERSION done at ${SECONDS}s"
done
echo "$SECONDS" > "$INSTALLER_EVIDENCE/old-seconds"
