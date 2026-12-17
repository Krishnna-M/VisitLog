#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export DEVELOPER_DIR
PROJECT="$ROOT/VisitLog.xcodeproj"
SCHEME="VisitLog"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/.build}"

xcodebuild -project "$PROJECT" -scheme "$SCHEME" -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath "$DERIVED_DATA" CODE_SIGNING_ALLOWED=NO build

APP="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/VisitLog.app"
DEVICE_ID="$(xcrun simctl list devices available | sed -nE 's/.*iPhone 17 \(([0-9A-F-]+)\).*/\1/p' | head -n 1)"
if [[ -z "$DEVICE_ID" ]]; then
  echo "No available iPhone 17 Simulator found. Open Xcode > Settings > Platforms and install an iOS Simulator runtime." >&2
  exit 1
fi
xcrun simctl boot "$DEVICE_ID" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE_ID" -b
xcrun simctl install "$DEVICE_ID" "$APP"
xcrun simctl launch "$DEVICE_ID" com.krishnamistry.VisitLog
