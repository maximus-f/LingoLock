#!/bin/bash
set -euo pipefail

project=(-project LingoLock.xcodeproj -scheme LingoLock)
results="${RUNNER_TEMP:-$(mktemp -d)}"
xcodebuild -version

# Verify the device binary too, without any signing material on the runner.
xcodebuild build "${project[@]}" -configuration Release \
    -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO -quiet

status=0
xcodebuild test "${project[@]}" \
    -destination 'platform=iOS Simulator,name=iPhone 17,OS=latest' \
    -parallel-testing-enabled NO \
    -resultBundlePath "$results/Tests.xcresult" -quiet || status=$?

# Include the test counts and failure details in the job log.
if [[ -d "$results/Tests.xcresult" ]]; then
    xcrun xcresulttool get test-results summary --path "$results/Tests.xcresult"
    xcrun xcresulttool export attachments --path "$results/Tests.xcresult" \
        --output-path "$results/Screenshots"
fi
exit "$status"
