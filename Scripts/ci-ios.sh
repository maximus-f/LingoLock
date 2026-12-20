#!/bin/bash
set -euo pipefail

project=(-project LingoLock.xcodeproj -scheme LingoLock)
results="${RUNNER_TEMP:-$(mktemp -d)}"
xcodebuild -version

# Verify the device binary too, without any signing material on the runner.
xcodebuild build "${project[@]}" -configuration Release \
    -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO -quiet

xcodebuild test "${project[@]}" \
    -destination 'platform=iOS Simulator,name=iPhone 17,OS=latest' \
    -parallel-testing-enabled NO \
    -resultBundlePath "$results/Tests.xcresult" -quiet

# Keep the two explicitly attached screens available for visual review.
xcrun xcresulttool export attachments --path "$results/Tests.xcresult" \
    --output-path "$results/Screenshots"
