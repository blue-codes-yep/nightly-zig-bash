#!/usr/bin/env bash
set -euo pipefail

# Where Zig nightly should live
INSTALL_DIR="$HOME/opt/zig-nightly"

# Fetch latest Zig builds JSON
JSON=$(curl -s https://ziglang.org/download/index.json)

# Parse tarball URL, shasum, and version for x86_64-linux
URL=$(echo "$JSON" | jq -r '.master."x86_64-linux".tarball')
SHASUM=$(echo "$JSON" | jq -r '.master."x86_64-linux".shasum')
VERSION=$(basename "$URL" .tar.xz | cut -d'-' -f4-)

echo "Latest nightly: $VERSION"
echo "Downloading: $URL"

# Download to /tmp
TMP_TARBALL="/tmp/zig-nightly.tar.xz"
curl -L "$URL" -o "$TMP_TARBALL"

# Verify checksum
echo "$SHASUM  $TMP_TARBALL" | sha256sum -c -

# Extract into target dir
rm -rf "$INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
tar -xf "$TMP_TARBALL" -C "$INSTALL_DIR" --strip-components=1

echo "Installed Zig $VERSION into $INSTALL_DIR"

# Show installed version
"$INSTALL_DIR/zig" version
