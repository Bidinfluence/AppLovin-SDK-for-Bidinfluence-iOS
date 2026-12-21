#!/bin/bash
# Sync root podspecs into the in-repo CocoaPods spec layout.
# Enables:
#   source 'https://github.com/Bidinfluence/AppLovin-SDK-for-Bidinfluence-iOS.git'
#   pod 'BidinfluenceSDKAppLovin', '1.0.0'
#   pod 'BidinfluenceSDKAppLovinLegacy', '1.0.0'
# No CocoaPods Trunk required.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

sync_podspec() {
  local src="$1"
  local pod_name="$2"

  if [ ! -f "$src" ]; then
    echo "Missing $src"
    exit 1
  fi

  local version
  version=$(grep -m1 'spec\.version' "$src" | sed -n 's/.*spec\.version[^"]*"\([^"]*\)".*/\1/p')
  if [ -z "$version" ]; then
    echo "Could not parse spec.version from $src"
    exit 1
  fi

  local dest_dir="${pod_name}/${version}"
  local dest="${dest_dir}/${pod_name}.podspec"
  mkdir -p "$dest_dir"
  cp "$src" "$dest"
  echo "Synced $src -> $dest"
}

sync_podspec "BidinfluenceSDKAppLovin.podspec" "BidinfluenceSDKAppLovin"
sync_podspec "BidinfluenceSDKAppLovinLegacy.podspec" "BidinfluenceSDKAppLovinLegacy"
