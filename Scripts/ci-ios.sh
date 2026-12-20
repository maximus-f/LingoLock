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
    -parallel-testing-enabled NO -skip-testing:LingoLockUITests \
    -resultBundlePath "$results/Tests.xcresult" -quiet
