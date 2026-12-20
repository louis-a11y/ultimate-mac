#!/bin/bash

set -e

REPO="https://raw.githubusercontent.com/louis-a11y/ultimate-mac/refs/heads/main"

echo "========================================"
echo " Ultimate Mac Bootstrap"
echo "========================================"
echo

# Check OS
if [[ "$(uname)" != "Darwin" ]]; then
    echo "❌ Ultimate Mac supporta solo  macOS."
    exit 1
fi

# Create temporary directory
TMP_DIR="$(mktemp -d)"

echo "Using temporary directory:"
echo "$TMP_DIR"
echo

# Clean up on exit
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "Scaricando installatore..."

curl -fsSL \
    -o "$TMP_DIR/installer.sh" \
    "$REPO/installers/installer.sh"

chmod +x "$TMP_DIR/installer.sh"

echo
echo "Starting installer..."
echo

bash "$TMP_DIR/installer.sh"
